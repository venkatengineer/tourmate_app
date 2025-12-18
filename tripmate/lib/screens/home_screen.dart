import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'nearby_fuel_screen.dart';
import 'trip_setup_screen.dart';
import 'itinerary_screen.dart';
import 'expense_screen.dart';

import '../db/trip_repository.dart';
import '../db/itinerary_repository.dart';
import '../models/trip.dart';
import '../services/places_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Trip? activeTrip;

  bool loadingPlaces = false;
  List<String> recommendedPlaces = [];

  @override
  void initState() {
    super.initState();
    _loadTrip();
  }

  Future<void> _loadTrip() async {
    final trip = await TripRepository().getLatestTrip();
    setState(() {
      activeTrip = trip;
    });

    if (trip != null) {
      await _loadRecommendedPlaces();
    }
  }

  /// 🔹 Load recommended places based on itinerary city
  Future<void> _loadRecommendedPlaces() async {
    if (activeTrip == null) return;

    final itineraryRepo = ItineraryRepository();
    final days = await itineraryRepo.getItinerary(activeTrip!.id!);

    if (days.isEmpty) return;

    // Pick first entered city
    final cityDay = days.firstWhere(
      (d) => d.place.isNotEmpty,
      orElse: () => days.first,
    );

    if (cityDay.place.isEmpty) return;

    setState(() => loadingPlaces = true);

    final places =
        await PlacesService.getRecommendedPlaces(cityDay.place);

    setState(() {
      recommendedPlaces = places;
      loadingPlaces = false;
    });
  }

  void _openInMaps(String place) async {
    final query = Uri.encodeComponent(place);
    final url =
        'https://www.google.com/maps/search/?api=1&query=$query';

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blue,
        title: const Text(
          'TripMate',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🔹 HEADER CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.blue, Colors.lightBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Active Trip',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    activeTrip?.name ?? 'No Active Trip',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    activeTrip == null
                        ? 'Create a trip to get started'
                        : '${activeTrip!.startDate.day}/${activeTrip!.startDate.month}'
                          ' → ${activeTrip!.endDate.day}/${activeTrip!.endDate.month}',
                    style: const TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 12),

                  if (activeTrip != null)
                    Row(
                      children: [
                        const Icon(Icons.local_gas_station,
                            color: Colors.white, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          'Mileage: ${activeTrip!.mileage} km/l',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // 🔹 QUICK ACTIONS
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              children: [

                _ActionCard(
                  icon: Icons.flag,
                  label: 'Plan Trip',
                  color: Colors.green,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TripSetupScreen(),
                      ),
                    );
                    _loadTrip();
                  },
                ),

                _ActionCard(
                  icon: Icons.map,
                  label: 'Itinerary',
                  color: Colors.blue,
                  onTap: () {
                    if (activeTrip == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Create a trip first')),
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ItineraryScreen(),
                      ),
                    );
                  },
                ),

                _ActionCard(
                  icon: Icons.local_gas_station,
                  label: 'Nearby Fuel',
                  color: Colors.red,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NearbyFuelScreen(),
                      ),
                    );
                  },
                ),

                _ActionCard(
                  icon: Icons.attach_money,
                  label: 'Expenses',
                  color: Colors.orange,
                  onTap: () {
                    if (activeTrip == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Create a trip first')),
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ExpenseScreen(trip: activeTrip!),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 28),

            // 🔹 RECOMMENDED PLACES
            const Text(
              'Recommended Places',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (loadingPlaces)
              const Center(child: CircularProgressIndicator())
            else if (recommendedPlaces.isEmpty)
              const Text(
                'Add a city in itinerary to see places to visit',
                style: TextStyle(color: Colors.grey),
              )
            else
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: recommendedPlaces.length,
                  itemBuilder: (_, i) {
                    return GestureDetector(
                      onTap: () => _openInMaps(recommendedPlaces[i]),
                      child: Container(
                        width: 180,
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12.withOpacity(0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.place, color: Colors.blue),
                            const SizedBox(height: 8),
                            Text(
                              recommendedPlaces[i],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// 🔹 ACTION CARD
class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              radius: 28,
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
