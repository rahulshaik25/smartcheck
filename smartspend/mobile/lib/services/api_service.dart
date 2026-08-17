import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/expense.dart';
import 'firebase_auth_service.dart';

class ApiService {
  final FirebaseAuthService _authService = FirebaseAuthService.instance;

  String get baseUrl => const String.fromEnvironment(
        'SMARTSPEND_API_URL',
        defaultValue: 'http://localhost:3000',
      );

  Future<Map<String, String>> _headers() async {
    final token = await _authService.getIdToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Exception _handlerError(String message, http.Response response) {
    try {
      final body = jsonDecode(response.body);
      final serverMessage = body['message'] ?? message;
      return Exception(serverMessage);
    } catch (_) {
      return Exception(message);
    }
  }

  Future<List<Expense>> fetchExpenses({String? category}) async {
    final uri = Uri.parse(
      '$baseUrl/api/expenses${category != null && category.isNotEmpty && category != 'All' ? '?category=$category' : ''}',
    );

    final response = await http.get(uri, headers: await _headers());

    if (response.statusCode != 200) {
      throw _handlerError('Unable to load expenses. Please try again.', response);
    }

    final decoded = jsonDecode(response.body);
    final expensesJson = decoded['data'] as List<dynamic>? ?? <dynamic>[];
    return expensesJson.map((item) => Expense.fromJson(item)).toList();
  }

  Future<Map<String, dynamic>> createExpense(Expense expense) async {
    final uri = Uri.parse('$baseUrl/api/expenses');
    final response = await http.post(
      uri,
      headers: await _headers(),
      body: jsonEncode(expense.toJson()),
    );

    if (response.statusCode != 201) {
      throw _handlerError('Unable to save expense.', response);
    }

    final decoded = jsonDecode(response.body);
    return decoded['data'] ?? {};
  }

  Future<void> deleteExpense(String expenseId) async {
    final uri = Uri.parse('$baseUrl/api/expenses/$expenseId');
    final response = await http.delete(uri, headers: await _headers());

    if (response.statusCode != 200) {
      throw _handlerError('Unable to delete expense.', response);
    }
  }

  Future<Map<String, dynamic>> fetchSummary() async {
    final uri = Uri.parse('$baseUrl/api/summary');
    final response = await http.get(uri, headers: await _headers());

    if (response.statusCode != 200) {
      throw _handlerError('Unable to load summary.', response);
    }

    final decoded = jsonDecode(response.body);
    return decoded['data'] ?? {};
  }

  Future<Map<String, dynamic>> analyzeSpending() async {
    final uri = Uri.parse('$baseUrl/api/ai/analyze');
    final response = await http.post(uri, headers: await _headers());

    if (response.statusCode != 200) {
      throw _handlerError('Unable to analyze spending.', response);
    }

    final decoded = jsonDecode(response.body);
    return decoded['data'] ?? {};
  }
}
