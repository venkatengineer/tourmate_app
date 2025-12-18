import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';
import '../models/itinerary_day.dart';

class ItineraryRepository {
  // 🔥 THIS WAS MISSING
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<ItineraryDay>> getItinerary(int tripId) async {
    final db = await _dbHelper.database;

    final result = await db.query(
      'itinerary',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'id ASC',
    );

    return result.map((e) => ItineraryDay.fromMap(e)).toList();
  }

  /// Insert a day and RETURN it with ID
  Future<ItineraryDay> insertDay(ItineraryDay day) async {
    final db = await _dbHelper.database;

    final id = await db.insert(
      'itinerary',
      day.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return day.copyWith(id: id);
  }

  /// Update existing day (ID MUST NOT BE NULL)
  Future<void> updateDay(ItineraryDay day) async {
    if (day.id == null) {
      throw Exception('Cannot update itinerary day without ID');
    }

    final db = await _dbHelper.database;

    await db.update(
      'itinerary',
      day.toMap(),
      where: 'id = ?',
      whereArgs: [day.id],
    );
  }

  Future<void> deleteItineraryForTrip(int tripId) async {
    final db = await _dbHelper.database;

    await db.delete(
      'itinerary',
      where: 'trip_id = ?',
      whereArgs: [tripId],
    );
  }
}
