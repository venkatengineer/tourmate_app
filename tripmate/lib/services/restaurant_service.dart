import 'dart:convert';
import 'package:http/http.dart' as http;

class RestaurantService {
  static Future<List<Map<String, dynamic>>> getNearbyRestaurants(
    double lat,
    double lng,
  ) async {
    final query = '''
    [out:json];
    (
      node["amenity"="restaurant"](around:5000,$lat,$lng);
      node["amenity"="fast_food"](around:5000,$lat,$lng);
      node["amenity"="cafe"](around:5000,$lat,$lng);
    );
    out;
    ''';

    final url = Uri.parse(
      'https://overpass-api.de/api/interpreter',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'data': query},
    );

    if (response.statusCode != 200) {
      throw 'Failed to load restaurants';
    }

    final data = json.decode(response.body);
    return List<Map<String, dynamic>>.from(data['elements']);
  }
}
