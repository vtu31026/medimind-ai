import 'package:flutter/material.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0B1120),
      appBar: AppBar(
        title: const Text("Health Analytics"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _card(
            Icons.favorite,
            Colors.green,
            "Current Health Score",
            "82 / 100",
          ),

          _card(
            Icons.show_chart,
            Colors.blue,
            "Health Trend",
            "Your health score has improved over recent report analyses.",
          ),

          _card(
            Icons.analytics,
            Colors.orange,
            "Abnormal Tests",
            "2 laboratory tests are outside the normal range.",
          ),

          _card(Icons.monitor_heart, Colors.red, "Risk Level", "Medium Risk"),

          _card(
            Icons.restaurant,
            Colors.greenAccent,
            "Diet Progress",
            "Maintain a balanced diet rich in protein, vitamins, and fiber.",
          ),

          _card(
            Icons.fitness_center,
            Colors.purple,
            "Exercise Goal",
            "30 minutes of walking or exercise every day.",
          ),

          const SizedBox(height: 30),

          const SizedBox(height: 10),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _card(IconData icon, Color color, String title, String value) {
    return Card(
      color: const Color(0xff1E293B),
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color,
              child: Icon(icon, color: Colors.white),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    value,
                    style: const TextStyle(color: Colors.white70, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
