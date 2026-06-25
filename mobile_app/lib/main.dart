import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'unity_stage_screen.dart';

void main() {
  // Let the Unity surface draw edge-to-edge behind the system bars; the
  // control panel itself stays clear of them via SafeArea in
  // UnityStageScreen.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const UnityMobileApp());
}

class UnityMobileApp extends StatelessWidget {
  const UnityMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unity Mobile',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: const UnityStageScreen(),
    );
  }
}
