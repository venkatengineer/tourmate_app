import 'package:flutter/material.dart';

import '../db/trip_repository.dart';
import '../models/trip.dart';

class TripSetupScreen extends StatefulWidget {
  const TripSetupScreen({super.key});

  @override
  State<TripSetupScreen> createState() => _TripSetupScreenState();
}

class _TripSetupScreenState extends State<TripSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _tripNameController = TextEditingController();
  final TextEditingController _carModelController = TextEditingController();
  final TextEditingController _mileageController = TextEditingController();

  DateTime? startDate;
  DateTime? endDate;

  String carBrand = 'Hyundai';
  String fuelType = 'Petrol';

  final List<String> brands = ['Hyundai', 'Tata', 'Kia', 'Maruti'];
  final List<String> fuelTypes = ['Petrol', 'Diesel'];

  // 🔹 DATE PICKER
  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        isStart ? startDate = picked : endDate = picked;
      });
    }
  }

  // 🔹 SAVE TRIP
 Future<void> _saveTrip() async {
  if (!_formKey.currentState!.validate()) return;

  if (startDate == null || endDate == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please select start and end dates')),
    );
    return;
  }

  final mileage = double.tryParse(_mileageController.text);
  if (mileage == null || mileage <= 0) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Enter a valid mileage')),
    );
    return;
  }

  // 🔹 Create trip WITHOUT id
  final trip = Trip(
    name: _tripNameController.text,
    startDate: startDate!,
    endDate: endDate!,
    carBrand: carBrand,
    carModel: _carModelController.text,
    fuelType: fuelType,
    mileage: mileage,
  );

  // 🔥 INSERT AND GET GENERATED ID
  final int tripId = await TripRepository().insertTrip(trip);

  // 🔹 Create trip WITH id
  final savedTrip = Trip(
    id: tripId,
    name: trip.name,
    startDate: trip.startDate,
    endDate: trip.endDate,
    carBrand: trip.carBrand,
    carModel: trip.carModel,
    fuelType: trip.fuelType,
    mileage: trip.mileage,
  );

  // 🔥 RETURN FULL TRIP OBJECT
  Navigator.pop(context, savedTrip);
}


  // 🔹 CLEANUP
  @override
  void dispose() {
    _tripNameController.dispose();
    _carModelController.dispose();
    _mileageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip Setup'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Trip Details'),
              _textField(_tripNameController, 'Trip Name'),

              const SizedBox(height: 16),

              _sectionTitle('Dates'),
              Row(
                children: [
                  Expanded(
                    child: _dateButton(
                      'Start Date',
                      startDate,
                      () => _pickDate(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dateButton(
                      'End Date',
                      endDate,
                      () => _pickDate(false),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              _sectionTitle('Car Details'),

              _dropdown(
                'Car Brand',
                carBrand,
                brands,
                (val) => setState(() => carBrand = val!),
              ),

              _textField(_carModelController, 'Car Model'),

              _dropdown(
                'Fuel Type',
                fuelType,
                fuelTypes,
                (val) => setState(() => fuelType = val!),
              ),

              _textField(
                _mileageController,
                'Mileage (km/l)',
                isNumber: true,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveTrip,
                  child: const Text(
                    'Save Trip',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 UI HELPERS

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType:
            isNumber ? TextInputType.number : TextInputType.text,
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _dropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: value,
        items: items
            .map(
              (e) => DropdownMenuItem(
                value: e,
                child: Text(e),
              ),
            )
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _dateButton(
    String label,
    DateTime? date,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 55,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          date == null
              ? label
              : '${date.day}/${date.month}/${date.year}',
        ),
      ),
    );
  }
}
