import 'package:flutter/material.dart';

enum TransactionType {
  income(label: 'Income', color: Color(0xFF10B981), icon: Icons.arrow_downward),
  expense(label: 'Expense', color: Color(0xFFEF4444), icon: Icons.arrow_upward);

  const TransactionType({required this.label, required this.color, required this.icon});
  final String label;
  final Color color;
  final IconData icon;
}

enum TransactionCategory {
  salary(label: 'Salary', color: Color(0xFF10B981), icon: Icons.account_balance_wallet),
  food(label: 'Food & Dining', color: Color(0xFFF59E0B), icon: Icons.fastfood),
  shopping(label: 'Shopping', color: Color(0xFF3B82F6), icon: Icons.shopping_bag),
  transport(label: 'Transportation', color: Color(0xFF8B5CF6), icon: Icons.directions_car),
  rent(label: 'Rent & Bills', color: Color(0xFFEC4899), icon: Icons.home),
  entertainment(label: 'Entertainment', color: Color(0xFF06B6D4), icon: Icons.sports_esports),
  other(label: 'Other', color: Color(0xFF6B7280), icon: Icons.category);

  const TransactionCategory({required this.label, required this.color, required this.icon});
  final String label;
  final Color color;
  final IconData icon;

  static TransactionCategory fromName(String value) {
    return TransactionCategory.values.firstWhere(
      (cat) => cat.name == value,
      orElse: () => TransactionCategory.other,
    );
  }
}

@immutable
class Transaction {
  const Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
    required this.notes,
  });

  final int? id;
  final String title;
  final double amount;
  final TransactionCategory category;
  final TransactionType type;
  final DateTime date;
  final String notes;

  Transaction copyWith({
    int? id,
    String? title,
    double? amount,
    TransactionCategory? category,
    TransactionType? type,
    DateTime? date,
    String? notes,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      type: type ?? this.type,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'type': type.name,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory Transaction.fromMap(Map<String, Object?> map) {
    return Transaction(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      amount: (map['amount'] as num? ?? 0.0).toDouble(),
      category: TransactionCategory.fromName(map['category'] as String? ?? ''),
      type: map['type'] == 'income' ? TransactionType.income : TransactionType.expense,
      date: DateTime.parse(map['date'] as String? ?? DateTime.now().toIso8601String()),
      notes: map['notes'] as String? ?? '',
    );
  }
}
