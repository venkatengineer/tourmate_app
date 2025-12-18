import 'package:flutter/material.dart';

import '../services/wikipedia_service.dart';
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

  final ItineraryRepository itineraryRepo = ItineraryRepository();

  @override
  void initState() {
    super.initState();
    _loadItinerary();
  }

  Future<void> _loadItinerary() async {
    final trip = await TripRepository().getLatestTrip();
    if (trip == null || trip.id == null) return;

    activeTrip = trip;

    final saved = await itineraryRepo.getItinerary(trip.id!);

    if (saved.isNotEmpty) {
      setState(() => days = saved);
      return;
    }

    // 🔹 Generate days if not exists
    final List<ItineraryDay> generated = [];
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

    final List<ItineraryDay> savedDays = [];
    for (final day in generated) {
      final inserted = await itineraryRepo.insertDay(day);
      savedDays.add(inserted);
    }

    setState(() => days = savedDays);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Itinerary')),
      body: days.isEmpty
          ? const Center(child: CircularProgressIndicator())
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
      margin: const EdgeInsets.only(bottom: 16),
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
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),

          const SizedBox(height: 12),

          /// CITY INPUT
          TextFormField(
            initialValue: day.place,
            decoration: const InputDecoration(
              labelText: 'City / Location',
              border: OutlineInputBorder(),
            ),
            onFieldSubmitted: (value) async {
              if (value.trim().isEmpty || day.id == null) return;

              final updated = day.copyWith(place: value.trim());
              await itineraryRepo.updateDay(updated);

              setState(() {
                days[index] = updated;
              });
            },
          ),

          /// 🔥 RECOMMENDED PLACES (WIKIPEDIA)
          if (day.place.isNotEmpty)
            FutureBuilder<List<Map<String, String>>>(
              future: WikipediaService.getPlacesToVisit(day.place),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: LinearProgressIndicator(),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text('No recommendations found'),
                  );
                }

                final places = snapshot.data!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    const Text(
                      'Recommended Places',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),

                    ...places.take(5).map(
                      (p) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.place),
                          title: Text(p['title']!),
                          subtitle: Text(
                            p['snippet']!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
