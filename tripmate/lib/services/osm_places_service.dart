import 'dart:convert';
import 'package:http/http.dart' as http;

class OsmPlacesService {
  static const String _endpoint =
      'https://overpass-api.de/api/interpreter';

  static Future<List<Map<String, dynamic>>> getNearbyStays({
    required double lat,
    required double lng,
  }) async {
    final query = '''
      [out:json];
      node
        ["tourism"~"hotel|guest_house|hostel|resort"]
        (around:5000,$lat,$lng);
      out;
    ''';

    final response = await http.post(
      Uri.parse(_endpoint),
      body: {'data': query},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load nearby stays');
    }

    final data = json.decode(response.body);
    final List elements = data['elements'];

    return elements.map<Map<String, dynamic>>((e) {
      return {
        'name': e['tags']?['name'] ?? 'Unnamed Stay',
        'type': e['tags']?['tourism'] ?? 'stay',
        'lat': e['lat'],
        'lon': e['lon'],
      };
    }).toList();
  }
}
