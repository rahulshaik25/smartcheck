import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../services/api_service.dart';
import '../services/firebase_auth_service.dart';
import 'add_expense_screen.dart';
import 'expense_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  final User user;

  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  String? _errorMessage;
  Map<String, dynamic> _summary = {'total': 0, 'count': 0, 'byCategory': {}};
  List<Expense> _recentExpenses = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final summary = await _apiService.fetchSummary();
      final expenses = await _apiService.fetchExpenses();

      setState(() {
        _summary = summary;
        _recentExpenses = expenses.take(4).toList();
      });
    } catch (error) {
      setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _logout() async {
    await FirebaseAuthService.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final total = (_summary['total'] as num?)?.toDouble() ?? 0;
    final categoryTotals = _summary['byCategory'] as Map<String, dynamic>? ?? {};

    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, ${widget.user.email ?? 'there'}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboard,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_errorMessage != null)
                    Card(
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(_errorMessage!),
                      ),
                    )
                  else ...[
                    _buildOverviewCard(total),
                    const SizedBox(height: 16),
                    _buildActionButtons(),
                    const SizedBox(height: 16),
                    _buildCategorySummary(categoryTotals),
                    const SizedBox(height: 16),
                    _buildRecentExpenses(),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildOverviewCard(double total) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This month', style: TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 8),
            Text(
              '₹${total.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('${_summary['count'] ?? 0} expenses recorded'),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
              );
              if (result == true) {
                _loadDashboard();
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Add expense'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AIAnalysisScreen()),
              );
              if (result == true) {
                _loadDashboard();
              }
            },
            icon: const Icon(Icons.auto_awesome),
            label: const Text('AI analysis'),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySummary(Map<String, dynamic> categoryTotals) {
    final entries = categoryTotals.entries.toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Spending by category', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (entries.isEmpty)
              const Text('No category data yet.')
            else
              ...entries.map((entry) {
                final label = entry.key;
                final total = (entry.value as num?)?.toDouble() ?? 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(label),
                      Text('₹${total.toStringAsFixed(2)}'),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentExpenses() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Recent expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ExpenseHistoryScreen()),
                    );
                  },
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_recentExpenses.isEmpty)
              const Text('No recent expenses yet.')
            else
              ..._recentExpenses.map((expense) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(expense.category),
                    subtitle: Text(expense.description.isEmpty ? 'No description' : expense.description),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(expense.formattedAmount),
                        Text(expense.formattedDate, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

class AIAnalysisScreen extends StatefulWidget {
  const AIAnalysisScreen({super.key});

  @override
  State<AIAnalysisScreen> createState() => _AIAnalysisScreenState();
}

class _AIAnalysisScreenState extends State<AIAnalysisScreen> {
  final ApiService _apiService = ApiService();
  bool _loading = false;
  Map<String, dynamic> _result = {'summary': '', 'insights': <String>[]};

  Future<void> _analyze() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.analyzeSpending();
      setState(() => _result = response);
    } catch (_) {
      setState(() => _result = {
        'summary': 'Unable to analyze spending. Please try again.',
        'insights': <String>[],
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _analyze();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Spending Analysis')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _result['summary'] ?? 'No summary available.',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  const Text('Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if ((_result['insights'] as List<dynamic>? ?? []).isEmpty)
                    const Text('No insights available.')
                  else
                    ...(_result['insights'] as List<dynamic>).map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lightbulb_outline, size: 18),
                              const SizedBox(width: 8),
                              Expanded(child: Text(item.toString())),
                            ],
                          ),
                        )),
                ],
              ),
      ),
    );
  }
}
