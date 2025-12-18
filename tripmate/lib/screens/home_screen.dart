import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'trip_setup_screen.dart';
import 'itinerary_screen.dart';
import 'expense_screen.dart';
import 'nearby_fuel_screen.dart';
import 'nearby_stays_screen.dart';
import 'nearby_restaurant_screen.dart';

import '../db/trip_repository.dart';
import '../db/itinerary_repository.dart';
import '../models/trip.dart';
import '../services/places_service.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({Key? key}) : super(key: key);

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
    if (!mounted) return;

    setState(() {
      activeTrip = trip;
    });

    if (trip != null) {
      await _loadRecommendedPlaces();
    }
  }

  Future<void> _loadRecommendedPlaces() async {
    if (activeTrip == null || activeTrip!.id == null) return;

    final itineraryRepo = ItineraryRepository();
    final days = await itineraryRepo.getItinerary(activeTrip!.id!);

    if (days.isEmpty) return;

    final cityDay = days.firstWhere(
      (d) => d.place.isNotEmpty,
      orElse: () => days.first,
    );

    if (cityDay.place.isEmpty) return;

    setState(() {
      loadingPlaces = true;
    });

    final places =
        await PlacesService.getRecommendedPlaces(cityDay.place);

    if (!mounted) return;

    setState(() {
      recommendedPlaces = places;
      loadingPlaces = false;
    });
  }

  void _openInMaps(String place) async {
    final query = Uri.encodeComponent(place);
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$query',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blue,
        title: Text(
          'TripMate',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            

            /// ACTIVE TRIP CARD
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue, Colors.lightBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active Trip',
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    activeTrip?.name ?? 'No Active Trip',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    activeTrip == null
                        ? 'Create a trip to get started'
                        : '${activeTrip!.startDate.day}/${activeTrip!.startDate.month}'
                          ' → ${activeTrip!.endDate.day}/${activeTrip!.endDate.month}',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            SizedBox(height: 28),

            /// QUICK ACTIONS
            Text(
              'Quick Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 14),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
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
                      MaterialPageRoute(builder: (_) => TripSetupScreen()),
                    );
                    _loadTrip();
                  },
                ),

                _ActionCard(
                  icon: Icons.map,
                  label: 'Itinerary',
                  color: Colors.blue,
                  onTap: () {
                    if (activeTrip == null) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ItineraryScreen()),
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
                      MaterialPageRoute(builder: (_) => NearbyFuelScreen()),
                    );
                  },
                ),

                _ActionCard(
                  icon: Icons.hotel,
                  label: 'Nearby Stays',
                  color: Colors.teal,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => NearbyStaysScreen()),
                    );
                  },
                ),

                _ActionCard(
                  icon: Icons.restaurant,
                  label: 'Restaurants',
                  color: Colors.deepOrange,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => NearbyRestaurantScreen()),
                    );
                  },
                ),

                _ActionCard(
                  icon: Icons.attach_money,
                  label: 'Expenses',
                  color: Colors.orange,
                  onTap: () {
                    if (activeTrip == null) return;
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

            SizedBox(height: 28),

            /// RECOMMENDED PLACES
            Text(
              'Recommended Places',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),

            loadingPlaces
                ? Center(child: CircularProgressIndicator())
                : recommendedPlaces.isEmpty
                    ? Text(
                        'Add a city in itinerary to see places to visit',
                        style: TextStyle(color: Colors.grey),
                      )
                    : SizedBox(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: recommendedPlaces.length,
                          itemBuilder: (_, i) {
                            return GestureDetector(
                              onTap: () => _openInMaps(recommendedPlaces[i]),
                              child: Container(
                                width: 180,
                                margin: EdgeInsets.only(right: 12),
                                padding: EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12.withOpacity(0.05),
                                      blurRadius: 6,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.place, color: Colors.blue),
                                    SizedBox(height: 8),
                                    Text(
                                      recommendedPlaces[i],
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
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
          
          SizedBox(height: 40),

Center(
  child: Text(
    'Developed by Venkat Badhrinarayanan',
    style: TextStyle(
      fontSize: 12,
      color: Colors.grey,
      fontWeight: FontWeight.w500,
    ),
  ),
),

SizedBox(height: 16),
],
        ),
        
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  _ActionCard({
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
              offset: Offset(0, 4),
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
            SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
