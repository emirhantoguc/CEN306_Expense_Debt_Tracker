import 'package:flutter/material.dart';

enum DebtType {
  debt(label: 'I Owe (Payable)', color: Color(0xFFEF4444), icon: Icons.call_made),
  receivable(label: 'Owed to Me (Receivable)', color: Color(0xFF10B981), icon: Icons.call_received);

  const DebtType({required this.label, required this.color, required this.icon});
  final String label;
  final Color color;
  final IconData icon;
}

@immutable
class Debt {
  const Debt({
    this.id,
    required this.title,
    required this.amount,
    required this.person,
    required this.type,
    this.dueDate,
    required this.notes,
    required this.isPaid,
    required this.createdAt,
  });

  final int? id;
  final String title;
  final double amount;
  final String person;
  final DebtType type;
  final DateTime? dueDate;
  final String notes;
  final bool isPaid;
  final DateTime createdAt;

  Debt copyWith({
    int? id,
    String? title,
    double? amount,
    String? person,
    DebtType? type,
    DateTime? dueDate,
    String? notes,
    bool? isPaid,
    DateTime? createdAt,
    bool clearDueDate = false,
  }) {
    return Debt(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      person: person ?? this.person,
      type: type ?? this.type,
      dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
      notes: notes ?? this.notes,
      isPaid: isPaid ?? this.isPaid,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'person': person,
      'type': type.name,
      'due_date': dueDate?.toIso8601String(),
      'notes': notes,
      'is_paid': isPaid ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Debt.fromMap(Map<String, Object?> map) {
    return Debt(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      amount: (map['amount'] as num? ?? 0.0).toDouble(),
      person: map['person'] as String? ?? '',
      type: map['type'] == 'debt' ? DebtType.debt : DebtType.receivable,
      dueDate: (map['due_date'] as String?)?.isNotEmpty == true
          ? DateTime.parse(map['due_date'] as String)
          : null,
      notes: map['notes'] as String? ?? '',
      isPaid: (map['is_paid'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }
}
