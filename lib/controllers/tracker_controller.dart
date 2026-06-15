import 'package:flutter/foundation.dart';

import '../models/transaction.dart';
import '../models/debt.dart';
import '../persistence/repositories/transaction_repository.dart';
import '../persistence/repositories/debt_repository.dart';

class TrackerController extends ChangeNotifier {
  TrackerController({
    required TransactionRepository transactionRepository,
    required DebtRepository debtRepository,
  })  : _transactionRepository = transactionRepository,
        _debtRepository = debtRepository;

  final TransactionRepository _transactionRepository;
  final DebtRepository _debtRepository;

  final List<Transaction> _transactions = <Transaction>[];
  final List<Debt> _debts = <Debt>[];
  bool _isLoading = false;

  List<Transaction> get transactions => List.unmodifiable(_transactions);
  List<Debt> get debts => List.unmodifiable(_debts);
  bool get isLoading => _isLoading;

  // Statistics & Financial Calculations
  double get totalIncome {
    return _transactions
        .where((tx) => tx.type == TransactionType.income)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double get totalExpenses {
    return _transactions
        .where((tx) => tx.type == TransactionType.expense)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double get netBalance => totalIncome - totalExpenses;

  double get activeDebtsAmount {
    return _debts
        .where((d) => d.type == DebtType.debt && !d.isPaid)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  double get activeReceivablesAmount {
    return _debts
        .where((d) => d.type == DebtType.receivable && !d.isPaid)
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  // Category Breakdown for expenses
  Map<TransactionCategory, double> get categoryBreakdown {
    final breakdown = <TransactionCategory, double>{};
    for (final tx in _transactions.where((tx) => tx.type == TransactionType.expense)) {
      breakdown[tx.category] = (breakdown[tx.category] ?? 0.0) + tx.amount;
    }
    return breakdown;
  }

  // Load data from DB
  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final txResult = await _transactionRepository.fetchAllTransactions();
      final debtResult = await _debtRepository.fetchAllDebts();

      _transactions
        ..clear()
        ..addAll(txResult);

      _debts
        ..clear()
        ..addAll(debtResult);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading tracker data: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Transaction Actions
  Future<void> addTransaction({
    required String title,
    required double amount,
    required TransactionCategory category,
    required TransactionType type,
    required DateTime date,
    required String notes,
  }) async {
    final tx = Transaction(
      title: title.trim(),
      amount: amount,
      category: category,
      type: type,
      date: date,
      notes: notes.trim(),
    );

    await _transactionRepository.insertTransaction(tx);
    await loadData();
  }

  Future<void> updateTransaction({
    required Transaction original,
    required String title,
    required double amount,
    required TransactionCategory category,
    required TransactionType type,
    required DateTime date,
    required String notes,
  }) async {
    final updated = original.copyWith(
      title: title.trim(),
      amount: amount,
      category: category,
      type: type,
      date: date,
      notes: notes.trim(),
    );

    await _transactionRepository.updateTransaction(updated);
    await loadData();
  }

  Future<void> deleteTransaction(int id) async {
    await _transactionRepository.deleteTransaction(id);
    await loadData();
  }

  // Debt Actions
  Future<void> addDebt({
    required String title,
    required double amount,
    required String person,
    required DebtType type,
    DateTime? dueDate,
    required String notes,
  }) async {
    final debt = Debt(
      title: title.trim(),
      amount: amount,
      person: person.trim(),
      type: type,
      dueDate: dueDate,
      notes: notes.trim(),
      isPaid: false,
      createdAt: DateTime.now(),
    );

    await _debtRepository.insertDebt(debt);
    await loadData();
  }

  Future<void> updateDebt({
    required Debt original,
    required String title,
    required double amount,
    required String person,
    required DebtType type,
    DateTime? dueDate,
    required String notes,
    required bool isPaid,
  }) async {
    final updated = original.copyWith(
      title: title.trim(),
      amount: amount,
      person: person.trim(),
      type: type,
      dueDate: dueDate,
      notes: notes.trim(),
      isPaid: isPaid,
      clearDueDate: dueDate == null,
    );

    await _debtRepository.updateDebt(updated);
    await loadData();
  }

  Future<void> toggleDebtPaid(Debt debt, bool isPaid) async {
    final updated = debt.copyWith(
      isPaid: isPaid,
    );
    await _debtRepository.updateDebt(updated);
    await loadData();
  }

  Future<void> deleteDebt(int id) async {
    await _debtRepository.deleteDebt(id);
    await loadData();
  }

  // Clear Database
  Future<void> clearAllData() async {
    await _transactionRepository.clearAllTransactions();
    await _debtRepository.clearAllDebts();
    await loadData();
  }

  // Seed Demo Data
  Future<void> seedDemoData() async {
    // Clear first to prevent duplicates
    await clearAllData();

    final now = DateTime.now();

    final demoTransactions = <Transaction>[
      Transaction(
        title: 'Monthly Salary (Part-time Intern)',
        amount: 22000.0,
        category: TransactionCategory.salary,
        type: TransactionType.income,
        date: now.subtract(const Duration(days: 5)),
        notes: 'Tech Company Software Internship salary.',
      ),
      Transaction(
        title: 'Weekly Groceries',
        amount: 1450.0,
        category: TransactionCategory.food,
        type: TransactionType.expense,
        date: now.subtract(const Duration(days: 3)),
        notes: 'Bought fruits, vegetables and snacks.',
      ),
      Transaction(
        title: 'Mechanical Keyboard Upgrade',
        amount: 3200.0,
        category: TransactionCategory.shopping,
        type: TransactionType.expense,
        date: now.subtract(const Duration(days: 2)),
        notes: 'Mechanical keycaps and switches.',
      ),
      Transaction(
        title: 'Metro Pass Subscription',
        amount: 600.0,
        category: TransactionCategory.transport,
        type: TransactionType.expense,
        date: now.subtract(const Duration(days: 4)),
        notes: 'Monthly transportation card reload.',
      ),
      Transaction(
        title: 'Dorm Rent Payment',
        amount: 8500.0,
        category: TransactionCategory.rent,
        type: TransactionType.expense,
        date: now.subtract(const Duration(days: 6)),
        notes: 'Accomodation monthly fee.',
      ),
      Transaction(
        title: 'Cinema Ticket & Dinner',
        amount: 950.0,
        category: TransactionCategory.entertainment,
        type: TransactionType.expense,
        date: now.subtract(const Duration(days: 1)),
        notes: 'Watched the new sci-fi movie with classmates.',
      ),
      Transaction(
        title: 'Freelance Mobile Project',
        amount: 15000.0,
        category: TransactionCategory.salary,
        type: TransactionType.income,
        date: now.subtract(const Duration(days: 1)),
        notes: 'First payment milestone for local shop app.',
      ),
    ];

    final demoDebts = <Debt>[
      Debt(
        title: 'Shared Dinner Bill',
        amount: 450.0,
        person: 'Ahmet (Classmate)',
        type: DebtType.debt,
        dueDate: now.add(const Duration(days: 3)),
        notes: 'I owe him for the pizza last night.',
        isPaid: false,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Debt(
        title: 'Sold old graphics card',
        amount: 4500.0,
        person: 'Can (Lab partner)',
        type: DebtType.receivable,
        dueDate: now.add(const Duration(days: 7)),
        notes: 'He will pay when his allowance arrives.',
        isPaid: false,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      Debt(
        title: 'Borrowing for book purchase',
        amount: 800.0,
        person: 'Zeynep',
        type: DebtType.debt,
        dueDate: now.subtract(const Duration(days: 2)),
        notes: 'Algorithms book reference material.',
        isPaid: true,
        createdAt: now.subtract(const Duration(days: 10)),
      ),
    ];

    await _transactionRepository.seedDemoTransactions(demoTransactions);
    await _debtRepository.seedDemoDebts(demoDebts);
    await loadData();
  }
}
