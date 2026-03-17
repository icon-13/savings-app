import 'package:flutter/material.dart';

class SavingsConfirmScreen extends StatelessWidget {
  const SavingsConfirmScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Savings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.lock, size: 64, color: Colors.green),
            const SizedBox(height: 16),
            const Text(
              'Your savings will be locked until the goal period ends.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/dashboard',
                        (route) => false,
                  );
                },
                child: const Text('Confirm & Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
