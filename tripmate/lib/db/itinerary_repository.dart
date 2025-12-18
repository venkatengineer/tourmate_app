import 'package:sqflite/sqflite.dart';
import '../models/itinerary_day.dart';
import 'database_helper.dart';

class ItineraryRepository {
  final dbHelper = DatabaseHelper();

  Future<List<ItineraryDay>> getItinerary(int tripId) async {
    final db = await dbHelper.database;
    final result = await db.query(
      'itinerary',
      where: 'tripId = ?',
      whereArgs: [tripId],
    );

    return result.map((e) => ItineraryDay.fromMap(e)).toList();
  }

  Future<void> insertDay(ItineraryDay day) async {
    final db = await dbHelper.database;
    await db.insert(
      'itinerary',
      day.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateDay(ItineraryDay day) async {
    final db = await dbHelper.database;
    await db.update(
      'itinerary',
      day.toMap(),
      where: 'id = ?',
      whereArgs: [day.id],
    );
  }
}
