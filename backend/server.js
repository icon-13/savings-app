// server.js
const express = require('express');
const cors = require('cors');

const app = express();

/* ================== MIDDLEWARES ================== */
app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));

// 🔴 REQUIRED — fixes req.body undefined
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

/* ================== DATA (IN-MEMORY) ================== */
const users = [];
const savingsGoals = [];

/* ================== AUTH MIDDLEWARE ================== */
function authenticateToken(req, res, next) {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'No token provided' });
  }

  const token = authHeader.split(' ')[1];
  const user = users.find(u => u.token === token);

  if (!user) {
    return res.status(401).json({ error: 'Invalid token' });
  }

  req.user = user;
  next();
}

/* ================== HEALTH CHECK ================== */
app.get('/', (req, res) => {
  res.json({ status: 'Backend running OK 🚀' });
});

/* ================== AUTH ROUTES ================== */

// SIGNUP
app.post('/api/auth/signup', (req, res) => {
  const { name, email, password } = req.body || {};

  if (!name || !email || !password) {
    return res.status(400).json({ error: 'Missing fields' });
  }

  if (users.find(u => u.email === email)) {
    return res.status(400).json({ error: 'User already exists' });
  }

  const token = Date.now().toString();
  const newUser = {
    id: Date.now().toString(),
    name,
    email,
    password,
    token,
    balance: 0,
  };

  users.push(newUser);

  return res.status(201).json({
    message: 'User created',
    token,
    name: newUser.name,
    balance: newUser.balance,
  });
});

// LOGIN
app.post('/api/auth/login', (req, res) => {
  const { email, password } = req.body || {};

  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password required' });
  }

  const user = users.find(
    u => u.email === email && u.password === password
  );

  if (!user) {
    return res.status(400).json({ error: 'Invalid credentials' });
  }

  return res.json({
    message: 'Login successful',
    token: user.token,
    name: user.name,
    balance: user.balance,
  });
});

/* ================== GOALS ROUTES ================== */

// CREATE GOAL
app.post('/api/goals', authenticateToken, (req, res) => {
  const { title, targetAmount, deadline } = req.body || {};

  if (!title || !targetAmount) {
    return res.status(400).json({ error: 'Missing goal data' });
  }

  const goal = {
    id: Date.now().toString(),
    userId: req.user.id,
    title,
    targetAmount: Number(targetAmount),
    savedAmount: 0,
    loanTaken: 0,
    deadline: deadline || null,
    createdAt: new Date().toISOString(),
  };

  savingsGoals.push(goal);
  return res.status(201).json(goal);
});

// GET USER GOALS
app.get('/api/goals', authenticateToken, (req, res) => {
  const userGoals = savingsGoals.filter(g => g.userId === req.user.id);
  return res.json(userGoals);
});

// DEPOSIT INTO GOAL
app.put('/api/goals/:id', authenticateToken, (req, res) => {
  let { amount } = req.body || {};
  amount = Number(amount);

  if (!amount || amount <= 0) {
    return res.status(400).json({ error: 'Invalid amount' });
  }

  const goal = savingsGoals.find(
    g => g.id === req.params.id && g.userId === req.user.id
  );

  if (!goal) {
    return res.status(404).json({ error: 'Goal not found' });
  }

  goal.savedAmount += amount;
  req.user.balance += amount;

  return res.json(goal);
});

// DELETE GOAL
app.delete('/api/goals/:id', authenticateToken, (req, res) => {
  const index = savingsGoals.findIndex(
    g => g.id === req.params.id && g.userId === req.user.id
  );

  if (index === -1) {
    return res.status(404).json({ error: 'Goal not found' });
  }

  savingsGoals.splice(index, 1);
  return res.json({ message: 'Goal deleted' });
});

/* ================== LOAN ROUTES ================== */

// TAKE LOAN
app.post('/api/goals/:id/loan', authenticateToken, (req, res) => {
  const { amount } = req.body || {};
  const loanAmount = Number(amount);

  if (!loanAmount || loanAmount <= 0) {
    return res.status(400).json({ error: 'Invalid loan amount' });
  }

  const goal = savingsGoals.find(
    g => g.id === req.params.id && g.userId === req.user.id
  );

  if (!goal) {
    return res.status(404).json({ error: 'Goal not found' });
  }

  const alreadyTaken = goal.loanTaken || 0;
  const maxLoan = goal.savedAmount * 0.5 - alreadyTaken;

  if (loanAmount > maxLoan) {
    return res.status(400).json({ error: 'Loan exceeds maximum allowed' });
  }

  goal.loanTaken += loanAmount;
  req.user.balance += loanAmount;

  return res.json({
    message: 'Loan granted successfully',
    loanTaken: goal.loanTaken,
    userBalance: req.user.balance,
  });
});

// REPAY LOAN
app.post('/api/goals/:id/repay', authenticateToken, (req, res) => {
  const { amount } = req.body || {};
  const repayAmount = Number(amount);

  if (!repayAmount || repayAmount <= 0) {
    return res.status(400).json({ error: 'Invalid repayment amount' });
  }

  const goal = savingsGoals.find(
    g => g.id === req.params.id && g.userId === req.user.id
  );

  if (!goal) {
    return res.status(404).json({ error: 'Goal not found' });
  }

  if (goal.loanTaken <= 0) {
    return res.status(400).json({ error: 'No active loan to repay' });
  }

  if (repayAmount > goal.loanTaken) {
    return res.status(400).json({ error: 'Amount exceeds remaining loan' });
  }

  goal.loanTaken -= repayAmount;
  req.user.balance -= repayAmount;

  return res.json({
    message: 'Repayment successful',
    remainingLoan: goal.loanTaken,
    userBalance: req.user.balance,
  });
});

/* ================== WITHDRAW ROUTE ================== */

app.post('/api/goals/:id/withdraw', authenticateToken, (req, res) => {
  const { amount } = req.body || {};
  const withdrawAmount = Number(amount);

  if (!withdrawAmount || withdrawAmount <= 0) {
    return res.status(400).json({ error: 'Invalid withdraw amount' });
  }

  const goal = savingsGoals.find(
    g => g.id === req.params.id && g.userId === req.user.id
  );

  if (!goal) {
    return res.status(404).json({ error: 'Goal not found' });
  }

  const now = new Date();
  const deadline = goal.deadline ? new Date(goal.deadline) : null;

  const canWithdraw =
    goal.savedAmount >= goal.targetAmount ||
    (deadline && now >= deadline);

  if (!canWithdraw) {
    return res.status(403).json({ error: 'Goal locked: cannot withdraw yet' });
  }

  if (withdrawAmount > goal.savedAmount) {
    return res.status(400).json({ error: 'Amount exceeds saved money' });
  }

  goal.savedAmount -= withdrawAmount;
  req.user.balance -= withdrawAmount;

  return res.json({
    message: 'Withdrawal successful',
    savedAmount: goal.savedAmount,
    userBalance: req.user.balance,
  });
});

/* ================== START SERVER ================== */
const PORT = 3000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`✅ Server running on 0.0.0.0:${PORT}`);
});

