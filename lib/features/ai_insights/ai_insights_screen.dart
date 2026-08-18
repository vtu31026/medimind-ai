import 'package:flutter/material.dart';

class AIInsightsScreen extends StatelessWidget {
  const AIInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0B1120),
      appBar: AppBar(
        title: const Text("AI Insights"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _card(
            icon: Icons.favorite,
            color: Colors.green,
            title: "Overall Health",
            text:
                "Your overall health appears stable based on the latest laboratory report.",
          ),

          _card(
            icon: Icons.warning,
            color: Colors.orange,
            title: "Risk Level",
            text: "Medium Risk",
          ),

          _card(
            icon: Icons.psychology,
            color: Colors.blue,
            title: "AI Findings",
            text:
                "Vitamin D is below normal.\nTSH is slightly elevated.\nRemaining laboratory parameters are within normal limits.",
          ),

          _card(
            icon: Icons.restaurant,
            color: Colors.greenAccent,
            title: "Diet Advice",
            text:
                "Increase leafy vegetables, fruits, milk, eggs, fish and drink sufficient water.",
          ),

          _card(
            icon: Icons.fitness_center,
            color: Colors.purple,
            title: "Lifestyle",
            text:
                "Exercise for at least 30 minutes daily.\nSleep 7–8 hours.\nReduce stress.",
          ),

          _card(
            icon: Icons.local_hospital,
            color: Colors.redAccent,
            title: "Doctor Advice",
            text:
                "Consult your physician if abnormal values continue or symptoms develop.",
          ),

          _card(
            icon: Icons.auto_graph,
            color: Colors.cyan,
            title: "Future Prediction",
            text:
                "Following your diet, exercise and medication plan consistently may improve your health score over the coming weeks.",
          ),

          const SizedBox(height: 30),

          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back),
            label: const Text("Back"),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _card({
    required IconData icon,
    required Color color,
    required String title,
    required String text,
  }) {
    return Card(
      color: const Color(0xff1E293B),
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color,
                  child: Icon(icon, color: Colors.white),
                ),

                const SizedBox(width: 12),

                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Text(
              text,
              style: const TextStyle(
                color: Colors.white70,
                height: 1.6,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
