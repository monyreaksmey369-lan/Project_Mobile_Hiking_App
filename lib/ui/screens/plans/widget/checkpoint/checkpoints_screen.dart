
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:lms_layered_architecture_example/model/hiking_plane.dart';
import 'package:lms_layered_architecture_example/service/hiking_service.dart';

import '../../../theme/them.dart';
import 'add_checkpoint_screen.dart';

class CheckpointsScreen extends StatefulWidget {
  final HikingPlane plan;
  final HikingService hikingService;

  const CheckpointsScreen({
    super.key,
    required this.plan,
    required this.hikingService,
  });

  @override
  State<CheckpointsScreen> createState() => _CheckpointsScreenState();
}

class _CheckpointsScreenState extends State<CheckpointsScreen> {

  int get completedCount {
    return widget.plan.checkpoints
        .where((checkpoint) => checkpoint.isCompleted)
        .length;
  }

  double get progress {
    return widget.hikingService.computeProgressPercentage(
      widget.plan.id,
    );
  }

  void openAddCheckpointScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddCheckpointScreen(
          plan: widget.plan,
          hikingService: widget.hikingService,
        ),
      ),
    );

    if (result == true && mounted) {
      setState(() {});
    }
  }

  void markAsCompleted() {
    if (widget.plan.status != HikingStatus.inProgress) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please start hiking first.'),
        ),
      );
      return;
    }

    final checkpoint =
        widget.hikingService.getNextCheckpoint(widget.plan.id);

    if (checkpoint == null) return;

    try {
      widget.hikingService.completeCheckPoint(
        widget.plan.id,
        checkpoint.id,
      );

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Checkpoint completed successfully!'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final checkpoints =
        widget.hikingService.getOrderedCheckpoints(widget.plan.id);

    final nextCheckpoint =
        widget.hikingService.getNextCheckpoint(widget.plan.id);

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,

      appBar: AppBar(
        title: const Text('Checkpoints'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: AppTheme.darkGreen,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          Text(
            widget.plan.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGreen,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Progress: $completedCount / ${checkpoints.length} completed',
            style: const TextStyle(
              color: AppTheme.darkGreen,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 10),

          LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            backgroundColor: AppTheme.progressBackground,
            color: AppTheme.buttonColor,
          ),

          const SizedBox(height: 25),

          if (checkpoints.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No checkpoints yet.'),
              ),
            ),

          ...checkpoints.map((checkpoint) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.borderColor,
                ),
              ),

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Icon(
                    checkpoint.isCompleted
                        ? Icons.check_circle_outline
                        : Icons.circle_outlined,
                    color: checkpoint.isCompleted
                        ? AppTheme.buttonColor
                        : AppTheme.subtitleColor,
                    size: 25,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text(
                          checkpoint.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGreen,
                          ),
                        ),

                        if (checkpoint.description != null &&
                            checkpoint.description!.isNotEmpty)
                          Text(checkpoint.description!),

                        const SizedBox(height: 5),

                        Text(
                          'Checkpoint ${checkpoint.order}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.subtitleColor,
                          ),
                        ),

                        Text(
                          'Latitude: ${checkpoint.latitude}\n'
                          'Longitude: ${checkpoint.longitude}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.subtitleColor,
                          ),
                        ),

                        if (checkpoint.notes != null &&
                            checkpoint.notes!.isNotEmpty)
                          Text(
                            'Notes: ${checkpoint.notes}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.subtitleColor,
                            ),
                          ),

                        const SizedBox(height: 5),

                        Text(
                          checkpoint.isCompleted
                              ? 'Completed'
                              : 'Not Completed',
                          style: TextStyle(
                            color: checkpoint.isCompleted
                                ? AppTheme.buttonColor
                                : AppTheme.subtitleColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        if (checkpoint.completedAt != null)
                          Text(
                            'Completed on: '
                            '${formatDate(checkpoint.completedAt!)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.subtitleColor,
                            ),
                          ),

                        if (checkpoint.photoPath != null &&
                            checkpoint.photoPath!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(
                                File(checkpoint.photoPath!),
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const SizedBox(
                                    height: 80,
                                    child: Center(
                                      child: Text('Image not available'),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.plan.status == HikingStatus.inProgress &&
                      nextCheckpoint != null
                  ? markAsCompleted
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.buttonColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),
              child: const Text(
                'Mark Next Checkpoint as Completed',
              ),
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: openAddCheckpointScreen,
              icon: const Icon(Icons.add_location_alt),
              label: const Text('Add Checkpoint'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.darkGreen,
                padding: const EdgeInsets.all(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
