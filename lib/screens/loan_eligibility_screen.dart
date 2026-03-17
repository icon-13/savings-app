import 'package:flutter/material.dart';

import 'loan_application_screen.dart';

class LoanEligibilityScreen extends StatelessWidget {
  final double savingsAmount; // user's current savings
  final double maxLoanAmount; // calculated eligible loan

  LoanEligibilityScreen({
    required this.savingsAmount,
    required this.maxLoanAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Loan Eligibility'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.account_balance_wallet_outlined,
                size: 100, color: Colors.blueAccent),
            SizedBox(height: 24),
            Text(
              'Your Savings: ${savingsAmount.toStringAsFixed(0)} TSh',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'You are eligible for a loan up to:',
              style: TextStyle(fontSize: 18, color: Colors.grey[700]),
            ),
            SizedBox(height: 8),
            Text(
              '${maxLoanAmount.toStringAsFixed(0)} TSh',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            SizedBox(height: 24),
            LinearProgressIndicator(
              value: savingsAmount / (maxLoanAmount + savingsAmount),
              minHeight: 12,
              backgroundColor: Colors.grey[300],
              color: Colors.green,
            ),
            Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LoanApplicationScreen(
                      maxLoanAmount: maxLoanAmount,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text('Apply for Loan'),
            ),
          ],
        ),
      ),
    );
  }
}
