class Trip {
  final int? id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final String carBrand;
  final String carModel;
  final String fuelType;
  final double mileage;

  Trip({
    this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.carBrand,
    required this.carModel,
    required this.fuelType,
    required this.mileage,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'carBrand': carBrand,
      'carModel': carModel,
      'fuelType': fuelType,
      'mileage': mileage,
    };
  }

  factory Trip.fromMap(Map<String, dynamic> map) {
    return Trip(
      id: map['id'],
      name: map['name'],
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      carBrand: map['carBrand'],
      carModel: map['carModel'],
      fuelType: map['fuelType'],
      mileage: map['mileage'],
    );
  }
}
