import 'package:flutter/material.dart';

class PaymentFailureScreen extends StatelessWidget {
  final String? errorMessage;
  final VoidCallback? onRetry;

  PaymentFailureScreen({this.errorMessage, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          child: Column(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 120,
              ),
              SizedBox(height: 24),
              Text(
                'Payment Failed',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[800],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12),
              Text(
                errorMessage ?? 'Something went wrong with your payment.',
                style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                textAlign: TextAlign.center,
              ),
              Spacer(),
              ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent, // ✅ new property
                  minimumSize: Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text('Try Again'),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
