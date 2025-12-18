import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class PlacesService {
  static final String _apiKey =
      dotenv.env['GOOGLE_PLACES_API_KEY'] ?? '';

  // 🔹 RECOMMENDED PLACES (USED IN HOME SCREEN)
  static Future<List<String>> getRecommendedPlaces(String city) async {
    if (_apiKey.isEmpty) return [];

    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/textsearch/json'
      '?query=top+tourist+places+in+$city'
      '&type=tourist_attraction'
      '&key=$_apiKey',
    );

    debugPrint('RECOMMENDED PLACES URL: $url');

    final response = await http.get(url);
    final data = json.decode(response.body);

    if (data['status'] != 'OK') {
      debugPrint('PLACES ERROR: ${data['status']}');
      return [];
    }

    return (data['results'] as List)
        .take(6)
        .map<String>((e) => e['name'])
        .toList();
  }

  // 🔹 PLACES TO VISIT (FULL LIST – OPTIONAL USE)
  static Future<List<dynamic>> getPlacesToVisit(String city) async {
    if (_apiKey.isEmpty) return [];

    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/textsearch/json'
      '?query=top+tourist+places+in+$city'
      '&type=tourist_attraction'
      '&key=$_apiKey',
    );

    final response = await http.get(url);
    final data = json.decode(response.body);

    if (data['status'] != 'OK') {
      return [];
    }

    return data['results'];
  }

  // 🔹 NEARBY FUEL STATIONS
  static Future<List<dynamic>> getNearbyFuelStations(
      double lat, double lng) async {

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
    final data = json.decode(response.body);

    if (data['status'] != 'OK') {
      throw data['error_message'] ??
          'Google Places error: ${data['status']}';
    }

    return data['results'] as List<dynamic>;
  }
}
