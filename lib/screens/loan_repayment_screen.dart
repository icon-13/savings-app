import 'package:flutter/material.dart';
import '../services/api_service.dart';

class LoanRepaymentScreen extends StatefulWidget {
  final String token;
  final String goalId;
  final double maxLoan; // max loan user can take or repay
  final bool isLoan; // true = take loan, false = repay loan

  const LoanRepaymentScreen({
    Key? key,
    required this.token,
    required this.goalId,
    required this.maxLoan,
    required this.isLoan,
  }) : super(key: key);

  @override
  _LoanRepaymentScreenState createState() => _LoanRepaymentScreenState();
}

class _LoanRepaymentScreenState extends State<LoanRepaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  double amount = 0;
  bool loading = false;

  void handleAction() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      Map<String, dynamic> res;

      if (widget.isLoan) {
        // Take loan
        res = await ApiService.takeLoan(widget.token, widget.goalId, amount);
      } else {
        // Repay loan
        res = await ApiService.withdraw(widget.token, widget.goalId, amount);
      }

      if (res['error'] != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['error'])),
        );
      } else {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(widget.isLoan ? 'Loan Taken' : 'Repayment Success'),
            content: Text(
              widget.isLoan
                  ? 'You have successfully taken TZS ${amount.toStringAsFixed(0)} as loan.'
                  : 'You have successfully repaid TZS ${amount.toStringAsFixed(0)}.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // close dialog
                  Navigator.pop(context, amount); // return amount to dashboard
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final actionTitle = widget.isLoan ? 'Take Loan' : 'Repay Loan';
    final hintText = 'Max: ${widget.maxLoan.toStringAsFixed(0)}';

    return Scaffold(
      appBar: AppBar(
        title: Text(actionTitle),
        backgroundColor: widget.isLoan ? Colors.green : Colors.orange,
      ),
      backgroundColor: Colors.grey[50],
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$actionTitle Amount',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: hintText,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.attach_money),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Enter a valid amount';
                  final parsed = double.tryParse(val.replaceAll(',', '').trim());
                  if (parsed == null || parsed <= 0) return 'Enter a valid amount';
                  if (parsed > widget.maxLoan) return 'Amount exceeds maximum allowed';
                  return null;
                },
                onChanged: (val) {
                  amount = double.tryParse(val.replaceAll(',', '').trim()) ?? 0;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.isLoan ? Colors.green : Colors.orange,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: loading ? null : handleAction,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                    actionTitle,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.isLoan
                    ? 'You can take up to TZS ${widget.maxLoan.toStringAsFixed(0)} from this goal.'
                    : 'You can repay up to TZS ${widget.maxLoan.toStringAsFixed(0)}.',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
