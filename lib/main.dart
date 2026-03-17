import 'package:flutter/material.dart';

// Screens
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/create_goal_screen.dart';
import 'screens/savings_confirm_screen.dart';
import 'screens/deposit_screen.dart';
import 'screens/payment_success_screen.dart';
import 'screens/transaction_history_screen.dart';

void main() {
  runApp(const SavingsApp());
}

class SavingsApp extends StatelessWidget {
  const SavingsApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Savings App',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            textStyle: const TextStyle(fontSize: 16),
          ),
        ),
      ),

      // 🔥 FIRST SCREEN
      initialRoute: '/',

      // 🧭 ROUTES
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        // Providing placeholder values for required parameters
        '/dashboard': (context) => const DashboardScreen(
          token: 'dummyToken',
          name: 'John Doe',
          balance: 0.0,
        ),
        '/create-savings': (context) => const CreateGoalScreen(token: '',),
        '/savings-confirm': (context) => const SavingsConfirmScreen(),
        '/deposit': (context) => const DepositScreen(token: 'dummyToken', goalId: '',),
        '/payment-success': (context) => const PaymentSuccessScreen(),
        '/transactions': (context) =>
        const TransactionHistoryScreen(), // coming next
      },
    );
  }
}
