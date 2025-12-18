import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart'; // ✅ for debugPrint

class PlacesService {
  static final String _apiKey =
      dotenv.env['GOOGLE_PLACES_API_KEY'] ?? '';

  static Future<List<dynamic>> getNearbyFuelStations(
      double lat, double lng) async {

    debugPrint('API KEY LOADED: ${_apiKey.isNotEmpty}');

    if (_apiKey.isEmpty) {
      throw 'Google API key not loaded';
    }

    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/nearbysearch/json'
      '?location=$lat,$lng'
      '&radius=5000'
      '&type=gas_station'
      '&key=$_apiKey',
    );

    debugPrint('PLACES URL: $url');

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw 'HTTP error: ${response.statusCode}';
    }

    final data = json.decode(response.body);

    debugPrint('PLACES STATUS: ${data['status']}');
    debugPrint('RESULT COUNT: ${data['results']?.length}');

    // 🔴 IMPORTANT: handle Google errors explicitly
    if (data['status'] != 'OK') {
      throw data['error_message'] ??
          'Google Places error: ${data['status']}';
    }

    return data['results'] as List<dynamic>;
  }
}
