import 'package:sqflite/sqflite.dart';
import '../models/expense.dart';
import 'database_helper.dart';

class ExpenseRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<int> insertExpense(Expense expense) async {
    final db = await _dbHelper.database;
    return await db.insert('expenses', expense.toMap());
  }

Future<List<Expense>> getExpensesByTrip(int tripId) async {
  final db = await _dbHelper.database;

  final result = await db.query(
    'expenses',
    where: 'trip_id = ?',
    whereArgs: [tripId],
    orderBy: 'date DESC',
  );

  return result.map((e) => Expense.fromMap(e)).toList();
}


  Future<double> getTotalExpense(int tripId) async {
    final db = await _dbHelper.database;

    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM expenses WHERE trip_id = ?',
      [tripId],
    );

    return (result.first['total'] as double?) ?? 0.0;
  }
}
