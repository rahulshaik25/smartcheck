import 'package:intl/intl.dart';

class Expense {
  final String id;
  final String userId;
  final double amount;
  final String category;
  final String description;
  final DateTime date;

  const Expense({
    required this.id,
    required this.userId,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? json['user_id']?.toString() ?? '',
      amount: (json['amount'] is num) ? (json['amount'] as num).toDouble() : double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      category: json['category']?.toString() ?? 'Other',
      description: json['description']?.toString() ?? '',
      date: DateTime.tryParse(json['expenseDate']?.toString() ?? json['expense_date']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'category': category,
      'description': description,
      'expenseDate': DateFormat('yyyy-MM-dd').format(date),
    };
  }

  String get formattedAmount => '₹${amount.toStringAsFixed(2)}';
  String get formattedDate => DateFormat('dd MMM yyyy').format(date);
}
