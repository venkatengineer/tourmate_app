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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tripId': tripId,
      'date': date,
      'place': place,
    };
  }

  factory ItineraryDay.fromMap(Map<String, dynamic> map) {
    return ItineraryDay(
      id: map['id'],
      tripId: map['tripId'],
      date: map['date'],
      place: map['place'],
    );
  }
}
