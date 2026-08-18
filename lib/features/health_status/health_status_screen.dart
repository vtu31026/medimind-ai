import 'package:flutter/material.dart';

class HealthStatusScreen extends StatelessWidget {
  const HealthStatusScreen({super.key});

  Widget buildCard(String title, String value, IconData icon, Color color) {
    return Card(
      color: const Color(0xff1E293B),
      margin: const EdgeInsets.only(bottom: 18),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(value, style: const TextStyle(color: Colors.white70)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0B1120),
      appBar: AppBar(
        title: const Text("Health Status"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: ListView(
          children: [
            buildCard("Overall Health", "Good", Icons.favorite, Colors.green),

            buildCard("Risk Level", "Medium", Icons.warning, Colors.orange),

            buildCard(
              "Blood Pressure",
              "Normal",
              Icons.monitor_heart,
              Colors.red,
            ),

            buildCard(
              "Heart Rate",
              "72 bpm",
              Icons.favorite_border,
              Colors.pink,
            ),

            buildCard(
              "Latest Scan",
              "2 Abnormal Tests",
              Icons.science,
              Colors.blue,
            ),

            const SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text("Back"),
            ),
          ],
        ),
      ),
    );
  }
}
