import 'package:flutter/material.dart';

import '../db/trip_repository.dart';
import '../db/itinerary_repository.dart';
import '../models/trip.dart';
import '../models/itinerary_day.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  Trip? activeTrip;
  List<ItineraryDay> days = [];

  @override
  void initState() {
    super.initState();
    _loadItinerary();
  }

  Future<void> _loadItinerary() async {
    final trip = await TripRepository().getLatestTrip();
    if (trip == null) return;

    activeTrip = trip;

    final repo = ItineraryRepository();
    final savedDays = await repo.getItinerary(trip.id!);

    if (savedDays.isNotEmpty) {
      setState(() => days = savedDays);
      return;
    }

    // 🔹 Generate days from trip dates
    final generated = <ItineraryDay>[];
    DateTime current = trip.startDate;

    while (!current.isAfter(trip.endDate)) {
      generated.add(
        ItineraryDay(
          tripId: trip.id!,
          date: '${current.day}/${current.month}/${current.year}',
          place: '',
        ),
      );
      current = current.add(const Duration(days: 1));
    }

    for (final day in generated) {
      await repo.insertDay(day);
    }

    setState(() => days = generated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Itinerary'),
      ),
      body: days.isEmpty
          ? const Center(child: Text('No itinerary found'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: days.length,
              itemBuilder: (_, index) => _dayCard(index),
            ),
    );
  }

  Widget _dayCard(int index) {
    final day = days[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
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
          Text(
            'Day ${index + 1} • ${day.date}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: day.place,
            decoration: const InputDecoration(
              labelText: 'Location / City',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) async {
              final updated = ItineraryDay(
                id: day.id,
                tripId: day.tripId,
                date: day.date,
                place: value,
              );

              await ItineraryRepository().updateDay(updated);
              days[index] = updated;
            },
          ),
        ],
      ),
    );
  }
}
