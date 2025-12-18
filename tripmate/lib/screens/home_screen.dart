import 'package:flutter/material.dart';
import 'nearby_fuel_screen.dart';

import 'trip_setup_screen.dart';
import 'itinerary_screen.dart';
 // 👈 use your actual file name

import '../db/trip_repository.dart';
import '../models/trip.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Trip? activeTrip;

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
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TripSetupScreen(),
                      ),
                    );

                    // ✅ USE RETURNED TRIP
                    if (result is Trip) {
                      setState(() {
                        activeTrip = result;
                      });
                    } else {
                      // fallback (app restart, etc.)
                      _loadTrip();
                    }
                  },
                ),
                _ActionCard(
                  icon: Icons.map,
                  label: 'Itinerary',
                  color: Colors.blue,
                  onTap: () {
                    if (activeTrip == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Create a trip first'),
                        ),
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
                    // TODO
                  },
                ),
                _ActionCard(
                  icon: Icons.checklist,
                  label: 'Checklist',
                  color: Colors.purple,
                  onTap: () {
                    // TODO
                  },
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              'Today\'s Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _summaryCard(),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning, color: Colors.red),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Night travel ahead. Drive carefully.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            const Row(
              children: [
                Icon(Icons.wifi_off, size: 18, color: Colors.grey),
                SizedBox(width: 6),
                Text(
                  'Offline mode enabled',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _summaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child:  Column(
        children: [
          _SummaryRow(title: 'Distance', value: '--'),
          Divider(),
          _SummaryRow(title: 'Fuel Needed', value: '--'),
          Divider(),
          _SummaryRow(title: 'Spent Today', value: '--'),
        ],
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

// 🔹 SUMMARY ROW
class _SummaryRow extends StatelessWidget {
  final String title;
  final String value;

  const _SummaryRow({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
