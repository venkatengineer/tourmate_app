import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/osm_places_service.dart';

class NearbyStaysScreen extends StatefulWidget {
  const NearbyStaysScreen({super.key});

  @override
  State<NearbyStaysScreen> createState() => _NearbyStaysScreenState();
}

class _NearbyStaysScreenState extends State<NearbyStaysScreen> {
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> stays = [];

  @override
  void initState() {
    super.initState();
    _loadStays();
  }

  Future<void> _loadStays() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          error = 'Location permission denied';
          loading = false;
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final result = await OsmPlacesService.getNearbyStays(
        lat: position.latitude,
        lng: position.longitude,
      );

      setState(() {
        stays = result;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  void _openMaps(double lat, double lng) async {
    final url =
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Stays'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            error!,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (stays.isEmpty) {
      return const Center(child: Text('No nearby stays found'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: stays.length,
      itemBuilder: (_, index) {
        final s = stays[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.hotel),
            title: Text(s['name']),
            subtitle: Text(
              s['type'].toString().replaceAll('_', ' ').toUpperCase(),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.navigation),
              onPressed: () {
                _openMaps(s['lat'], s['lon']);
              },
            ),
          ),
        );
      },
    );
  }
}
