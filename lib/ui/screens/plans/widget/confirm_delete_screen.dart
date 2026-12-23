
import 'package:flutter/material.dart';
import 'package:lms_layered_architecture_example/model/hiking_plane.dart';

import '../../theme/them.dart';

class ConfirmDeleteScreen extends StatelessWidget {
  final HikingPlane plan;

  const ConfirmDeleteScreen({
    super.key,
    required this.plan,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Delete'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.darkGreen,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Icon(
              Icons.delete_outline,
              size: 60,
              color: Colors.red,
            ),

            const SizedBox(height: 20),

            Text(
              'Are you sure you want to delete ${plan.name}?',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppTheme.darkGreen,
              ),
            ),

            const SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [

                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, true);
                  },
                  child: const Text('Delete'),
                ),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                  child: const Text('Cancel'),
                ),

              ],
            ),
          ],
        ),
      ),
    );
  }
}
