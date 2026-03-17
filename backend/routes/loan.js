// routes/loan.js
import express from "express";
import { loans, deposits } from "../data/store.js";
import auth from "../middleware/auth.js";

const router = express.Router();

router.post("/", auth, (req, res) => {
  const { amount, deadline } = req.body;

  if (!amount || !deadline) {
    return res.status(400).json({ message: "Amount and deadline required" });
  }

  // Check active loan
  const activeLoan = loans.find(
    l => l.userId === req.user.id && l.status === "active"
  );

  if (activeLoan) {
    return res.status(400).json({ message: "You already have an active loan" });
  }

  const totalDeposits = deposits
    .filter(d => d.userId === req.user.id)
    .reduce((sum, d) => sum + d.amount, 0);

  const maxLoan = totalDeposits * 0.5;

  if (amount > maxLoan) {
    return res.status(400).json({
      message: `Loan exceeds limit. Max allowed: ${maxLoan}`
    });
  }

  loans.push({
    id: Date.now().toString(),
    userId: req.user.id,
    amount,
    repaidAmount: 0,
    deadline: new Date(deadline),
    status: "active",
    createdAt: new Date()
  });

  res.json({ message: "Loan approved successfully" });
});

export default router;
