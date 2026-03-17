import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'deposit_screen.dart';
import 'create_goal_screen.dart';
import 'loan_repayment_screen.dart';
import 'package:intl/intl.dart'; // For comma formatting

class DashboardScreen extends StatefulWidget {
  final String token;
  final String name;
  final double balance;

  const DashboardScreen({
    Key? key,
    required this.token,
    required this.name,
    required this.balance,
  }) : super(key: key);

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  List<dynamic> goals = [];
  bool loadingGoals = true;

  // Animated values
  double animatedSavings = 0;
  double animatedLoan = 0;
  double animatedWallet = 0;

  late final AnimationController savingsController =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
  late final AnimationController loanController =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
  late final AnimationController walletController =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

  final NumberFormat currencyFormat = NumberFormat('#,###');

  @override
  void initState() {
    super.initState();
    fetchGoals();
  }

  @override
  void dispose() {
    savingsController.dispose();
    loanController.dispose();
    walletController.dispose();
    super.dispose();
  }

  // ---------------- HELPERS ----------------

  double getTotalSavings() {
    double total = 0;
    for (var g in goals) {
      total += (g['savedAmount'] ?? 0).toDouble();
    }
    return total;
  }

  double getTotalLoan() {
    double total = 0;
    for (var g in goals) {
      total += (g['loanTaken'] ?? 0).toDouble();
    }
    return total;
  }

  double getWalletBalance() {
    return widget.balance + getTotalSavings() - getTotalLoan();
  }

  Future<void> fetchGoals() async {
    setState(() => loadingGoals = true);
    try {
      final res = await ApiService.getGoals(widget.token);
      setState(() => goals = res);
      animateValues();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error fetching goals: $e')));
    } finally {
      setState(() => loadingGoals = false);
    }
  }

  void animateValues() {
    final targetSavings = getTotalSavings();
    final targetLoan = getTotalLoan();
    final targetWallet = getWalletBalance();

    Animation<double> savingsAnim =
    Tween(begin: animatedSavings, end: targetSavings).animate(savingsController);
    savingsAnim.addListener(() {
      setState(() => animatedSavings = savingsAnim.value);
    });

    Animation<double> loanAnim =
    Tween(begin: animatedLoan, end: targetLoan).animate(loanController);
    loanAnim.addListener(() {
      setState(() => animatedLoan = loanAnim.value);
    });

    Animation<double> walletAnim =
    Tween(begin: animatedWallet, end: targetWallet).animate(walletController);
    walletAnim.addListener(() {
      setState(() => animatedWallet = walletAnim.value);
    });

    savingsController.forward(from: 0);
    loanController.forward(from: 0);
    walletController.forward(from: 0);
  }

  void refreshAfterDepositInstant(String goalId, double depositAmount) {
    final index = goals.indexWhere((g) => g['id'] == goalId);
    if (index != -1) {
      setState(() {
        goals[index]['savedAmount'] = (goals[index]['savedAmount'] ?? 0) + depositAmount;
      });
      animateValues();
    }
  }

  void refreshAfterLoan(String goalId, double loanAmount, bool isLoan) {
    final index = goals.indexWhere((g) => g['id'] == goalId);
    if (index != -1) {
      setState(() {
        if (isLoan) {
          goals[index]['loanTaken'] = (goals[index]['loanTaken'] ?? 0) + loanAmount;
        } else {
          goals[index]['loanTaken'] = (goals[index]['loanTaken'] ?? 0) - loanAmount;
          if (goals[index]['loanTaken'] < 0) goals[index]['loanTaken'] = 0;
        }
      });
      animateValues();
    }
  }

  void deleteGoal(String goalId) async {
    try {
      final res = await ApiService.deleteGoal(widget.token, goalId);
      if (res['message'] != null) {
        setState(() {
          goals.removeWhere((g) => g['id'] == goalId);
        });
        animateValues();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['error'] ?? 'Failed to delete goal')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.lightBlue,
        elevation: 0,
        title: const Text(
          'Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final created = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CreateGoalScreen(token: widget.token),
                ),
              );
              if (created == true) fetchGoals();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${widget.name}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // -------- SUMMARY CARDS --------
            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    title: 'Savings',
                    amount: animatedSavings,
                    icon: Icons.savings,
                    color: Colors.lightBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _summaryCard(
                    title: 'Loan',
                    amount: animatedLoan,
                    icon: Icons.account_balance,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _summaryCard(
                    title: 'Wallet',
                    amount: animatedWallet,
                    icon: Icons.account_balance_wallet,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Your Goals',
              style: TextStyle(
                  fontSize: 20, color: Colors.grey[700], fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            // -------- GOALS LIST --------
            Expanded(
              child: loadingGoals
                  ? const Center(child: CircularProgressIndicator())
                  : goals.isEmpty
                  ? const Center(child: Text('No goals yet'))
                  : ListView.builder(
                itemCount: goals.length,
                itemBuilder: (context, index) {
                  final goal = goals[index];
                  final saved = (goal['savedAmount'] ?? 0).toDouble();
                  final target = (goal['targetAmount'] ?? 1).toDouble();
                  final progress = (saved / target).clamp(0.0, 1.0);

                  final loanTaken = (goal['loanTaken'] ?? 0).toDouble();
                  final maxLoan = (saved * 0.5 - loanTaken).clamp(0.0, double.infinity);

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                goal['title'],
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteGoal(goal['id']),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(6),
                            backgroundColor: Colors.grey[200],
                            color: Colors.lightBlue,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${(progress * 100).toStringAsFixed(0)}% completed',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Saved: TZS ${currencyFormat.format(saved)} / TZS ${currencyFormat.format(target)}',
                          ),
                          if (loanTaken > 0)
                            Text(
                              'Loan: TZS ${currencyFormat.format(loanTaken)}',
                              style: const TextStyle(color: Colors.red, fontSize: 13),
                            ),
                          if (goal['deadline'] != null)
                            Text(
                              'Deadline: ${DateTime.parse(goal['deadline']).toLocal().toString().split(' ')[0]}',
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          const SizedBox(height: 14),

                          // -------- ACTION BUTTONS --------
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.lightBlue,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DepositScreen(
                                          token: widget.token,
                                          goalId: goal['id'],
                                        ),
                                      ),
                                    );
                                    if (result != null && result > 0) {
                                      refreshAfterDepositInstant(goal['id'], result);
                                    }
                                  },
                                  child: const Text('Deposit'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                    maxLoan > 0 ? Colors.green : Colors.grey,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: maxLoan > 0
                                      ? () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => LoanRepaymentScreen(
                                          token: widget.token,
                                          goalId: goal['id'],
                                          maxLoan: maxLoan,
                                          isLoan: true,
                                        ),
                                      ),
                                    );
                                    if (result != null && result > 0) {
                                      refreshAfterLoan(goal['id'], result, true);
                                    }
                                  }
                                      : null,
                                  child: Text('Loan (${currencyFormat.format(maxLoan)})'),
                                ),
                              ),
                              if (loanTaken > 0) const SizedBox(width: 8),
                              if (loanTaken > 0)
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => LoanRepaymentScreen(
                                            token: widget.token,
                                            goalId: goal['id'],
                                            maxLoan: loanTaken,
                                            isLoan: false,
                                          ),
                                        ),
                                      );
                                      if (result != null && result > 0) {
                                        refreshAfterLoan(goal['id'], result, false);
                                      }
                                    },
                                    child: const Text('Repay'),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 4),
            Text(
              'TZS ${currencyFormat.format(amount)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
