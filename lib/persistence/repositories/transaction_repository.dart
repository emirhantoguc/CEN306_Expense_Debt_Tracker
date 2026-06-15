import 'package:sqflite/sqflite.dart' hide Transaction;

import '../../models/transaction.dart';
import '../database/app_database.dart';

class TransactionRepository {
  TransactionRepository(this._database);

  final AppDatabase _database;

  Future<List<Transaction>> fetchAllTransactions() async {
    final db = await _database.database;
    final rows = await db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(Transaction.fromMap).toList();
  }

  Future<int> insertTransaction(Transaction transaction) async {
    final db = await _database.database;
    return db.insert(
      'transactions',
      transaction.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final db = await _database.database;
    await db.update(
      'transactions',
      transaction.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> deleteTransaction(int id) async {
    final db = await _database.database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllTransactions() async {
    final db = await _database.database;
    await db.delete('transactions');
  }

  Future<void> seedDemoTransactions(List<Transaction> transactions) async {
    final db = await _database.database;
    final batch = db.batch();

    for (final tx in transactions) {
      batch.insert(
        'transactions',
        tx.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }
}
