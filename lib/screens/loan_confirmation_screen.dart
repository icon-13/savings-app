import 'package:flutter/material.dart';

class LoanConfirmationScreen extends StatelessWidget {
  final double amount;
  final String period;

  LoanConfirmationScreen({required this.amount, required this.period});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 120,
              ),
              SizedBox(height: 24),
              Text(
                'Loan Request Submitted!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green[800]),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              Text(
                'You requested a loan of ${amount.toStringAsFixed(0)} TSh\nfor $period.',
                style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
              Spacer(),
              ElevatedButton(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
