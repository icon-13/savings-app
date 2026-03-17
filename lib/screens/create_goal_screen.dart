import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class CreateGoalScreen extends StatefulWidget {
  final String token;

  const CreateGoalScreen({Key? key, required this.token}) : super(key: key);

  @override
  _CreateGoalScreenState createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends State<CreateGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  String title = '';
  double targetAmount = 0;
  DateTime? deadline;
  bool loading = false;

  void pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)), // up to 5 years
    );

    if (picked != null) setState(() => deadline = picked);
  }

  void createGoal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final res = await ApiService.createGoal(
        widget.token,
        title,
        targetAmount,
        deadline != null ? DateFormat('yyyy-MM-dd').format(deadline!) : null,
      );

      if (res['id'] != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Goal created successfully')),
        );
        Navigator.pop(context, true); // return true to refresh dashboard
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['error'] ?? 'Failed to create goal')),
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
    return Scaffold(
      backgroundColor: Colors.lightBlue[50],
      appBar: AppBar(
        backgroundColor: Colors.lightBlue[600],
        title: const Text('Create Goal'),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Goal Title',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.flag),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Enter a title' : null,
                onChanged: (val) => title = val.trim(),
              ),
              const SizedBox(height: 20),
              TextFormField(
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Target Amount (TZS)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Enter a valid amount';
                  final parsed = double.tryParse(val.replaceAll(',', '').trim());
                  if (parsed == null || parsed <= 0) return 'Enter a valid amount';
                  return null;
                },
                onChanged: (val) => targetAmount = double.tryParse(val.replaceAll(',', '').trim()) ?? 0,
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: pickDeadline,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        deadline != null
                            ? 'Deadline: ${DateFormat('yyyy-MM-dd').format(deadline!)}'
                            : 'Pick a Deadline (optional)',
                        style: TextStyle(
                          fontSize: 16,
                          color: deadline != null ? Colors.black : Colors.grey[600],
                        ),
                      ),
                      const Icon(Icons.calendar_today, color: Colors.lightBlue),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                  ),
                  onPressed: loading ? null : createGoal,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Create Goal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
