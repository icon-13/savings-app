import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'deposit_screen.dart';

class GoalsListScreen extends StatefulWidget {
  final String token;
  const GoalsListScreen({Key? key, required this.token}) : super(key: key);

  @override
  _GoalsListScreenState createState() => _GoalsListScreenState();
}

class _GoalsListScreenState extends State<GoalsListScreen> {
  List<dynamic> goals = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchGoals();
  }

  void fetchGoals() async {
    setState(() => loading = true);
    try {
      final res = await ApiService.getGoals(widget.token);
      setState(() => goals = res);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching goals: $e')),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  void openDepositScreen(String goalId) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DepositScreen(
          token: widget.token,
          goalId: goalId, // ✅ pass correct goalId
        ),
      ),
    );

    if (result == true) {
      fetchGoals(); // refresh after deposit
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Goals')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : goals.isEmpty
          ? const Center(child: Text('No goals yet'))
          : ListView.builder(
        itemCount: goals.length,
        itemBuilder: (_, index) {
          final goal = goals[index];
          final progress = (goal['savedAmount'] / goal['targetAmount'] * 100).clamp(0, 100);
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(goal['title']),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saved: TZS ${goal['savedAmount']} / ${goal['targetAmount']}'),
                  LinearProgressIndicator(
                    value: progress / 100,
                    color: Colors.deepPurple,
                    backgroundColor: Colors.grey[300],
                  ),
                ],
              ),
              trailing: ElevatedButton(
                onPressed: () => openDepositScreen(goal['id']),
                child: const Text('Deposit'),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: implement create goal
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
