import 'package:flutter/material.dart';

import 'package:lms_layered_architecture_example/model/hiking_plane.dart';
import 'package:lms_layered_architecture_example/service/hiking_service.dart';

import '../../../theme/them.dart';

class AddCheckpointScreen extends StatefulWidget {
  final HikingPlane plan;
  final HikingService hikingService;

  const AddCheckpointScreen({
    super.key,
    required this.plan,
    required this.hikingService,
  });

  @override
  State<AddCheckpointScreen> createState() => _AddCheckpointScreenState();
}

class _AddCheckpointScreenState extends State<AddCheckpointScreen> {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();
  final notesController = TextEditingController();

  bool get isValid {
    final lat = double.tryParse(latitudeController.text);
    final lng = double.tryParse(longitudeController.text);

    return nameController.text.trim().isNotEmpty &&
        lat != null &&
        lng != null &&
        lat >= -90 &&
        lat <= 90 &&
        lng >= -180 &&
        lng <= 180;
  }

  void saveCheckpoint() {
    if (!isValid) return;

    widget.hikingService.addCheckpoint(
      hikingId: widget.plan.id,
      checkPointId: 'C${widget.plan.checkpoints.length + 1}',
      checkPointName: nameController.text.trim(),
      description: descriptionController.text.trim(),
      latitude: double.parse(latitudeController.text),
      longitude: double.parse(longitudeController.text),
      notes: notesController.text.trim(),
    );
    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Add Checkpoint'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.darkGreen,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            buildTextField(
              nameController,
              'Checkpoint Name',
              'Example: Waterfall',
            ),

            buildTextField(
              descriptionController,
              'Description',
              'Enter description',
            ),

            buildTextField(
              latitudeController,
              'Latitude',
              'Example: 13.6000',
              keyboardType: TextInputType.number,
            ),

            buildTextField(
              longitudeController,
              'Longitude',
              'Example: 104.1000',
              keyboardType: TextInputType.number,
            ),

            buildTextField(notesController, 'Notes', 'Enter additional notes'),

            const SizedBox(height: 10),

            // Optional picture interface
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Text(
                    'Picture selection will be available in a future update.',
                  );
                },
                icon: const Icon(Icons.add_a_photo_outlined),
                label: const Text('Choose Picture (Optional)'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.darkGreen,
                  padding: const EdgeInsets.all(14),
                ),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isValid ? saveCheckpoint : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.iconColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
                child: const Text('Save Checkpoint'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTextField(
    TextEditingController controller,
    String label,
    String hint, {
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
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
