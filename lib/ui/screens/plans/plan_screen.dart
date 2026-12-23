import 'package:flutter/material.dart';
import 'package:lms_layered_architecture_example/model/hiking_plane.dart';
import 'package:lms_layered_architecture_example/service/hiking_service.dart';
import 'package:lms_layered_architecture_example/ui/screens/plans/widget/create_plan_screen.dart';
import 'package:lms_layered_architecture_example/ui/widget/info_row.dart';

import 'plan_details_screen.dart';

import '../theme/them.dart';
import 'widget/confirm_delete_screen.dart';

class PlansScreen extends StatefulWidget {
  final HikingService hikingService;

  const PlansScreen({super.key, required this.hikingService});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  // Get all hiking plans
  List<HikingPlane> get hikingPlans {
    return widget.hikingService.getAllHiking();
  }

  // Format date
  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Calculate distance
  String formatDistance(String hikingId) {
    final distance = widget.hikingService.computedTotalTraikDistance(hikingId);

    return '${(distance / 1000).toStringAsFixed(2)} km';
  }

  // Delete hiking plan
  void deletePlan(String hikingId) {
    widget.hikingService.deleteHiking(hikingId);

    setState(() {});
  }

  // Confirm delete
  void confirmDelete(HikingPlane plan) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return ConfirmDeleteScreen(plan: plan);
        },
      ),
    );

    if (result == true) {
      deletePlan(plan.id);
    }
  }

  // Create hiking plan
  void addHikingPlan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return CreatePlanScreen(hikingService: widget.hikingService);
        },
      ),
    );

    setState(() {});
  }

  // Open plan details
  void openPlanDetails(HikingPlane plan) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlanDetailsScreen(
          plan: plan,
          hikingService: widget.hikingService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Hiking plans list
            Expanded(
              child: hikingPlans.isEmpty
                  ? const Center(
                      child: Text(
                        'No Hiking Plans Yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: AppTheme.darkGreen,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: hikingPlans.length,
                      itemBuilder: (context, index) {
                        final plan = hikingPlans[index];
                        // Get progress
                        final progress = widget.hikingService
                            .computeProgressPercentage(plan.id);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: AppTheme.cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.borderColor,
                              width: 1.5,
                            ),
                          ),

                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Hiking name and delete button
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        plan.name,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.darkGreen,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        confirmDelete(plan);
                                      },
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // Hiking date
                                InfoRow(
                                  icon: Icons.calendar_today_outlined,
                                  title: 'Date',
                                  value: formatDate(plan.hikingDate),
                                ),
                                // Calculated distance
                                InfoRow(
                                  icon: Icons.route,
                                  title: 'Distance',
                                  value: formatDistance(plan.id),
                                ),
                                // Checkpoints
                                InfoRow(
                                  icon: Icons.flag,
                                  title: 'Checkpoints',
                                  value: plan.checkpoints.length.toString(),
                                ),

                                const SizedBox(height: 12),
                                // Progress
                                LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: AppTheme.progressBackground,
                                  color: AppTheme.buttonColor,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Progress: ${(progress * 100).round()}%',
                                  style: const TextStyle(
                                    color: AppTheme.darkGreen,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // View Details
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () {
                                      openPlanDetails(plan);
                                    },
                                    child: const Text(
                                      'View Details →',
                                      style: TextStyle(
                                        color: AppTheme.buttonColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // Add New Plan
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: addHikingPlan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.iconColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(14),
                ),
                child: const Text(
                  '+ Add New Plan',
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
