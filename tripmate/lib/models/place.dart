class Place {
  final int? id;
  final String city;
  final String name;
  final String description;

  Place({
    this.id,
    required this.city,
    required this.name,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'city': city,
      'name': name,
      'description': description,
    };
  }

  factory Place.fromMap(Map<String, dynamic> map) {
    return Place(
      id: map['id'],
      city: map['city'],
      name: map['name'],
      description: map['description'],
    );
  }
}
