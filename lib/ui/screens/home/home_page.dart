
import 'package:flutter/material.dart';
import 'package:lms_layered_architecture_example/model/hiking_plane.dart';
import 'package:lms_layered_architecture_example/service/hiking_service.dart';
import 'package:lms_layered_architecture_example/ui/screens/plans/plan_screen.dart';
import 'package:lms_layered_architecture_example/ui/widget/info_row.dart';

import '../plans/plan_details_screen.dart';
import '../theme/them.dart';

class HomePage extends StatefulWidget {
  final HikingService hikingService;

  const HomePage({
    super.key,
    required this.hikingService,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

enum HikingTab {
  homeTab,
  exploreTab,
  myPlanTab,
}

class _HomePageState extends State<HomePage> {
  List<HikingPlane> hikingPlans = [];

  HikingTab _currentTab = HikingTab.homeTab;

  @override
  void initState() {
    super.initState();
    hikingPlans = widget.hikingService.getAllHiking();
  }

  // Refresh hiking plans
  void loadHikingPlans() {
    setState(() {
      hikingPlans = widget.hikingService.getAllHiking();
    });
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
    ).then((value) {
      if (!mounted) return;
      loadHikingPlans();
    });
  }

  // Get overall progress
  double get progress {
    if (hikingPlans.isEmpty) return 0;
    return completedHikes / hikingPlans.length;
  }

  // Get completed hikes
  int get completedHikes {
    return hikingPlans
        .where((plan) => plan.status == HikingStatus.completed)
        .length;
  }

  // Find upcoming hike
  HikingPlane? get upcomingHike {
    final upcoming = hikingPlans
        .where((plan) => plan.status == HikingStatus.upcoming)
        .toList();

    if (upcoming.isEmpty) return null;

    upcoming.sort(
      (a, b) => a.hikingDate.compareTo(b.hikingDate),
    );

    return upcoming.first;
  }

  // Format date
  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentTab == HikingTab.homeTab,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          setState(() {
            _currentTab = HikingTab.homeTab;
            hikingPlans = widget.hikingService.getAllHiking();
          });
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,

        // App Bar
        appBar: AppBar(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: AppTheme.darkGreen,
          elevation: 0,
          title: Row(
            children: [
              Icon(
                _currentTab == HikingTab.homeTab
                    ? Icons.home
                    : _currentTab == HikingTab.exploreTab
                        ? Icons.terrain
                        : Icons.hiking,
                size: 30,
              ),
              const SizedBox(width: 10),
              Text(
                _currentTab == HikingTab.homeTab
                    ? 'Home'
                    : _currentTab == HikingTab.exploreTab
                        ? 'Explore'
                        : 'My Plans',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        // Body
        body: _currentTab == HikingTab.homeTab
            ? _buildHomePage()
            : _currentTab == HikingTab.exploreTab
                ? _buildExplorePage()
                : _buildMyPlansPage(),

        // Bottom Navigation
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentTab.index,
          onTap: (index) {
            setState(() {
              if (index == 0) {
                _currentTab = HikingTab.homeTab;
                hikingPlans = widget.hikingService.getAllHiking();
              } else if (index == 1) {
                _currentTab = HikingTab.exploreTab;
                hikingPlans = widget.hikingService.getAllHiking();
              } else {
                _currentTab = HikingTab.myPlanTab;
                hikingPlans = widget.hikingService.getAllHiking();
              }
            });
          },
          selectedItemColor: AppTheme.buttonColor,
          unselectedItemColor: Colors.grey,
          backgroundColor: AppTheme.cardColor,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.terrain), label: 'Explore'),
            BottomNavigationBarItem(icon: Icon(Icons.hiking),label: 'My Plans'),
          ],
        ),
      ),
    );
  }

  // explore page
  Widget _buildExplorePage() {
    return PlansScreen(
      hikingService: widget.hikingService,
    );
  }

  // home page
  Widget _buildHomePage() {
    return RefreshIndicator(
      color: AppTheme.buttonColor,
      onRefresh: () async {
        loadHikingPlans();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [
                    AppTheme.darkGreen,
                    AppTheme.buttonColor,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explore. Hike. Discover.',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Your next adventure starts here.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
            // Progress Section
            const Text(
              'Your Progress',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGreen,
              ),
            ),

            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppTheme.borderColor,
                ),
              ),
              child: Row(
                children: [
                  // Circular Progress
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 10,
                            backgroundColor:
                                AppTheme.progressBackground,
                            color: AppTheme.buttonColor,
                          ),
                        ),
                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGreen,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 50),
                  // Completed Hikes
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$completedHikes/${hikingPlans.length}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGreen,
                          ),
                        ),
                        const Text(
                          'Hikes Completed',
                          style: TextStyle(
                            fontSize: 15,
                            color: AppTheme.subtitleColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
            // Upcoming Hiking Section
            const Text(
              'Upcoming Hike',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGreen,
              ),
            ),
            const SizedBox(height: 12),
            if (upcomingHike == null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.borderColor,
                  ),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.hiking,
                      size: 50,
                      color: AppTheme.iconColor,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No Upcoming Hikes',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: AppTheme.darkGreen,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Create a hiking plan to get started.',
                      style: TextStyle(
                        color: AppTheme.subtitleColor,
                      ),
                    ),
                  ],
                ),
              )
            else
              _buildUpcomingCard(upcomingHike!),
          ],
        ),
      ),
    );
  }

  // my plan page
  Widget _buildMyPlansPage() {
    return hikingPlans.isEmpty
        ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.hiking,
                  size: 60,
                  color: AppTheme.iconColor,
                ),
                SizedBox(height: 12),
                Text(
                  'No Hiking Plans Yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGreen,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Explore trails to create your first plan.',
                  style: TextStyle(
                    color: AppTheme.subtitleColor,
                  ),
                ),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: hikingPlans.length,
            itemBuilder: (context, index) {
              final plan = hikingPlans[index];

              return Card(
                color: AppTheme.cardColor,
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  onTap: () {
                    openPlanDetails(plan);
                  },
                  leading: const Icon(
                    Icons.terrain,
                    color: AppTheme.buttonColor,
                    size: 35,
                  ),
                  title: Text(
                    plan.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGreen,
                    ),
                  ),
                  subtitle: Text(
                    '${plan.destination.name}\n'
                    '${formatDate(plan.hikingDate)}',
                  ),
                  trailing: Text(
                    plan.status.name,
                    style: const TextStyle(
                      color: AppTheme.buttonColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
  }

  // UPCOMING HIKE CARD
  Widget _buildUpcomingCard(HikingPlane plan) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plan.name,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGreen,
            ),
          ),

          const SizedBox(height: 12),

          InfoRow(
            icon: Icons.place_outlined,
            title: 'Destination',
            value: plan.destination.name,
          ),

          InfoRow(
            icon: Icons.calendar_today_outlined,
            title: 'Date',
            value: formatDate(plan.hikingDate),
          ),

          InfoRow(
            icon: Icons.trending_up,
            title: 'Difficulty',
            value: plan.difficulty.name,
          ),

          const Divider(
            color: AppTheme.borderColor,
            height: 25,
          ),

          Row(
            children: [
              const Icon(
                Icons.flag,
                color: AppTheme.iconColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${plan.checkpoints.length} Checkpoints',
                  style: const TextStyle(
                    color: AppTheme.darkGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // View Details
              TextButton(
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
            ],
          ),
        ],
      ),
    );
  }
}
