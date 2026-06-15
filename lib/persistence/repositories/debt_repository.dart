import 'package:sqflite/sqflite.dart';

import '../../models/debt.dart';
import '../database/app_database.dart';

class DebtRepository {
  DebtRepository(this._database);

  final AppDatabase _database;

  Future<List<Debt>> fetchAllDebts() async {
    final db = await _database.database;
    final rows = await db.query(
      'debts',
      orderBy: 'is_paid ASC, due_date IS NULL, due_date ASC, created_at DESC',
    );
    return rows.map(Debt.fromMap).toList();
  }

  Future<int> insertDebt(Debt debt) async {
    final db = await _database.database;
    return db.insert(
      'debts',
      debt.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateDebt(Debt debt) async {
    final db = await _database.database;
    await db.update(
      'debts',
      debt.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [debt.id],
    );
  }

  Future<void> deleteDebt(int id) async {
    final db = await _database.database;
    await db.delete('debts', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllDebts() async {
    final db = await _database.database;
    await db.delete('debts');
  }

  Future<void> seedDemoDebts(List<Debt> debts) async {
    final db = await _database.database;
    final batch = db.batch();

    for (final debt in debts) {
      batch.insert(
        'debts',
        debt.toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }
}
