// routes/deposit.js
import express from "express";
import { deposits } from "../data/store.js";
import auth from "../middleware/auth.js";

const router = express.Router();

router.post("/", auth, (req, res) => {
  const { amount } = req.body;

  if (!amount || amount <= 0) {
    return res.status(400).json({ message: "Invalid amount" });
  }

  deposits.push({
    userId: req.user.id,
    amount,
    createdAt: new Date()
  });

  res.json({ message: "Deposit successful" });
});

export default router;
