// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';

class ApiService {
  // ---------------- AUTH ----------------

  /// Login user
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'password': password.trim(),
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final body = _tryParseJson(response.body);
        return {'error': body['error'] ?? 'Login failed'};
      }
    } catch (e) {
      return {'error': 'Connection failed: $e'};
    }
  }

  /// Signup user
  static Future<Map<String, dynamic>> signup(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name.trim(),
          'email': email.trim(),
          'password': password.trim(),
        }),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final body = _tryParseJson(response.body);
        return {'error': body['error'] ?? 'Signup failed'};
      }
    } catch (e) {
      return {'error': 'Connection failed: $e'};
    }
  }

  // ---------------- GOALS ----------------

  /// Get all goals for the logged-in user
  static Future<List<dynamic>> getGoals(String token) async {
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/goals'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        return jsonDecode(res.body) as List<dynamic>;
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  /// Create a new savings goal
  static Future<Map<String, dynamic>> createGoal(
      String token,
      String title,
      double targetAmount,
      String? deadline,
      ) async {
    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/goals'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'title': title.trim(),
          'targetAmount': targetAmount,
          'deadline': deadline,
        }),
      );

      if (res.statusCode == 201 || res.statusCode == 200) {
        return jsonDecode(res.body);
      } else {
        final body = _tryParseJson(res.body);
        return {'error': body['error'] ?? 'Failed to create goal'};
      }
    } catch (e) {
      return {'error': 'Connection failed: $e'};
    }
  }

  /// Deposit money into a goal
  static Future<Map<String, dynamic>> deposit(String token, String goalId, double amount) async {
    try {
      final res = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/goals/$goalId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'amount': amount}),
      );

      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      } else {
        final body = _tryParseJson(res.body);
        return {'error': body['error'] ?? 'Deposit failed'};
      }
    } catch (e) {
      return {'error': 'Connection failed: $e'};
    }
  }

  /// Delete a goal
  static Future<Map<String, dynamic>> deleteGoal(String token, String goalId) async {
    try {
      final res = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/goals/$goalId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      } else {
        final body = _tryParseJson(res.body);
        return {'error': body['error'] ?? 'Failed to delete goal'};
      }
    } catch (e) {
      return {'error': 'Connection failed: $e'};
    }
  }

  // ---------------- LOAN ----------------

  /// Take a loan
  static Future<Map<String, dynamic>> takeLoan(String token, String goalId, double amount) async {
    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/goals/$goalId/loan'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'amount': amount}),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        return jsonDecode(res.body);
      } else {
        final body = _tryParseJson(res.body);
        return {'error': body['error'] ?? 'Loan failed'};
      }
    } catch (e) {
      return {'error': 'Connection failed: $e'};
    }
  }

  /// Repay a loan
  static Future<Map<String, dynamic>> repayLoan(String token, String goalId, double amount) async {
    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/goals/$goalId/repay'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'amount': amount}),
      );

      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      } else {
        final body = _tryParseJson(res.body);
        return {'error': body['error'] ?? 'Repayment failed'};
      }
    } catch (e) {
      return {'error': 'Connection failed: $e'};
    }
  }

  /// Withdraw money
  static Future<Map<String, dynamic>> withdraw(String token, String goalId, double amount) async {
    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/goals/$goalId/withdraw'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'amount': amount}),
      );

      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      } else {
        final body = _tryParseJson(res.body);
        return {'error': body['error'] ?? 'Withdrawal failed'};
      }
    } catch (e) {
      return {'error': 'Connection failed: $e'};
    }
  }

  // ---------------- HELPERS ----------------

  /// Safely try to parse JSON, return empty map if fails
  static Map<String, dynamic> _tryParseJson(String body) {
    try {
      return jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }
}
