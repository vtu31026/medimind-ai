import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0B1120),
      appBar: AppBar(
        title: const Text(
          "About MediMind AI",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: const Padding(
        padding: EdgeInsets.all(20),
        child: Text("""
MediMind AI

AI powered healthcare assistant.

Features:
• Medical report analysis
• Medicine reminders
• Health tracking
• AI health insights

Version:
1.0.0
          """, style: TextStyle(color: Colors.white, fontSize: 18)),
      ),
    );
  }
}
