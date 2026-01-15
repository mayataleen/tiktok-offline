import 'package:flutter/material.dart';
import 'dart:async';
import 'main_navigation_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6A1B9A), // Deep purple background matching logo exactly
      body: Container(
        color: const Color(0xFF6A1B9A), // Ensure seamless color match
        child: Center(
          child: Image.asset(
            'logo.jpg',
            fit: BoxFit.contain,
            width: 200,
            height: 200,
          ),
        ),
      ),
    );
  }
}

