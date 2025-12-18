import 'package:sqflite/sqflite.dart';
import '../models/trip.dart';
import 'database_helper.dart';

class TripRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // 🔹 INSERT TRIP AND RETURN ID
  Future<int> insertTrip(Trip trip) async {
    final db = await _dbHelper.database;

    final id = await db.insert(
      'trips',
      trip.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return id;
  }

  // 🔹 GET MOST RECENT TRIP
  Future<Trip?> getLatestTrip() async {
    final db = await _dbHelper.database;

    final result = await db.query(
      'trips',
      orderBy: 'id DESC',
      limit: 1,
    );

    if (result.isNotEmpty) {
      return Trip.fromMap(result.first);
    }
    return null;
  }

  // 🔹 DELETE ALL TRIPS (USEFUL LATER)
  Future<void> deleteAllTrips() async {
    final db = await _dbHelper.database;
    await db.delete('trips');
  }
}
