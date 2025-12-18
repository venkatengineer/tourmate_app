import 'database_helper.dart';
import '../models/place.dart';

class PlaceRepository {
  final _dbHelper = DatabaseHelper();

  Future<void> insertPlaces(List<Place> places) async {
    final db = await _dbHelper.database;
    final batch = db.batch();

    for (var p in places) {
      batch.insert('places', p.toMap());
    }

    await batch.commit(noResult: true);
  }

  Future<List<Place>> getPlacesByCity(String city) async {
    final db = await _dbHelper.database;

    final result = await db.query(
      'places',
      where: 'city = ?',
      whereArgs: [city],
    );

    return result.map((e) => Place.fromMap(e)).toList();
  }
}
