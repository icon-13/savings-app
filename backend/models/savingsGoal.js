const mongoose = require('mongoose');

const SavingsGoalSchema = new mongoose.Schema({
  user: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  title: { type: String, required: true },
  targetAmount: { type: Number, required: true },
  savedAmount: { type: Number, default: 0 },
  startDate: { type: Date, default: Date.now },
  endDate: { type: Date, required: true },
  completed: { type: Boolean, default: false }
});

module.exports = mongoose.model('SavingsGoal', SavingsGoalSchema);
