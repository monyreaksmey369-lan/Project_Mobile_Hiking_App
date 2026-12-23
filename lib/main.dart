import 'package:flutter/material.dart';
import 'package:lms_layered_architecture_example/service/hiking_service.dart';
import 'package:lms_layered_architecture_example/ui/screens/welcome/welcome_screen.dart';

import 'data/hiking_data.dart';



void main() {
  final hikingService = HikingService();
  HikingData.seedService(hikingService);
  runApp(MyApp(hikingService: hikingService));
}

class MyApp extends StatelessWidget {
  final HikingService hikingService;
  const MyApp({super.key, required this.hikingService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: WelcomeScreen(hikingService: hikingService),
    );
  }
}
