// routes/dashboard.js
import express from "express";
import { deposits, loans } from "../data/store.js";
import auth from "../middleware/auth.js";

const router = express.Router();

router.get("/", auth, (req, res) => {
  // 1️⃣ Total deposits
  const totalDeposits = deposits
    .filter(d => d.userId === req.user.id)
    .reduce((sum, d) => sum + d.amount, 0);

  // 2️⃣ Active loan
  const loan = loans.find(
    l => l.userId === req.user.id && l.status === "active"
  );

  let loanData = null;
  let remainingLoan = 0;

  if (loan) {
    remainingLoan = loan.amount - loan.repaidAmount;

    loanData = {
      amount: loan.amount,
      repaid: loan.repaidAmount,
      remaining: remainingLoan,
      deadline: loan.deadline,
      status: loan.status
    };
  }

  // 3️⃣ Net balance
  const netBalance = totalDeposits - remainingLoan;

  res.json({
    totalDeposits,
    loan: loanData,
    netBalance
  });
});

export default router;
