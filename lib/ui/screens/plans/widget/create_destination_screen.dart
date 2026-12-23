import 'package:flutter/material.dart';

import '../../theme/them.dart';
import '../../../../model/destination.dart';

class CreateDestinationScreen extends StatefulWidget {
  const CreateDestinationScreen({super.key});

  @override
  State<CreateDestinationScreen> createState() =>
      _CreateDestinationScreenState();
}

class _CreateDestinationScreenState extends State<CreateDestinationScreen> {
  final idController = TextEditingController();
  final nameController = TextEditingController();
  final provinceController = TextEditingController();
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();

  bool get isValid {
    return idController.text.trim().isNotEmpty &&
        nameController.text.trim().isNotEmpty &&
        provinceController.text.trim().isNotEmpty &&
        latitudeController.text.trim().isNotEmpty &&
        longitudeController.text.trim().isNotEmpty;
  }

  void saveDesination() {
    if (!isValid) {
      return;
    }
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

    final destination = Destination(
      id: idController.text.trim(),
      name: nameController.text.trim(),
      province: provinceController.text.trim(),
      latitude: latitude,
      longitude: longitude,
    );

    Navigator.pop(context, destination);
  }

  @override
  void dispose() {
    idController.dispose();
    nameController.dispose();
    provinceController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Add Destination'),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Destination Information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            buildTextField(
              controller: idController,
              label: 'Destination ID',
              hint: 'Example: D001',
            ),
            buildTextField(
              controller: nameController,
              label: 'Destination Name',
              hint: 'Example: Phnom Kulen',
            ),
            buildTextField(
              controller: provinceController,
              label: 'Province',
              hint: 'Example: Siem Reap',
            ),
            buildTextField(
              controller: latitudeController,
              label: 'Latitude',
              hint: 'Example: 13.6000',
              keyboardType: TextInputType.number,
            ),
            buildTextField(
              controller: longitudeController,
              label: 'Longitude',
              hint: 'Example: 104.1000',
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isValid ? saveDesination : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:AppTheme.iconColor ,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
                child: const Text('Save Destination'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // widget is the function return a flutter widget
  Widget buildTextField({
    required TextEditingController
    controller, // control and gets the text entered by the user
    required String label,
    required String hint,
    TextInputType keyboardType =
        TextInputType.text, // default keyboard is a normal text keyboard
  }) {
    return Padding(
      padding: const EdgeInsets.all(15),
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
