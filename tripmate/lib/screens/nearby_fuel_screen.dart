import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/places_service.dart';
import 'package:url_launcher/url_launcher.dart';

class NearbyFuelScreen extends StatefulWidget {
  const NearbyFuelScreen({super.key});

  @override
  State<NearbyFuelScreen> createState() => _NearbyFuelScreenState();
}

class _NearbyFuelScreenState extends State<NearbyFuelScreen> {
  bool isLoading = true;
  String? error;
  Position? userPosition;

  List<dynamic> stations = [];

  @override
  void initState() {
    super.initState();
    _loadFuelStations();
  }

  Future<void> _loadFuelStations() async {
    try {
      // 🔐 Permission check
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          error = 'Location permission permanently denied';
          isLoading = false;
        });
        return;
      }

      // 📍 Get current position
userPosition = await Geolocator.getCurrentPosition(
  desiredAccuracy: LocationAccuracy.high,
);


      // ⛽ Fetch fuel stations
final result = await PlacesService.getNearbyFuelStations(
  userPosition!.latitude,
  userPosition!.longitude,
);
for (var station in result) {
  final lat = station['geometry']['location']['lat'];
  final lng = station['geometry']['location']['lng'];

  final distance = Geolocator.distanceBetween(
    userPosition!.latitude,
    userPosition!.longitude,
    lat,
    lng,
  );

  station['distance'] = distance; // in meters
}

// 🔥 SORT BY NEAREST
result.sort((a, b) =>
    (a['distance'] as double).compareTo(b['distance'] as double));



      setState(() {
        stations = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Fuel Stations')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // ⏳ LOADING
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // ❌ ERROR
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    // 📭 EMPTY RESULT
    if (stations.isEmpty) {
      return const Center(child: Text('No fuel stations found nearby'));
    }

    // ⛽ LIST
    return ListView.builder(
      itemCount: stations.length,
      itemBuilder: (context, index) {
        final s = stations[index];
        final name = s['name'] ?? 'Unknown';
        final address = s['vicinity'] ?? '';
        final lat = s['geometry']['location']['lat'];
        final lng = s['geometry']['location']['lng'];

        return Card(
          margin: const EdgeInsets.all(12),
          child: ListTile(
            leading: const Icon(Icons.local_gas_station),
            title: Text(name),
            subtitle: Text(
  '$address\n${(s['distance'] / 1000).toStringAsFixed(2)} km away',
),
isThreeLine: true,
// what is three state i dont know just this ai said to add this ai slop so i added this shii idk what to do gng

            trailing: IconButton(
              icon: const Icon(Icons.navigation),
              onPressed: () {
                _openMaps(lat, lng);
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _openMaps(double lat, double lng) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
