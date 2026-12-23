import 'package:flutter/material.dart';
import 'package:lms_layered_architecture_example/service/hiking_service.dart';
import 'package:lms_layered_architecture_example/ui/screens/home/home_page.dart';

import '../theme/them.dart';

class WelcomeScreen extends StatefulWidget {
  final HikingService hikingService;

  const WelcomeScreen({super.key, required this.hikingService});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // App Logo
              Center(
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(25),
                  child: Image.asset('assets/logo.png', fit: BoxFit.contain),
                ),
              ),

              const SizedBox(height: 30),

              // Welcome Title
              const Text(
                'Welcome to Hiking App',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGreen,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Discover beautiful trails, explore nature, '
                'and track your hiking journey offline.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 35),

              // Features
              const Row(
                children: [
                  Expanded(
                    child: _FeatureItem(
                      icon: Icons.route,
                      title: 'Plan',
                      subtitle: 'Your route',
                    ),
                  ),
                  Expanded(
                    child: _FeatureItem(
                      icon: Icons.map_outlined,
                      title: 'Explore',
                      subtitle: 'Offline maps',
                    ),
                  ),
                  Expanded(
                    child: _FeatureItem(
                      icon: Icons.track_changes,
                      title: 'Track',
                      subtitle: 'Your progress',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Start Button
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: ((context) => HomePage(hikingService: widget.hikingService

                      )),
                    ),
                  );
                },
                icon: const Icon(Icons.explore),
                label: const Text('Start Exploring'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF477A45),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFB7D5A8)),
          ),
          child: Icon(icon, size: 28, color: AppTheme.iconColor),
        ),

        const SizedBox(height: 8),

        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF254D32),
            ),
          ),
          subtitle: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ),
      ],
    );
  }
}
