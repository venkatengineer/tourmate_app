class ItineraryDay {
  final int? id;
  final int tripId;
  final String date;
  final String place;

  ItineraryDay({
    this.id,
    required this.tripId,
    required this.date,
    required this.place,
  });

  ItineraryDay copyWith({
    int? id,
    int? tripId,
    String? date,
    String? place,
  }) {
    return ItineraryDay(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      date: date ?? this.date,
      place: place ?? this.place,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trip_id': tripId,
      'date': date,
      'place': place,
    };
  }

  factory ItineraryDay.fromMap(Map<String, dynamic> map) {
    return ItineraryDay(
      id: map['id'],
      tripId: map['trip_id'],
      date: map['date'],
      place: map['place'],
    );
  }
}
