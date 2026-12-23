import 'package:flutter/material.dart';

import 'package:lms_layered_architecture_example/model/hiking_plane.dart';
import 'package:lms_layered_architecture_example/service/hiking_service.dart';
import 'package:lms_layered_architecture_example/ui/screens/plans/widget/checkpoint/checkpoints_screen.dart';
import 'package:lms_layered_architecture_example/ui/widget/info_row.dart';

import '../theme/them.dart';
import 'widget/confirm_delete_screen.dart';

class PlanDetailsScreen extends StatefulWidget {
  final HikingPlane plan;
  final HikingService hikingService;

  const PlanDetailsScreen({
    super.key,
    required this.plan,
    required this.hikingService,
  });

  @override
  State<PlanDetailsScreen> createState() => _PlanDetailsScreenState();
}

class _PlanDetailsScreenState extends State<PlanDetailsScreen> {
  // Format date
  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Calculate distance
  String formatDistance() {
    final distance = widget.hikingService.computedTotalTraikDistance(
      widget.plan.id,
    );

    return '${(distance / 1000).toStringAsFixed(2)} km';
  }

  // Start hiking
  void startHiking() {
    widget.hikingService.startHiking(widget.plan.id);

    setState(() {});
  }

  // View checkpoints
  void viewCheckpoints() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: ((context) {
          return CheckpointsScreen(
            plan: widget.plan,
            hikingService: widget.hikingService,
          );
        }),
      ),
    );
    if (!mounted) return;

    if (result == true) {
      setState(() {
        {}
      });
    }
  }

  // Delete hiking plan
  void deletePlan() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return ConfirmDeleteScreen(plan: widget.plan);
        },
      ),
    );
    if (result == true && mounted) {
      widget.hikingService.deleteHiking(widget.plan.id);
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,

      appBar: AppBar(
        title: const Text('Plan Details'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.darkGreen,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hiking Information
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGreen,
                    ),
                  ),

                  const SizedBox(height: 15),

                  InfoRow(
                    icon: Icons.calendar_today,
                    title: 'Date',
                    value: formatDate(plan.hikingDate),
                  ),

                  InfoRow(
                    icon: Icons.route,
                    title: 'Distance',
                    value: formatDistance(),
                  ),

                  InfoRow(
                    icon: Icons.trending_up,
                    title: 'Difficulty',
                    value: plan.difficulty.name,
                  ),

                  InfoRow(
                    icon: Icons.flag,
                    title: 'Status',
                    value: plan.status.name,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Checkpoints
            const Text(
              'Checkpoints',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGreen,
              ),
            ),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (plan.checkpoints.isEmpty)
                    const Text('No checkpoints added yet.')
                  else
                    ...plan.checkpoints.map(
                      (checkpoint) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: AppTheme.iconColor,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                checkpoint.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppTheme.darkGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: viewCheckpoints,
                      child: const Text('View Checkpoint'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Start Hiking Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: plan.status == HikingStatus.upcoming
                    ? startHiking
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.buttonColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(14),
                ),
                child: const Text(
                  'Start Hiking',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
