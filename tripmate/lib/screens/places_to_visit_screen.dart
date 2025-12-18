import 'package:flutter/material.dart';
import '../services/places_service.dart';
import '../db/place_repository.dart';
import '../models/place.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class PlacesToVisitScreen extends StatefulWidget {
  final String city;
  const PlacesToVisitScreen({super.key, required this.city});

  @override
  State<PlacesToVisitScreen> createState() => _PlacesToVisitScreenState();
}

class _PlacesToVisitScreenState extends State<PlacesToVisitScreen> {
  bool loading = true;
  List<String> places = [];

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  Future<void> _loadPlaces() async {
    final connectivity = await Connectivity().checkConnectivity();

    if (connectivity != ConnectivityResult.none) {
      // 🌐 ONLINE
      final result =
          await PlacesService.getPlacesToVisit(widget.city);

      places = result.map<String>((e) => e['name']).toList();
    } else {
      // 📦 OFFLINE
      final local =
          await PlaceRepository().getPlacesByCity(widget.city);

      places = local.map((e) => e.name).toList();
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Places in ${widget.city}'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: places.length,
              itemBuilder: (_, i) => ListTile(
                leading: const Icon(Icons.place),
                title: Text(places[i]),
              ),
            ),
    );
  }
}
