// routes/repay.js
import express from "express";
import { loans, repayments } from "../data/store.js";
import auth from "../middleware/auth.js";

const router = express.Router();

router.post("/", auth, (req, res) => {
  const { amount } = req.body;

  if (!amount || amount <= 0) {
    return res.status(400).json({ message: "Invalid repayment amount" });
  }

  const loan = loans.find(
    l => l.userId === req.user.id && l.status === "active"
  );

  if (!loan) {
    return res.status(404).json({ message: "No active loan found" });
  }

  loan.repaidAmount += amount;

  repayments.push({
    loanId: loan.id,
    amount,
    createdAt: new Date()
  });

  if (loan.repaidAmount >= loan.amount) {
    loan.status = "completed";
  }

  res.json({
    message: "Repayment successful",
    remaining: Math.max(loan.amount - loan.repaidAmount, 0)
  });
});

export default router;
