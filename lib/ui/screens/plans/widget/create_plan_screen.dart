import 'package:flutter/material.dart';

import '../../../../model/hiking_plane.dart';
import '../../../../model/checkpoint.dart';
import '../../../../model/destination.dart';
import '../../../../service/hiking_service.dart';
import '../../theme/them.dart';
import 'create_destination_screen.dart';

class CreatePlanScreen extends StatefulWidget {
  final HikingService hikingService;

  const CreatePlanScreen({super.key, required this.hikingService});

  @override
  State<CreatePlanScreen> createState() => _CreatePlanScreenState();
}

class _CreatePlanScreenState extends State<CreatePlanScreen> {
  final hikingNameController = TextEditingController();
  final checkpointController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();

  DateTime? selectedDate;
  HikingDifficulty selectedDifficulty = HikingDifficulty.medium;
  Destination? selectedDestination;

  // Choose hiking date
  void chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // Open destination page
  void chooseDestination() async {
    final destination = await Navigator.push<Destination>(
      context,
      MaterialPageRoute(builder: (context) => const CreateDestinationScreen()),
    );

    if (destination != null) {
      setState(() {
        selectedDestination = destination;
      });
    }
  }

  // Check whether all required fields are filled
  bool get isValid {
    return hikingNameController.text.trim().isNotEmpty &&
        selectedDate != null &&
        selectedDestination != null &&
        checkpointController.text.trim().isNotEmpty &&
        latitudeController.text.trim().isNotEmpty &&
        longitudeController.text.trim().isNotEmpty;
  }

  // Save hiking plan
  void savePlan() {
    if (!isValid) return;

    final latitude = double.tryParse(latitudeController.text);
    final longitude = double.tryParse(longitudeController.text);

    if (latitude == null ||
        longitude == null ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return;
    }

    final checkpoint = Checkpoint(
      id: 'C001',
      name: checkpointController.text.trim(),
      latitude: latitude,
      longitude: longitude,
      order: 1,
    );

    widget.hikingService.addHiking(
      hikingId: 'H001',
      hikingName: hikingNameController.text.trim(),
      hikingDate: selectedDate!,
      difficulty: selectedDifficulty,
      destination: selectedDestination!,
      checkpoint: checkpoint,
    );

    Navigator.pop(context, true);
  }

  // Dispose controllers when screen is removed
  @override
  void dispose() {
    hikingNameController.dispose();
    checkpointController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Create Hiking Plan'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.darkGreen,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          buildTextField(
            controller: hikingNameController,
            label: 'Hiking Name',
            hint: 'Enter hiking name',
          ),

          // Hiking date
          const Text(
            'Hiking Date',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: chooseDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                selectedDate == null
                    ? 'Choose Hiking Date'
                    : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.darkGreen,
                padding: const EdgeInsets.all(15),
              ),
            ),
          ),

          const SizedBox(height: 20),
          // Difficulty
          const Text(
            'Difficulty',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          DropdownButtonFormField<HikingDifficulty>(
            value: selectedDifficulty,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: HikingDifficulty.values.map((difficulty) {
              return DropdownMenuItem(
                value: difficulty,
                child: Text(difficulty.name.toUpperCase()),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selectedDifficulty = value;
                });
              }
            },
          ),

          const SizedBox(height: 20),
          // Destination
          const Text(
            'Destination',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: chooseDestination,
              icon: const Icon(Icons.location_on_outlined),
              label: Text(
                selectedDestination == null
                    ? 'Choose Destination'
                    : '${selectedDestination!.name}, ${selectedDestination!.province}',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.darkGreen,
                padding: const EdgeInsets.all(15),
              ),
            ),
          ),

          const SizedBox(height: 20),
          // First checkpoint
          buildTextField(
            controller: checkpointController,
            label: 'First Checkpoint',
            hint: 'Enter checkpoint name',
          ),
          buildTextField(
            controller: latitudeController,
            label: 'Checkpoint Latitude',
            hint: 'Example: 13.6100',
            keyboardType: TextInputType.number,
          ),
          buildTextField(
            controller: longitudeController,
            label: 'Checkpoint Longitude',
            hint: 'Example: 104.1100',
            keyboardType: TextInputType.number,
          ),

          const SizedBox(height: 25),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isValid ? savePlan : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.iconColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Create Hiking Plan'),
            ),
          ),
        ],
      ),
    );
  }

  // Reusable text field
  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: (value) => setState(() {}),
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
