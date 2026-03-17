import 'package:flutter/material.dart';

import 'loan_confirmation_screen.dart';

class LoanApplicationScreen extends StatefulWidget {
  final double maxLoanAmount;

  LoanApplicationScreen({required this.maxLoanAmount});

  @override
  _LoanApplicationScreenState createState() => _LoanApplicationScreenState();
}

class _LoanApplicationScreenState extends State<LoanApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  String? _selectedPeriod;

  final List<String> _periodOptions = ['1 Month', '3 Months', '6 Months', '12 Months'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Loan Application'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Loan Amount',
                  hintText: 'Enter amount (max ${widget.maxLoanAmount.toStringAsFixed(0)} TSh)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter loan amount';
                  final entered = double.tryParse(value);
                  if (entered == null) return 'Enter a valid number';
                  if (entered > widget.maxLoanAmount) return 'Amount exceeds eligible loan';
                  return null;
                },
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedPeriod,
                items: _periodOptions.map((period) {
                  return DropdownMenuItem(
                    value: period,
                    child: Text(period),
                  );
                }).toList(),
                decoration: InputDecoration(
                  labelText: 'Repayment Period',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    _selectedPeriod = value;
                  });
                },
                validator: (value) => value == null ? 'Please select a repayment period' : null,
              ),
              Spacer(),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Call backend API here later
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LoanConfirmationScreen(
                          amount: double.parse(_amountController.text),
                          period: _selectedPeriod!,
                        ),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text('Submit Loan Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
