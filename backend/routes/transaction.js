const express = require('express');
const router = express.Router();
const transactions = require('../models/transaction');

// Add transaction
router.post('/transaction', (req, res) => {
  const { userId, type, amount } = req.body;
  if (!userId || !type || !amount) return res.status(400).json({ error: 'Missing fields' });

  const newTx = { id: Date.now().toString(), userId, type, amount, date: new Date() };
  transactions.push(newTx);
  res.status(201).json({ message: 'Transaction added', transaction: newTx });
});

// Get transactions
router.get('/transaction/:userId', (req, res) => {
  const userTx = transactions.filter(t => t.userId === req.params.userId);
  res.json(userTx);
});

module.exports = router;
