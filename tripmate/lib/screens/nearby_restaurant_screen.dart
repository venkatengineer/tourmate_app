import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/restaurant_service.dart';

class NearbyRestaurantScreen extends StatefulWidget {
  const NearbyRestaurantScreen({super.key});

  @override
  State<NearbyRestaurantScreen> createState() =>
      _NearbyRestaurantScreenState();
}

class _NearbyRestaurantScreenState extends State<NearbyRestaurantScreen> {
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> restaurants = [];

  @override
  void initState() {
    super.initState();
    _loadRestaurants();
  }

  Future<void> _loadRestaurants() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw 'Location permission required';
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final result = await RestaurantService.getNearbyRestaurants(
        pos.latitude,
        pos.longitude,
      );

      setState(() {
        restaurants = result;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  void _openMap(double lat, double lng) async {
    final url =
        'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Restaurants')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      error!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: restaurants.length,
                  itemBuilder: (_, i) {
                    final r = restaurants[i];
                    final tags = r['tags'] ?? {};
                    final name = tags['name'] ?? 'Unnamed Restaurant';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const Icon(Icons.restaurant),
                        title: Text(name),
                        subtitle: Text(
                          tags['cuisine'] ?? tags['amenity'] ?? '',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.navigation),
                          onPressed: () => _openMap(
                            r['lat'],
                            r['lon'],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
