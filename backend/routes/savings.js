const express = require('express');
const router = express.Router();
const savings = require('../models/savings');

// Create savings
router.post('/savings', (req, res) => {
  const { userId, amount, goal, period } = req.body;
  if (!userId || !amount || !goal || !period)
    return res.status(400).json({ error: 'Missing fields' });

  const newSaving = { id: Date.now().toString(), userId, amount, goal, period, createdAt: new Date() };
  savings.push(newSaving);
  res.status(201).json({ message: 'Savings created', saving: newSaving });
});

// Get user savings
router.get('/savings/:userId', (req, res) => {
  const userSavings = savings.filter(s => s.userId === req.params.userId);
  res.json(userSavings);
});

module.exports = router;
