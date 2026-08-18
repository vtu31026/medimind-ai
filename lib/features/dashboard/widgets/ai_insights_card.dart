import 'package:flutter/material.dart';
import '../../../services/health_storage_service.dart';
import '../../../services/medicine_service.dart';
import '../../../models/medicine.dart';

class AIInsightsCard extends StatefulWidget {
  const AIInsightsCard({super.key});

  @override
  State<AIInsightsCard> createState() => _AIInsightsCardState();
}

class _AIInsightsCardState extends State<AIInsightsCard> {
  List<Map<String, dynamic>> reports = [];
  List<Medicine> medicines = [];
  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    reports = await HealthStorageService.getRecords();
    medicines = await MedicineService.getMedicines();
    if (mounted) {
      setState(() {});
    }
  }

  String getTrendMessage() {
    if (reports.length < 2) {
      return "Upload another report to detect your health trend.";
    }

    final latest = reports.last["score"] ?? 0;
    final previous = reports[reports.length - 2]["score"] ?? 0;

    if (latest > previous) {
      return "Your health score has improved since the previous report.";
    }

    if (latest < previous) {
      return "Your health score has decreased. Review your health habits.";
    }

    return "Your health score is stable.";
  }

  String getRiskMessage() {
    if (reports.isEmpty) {
      return "No reports available yet.";
    }

    return "Current Risk: ${reports.last["risk"]}";
  }

  String getMedicineMessage() {
    if (medicines.isEmpty) {
      return "No medicines scheduled.";
    }

    final medicine = medicines.first;

    return "${medicine.name} at ${medicine.time}";
  }

  String getHeartMessage() {
    if (reports.isEmpty) {
      return "Scan a report to view heart health insights.";
    }

    final risk = reports.last["risk"].toString().toLowerCase();

    if (risk == "low") {
      return "Heart health appears stable based on your latest report.";
    }

    if (risk == "medium") {
      return "Monitor your heart health and follow your doctor's advice.";
    }

    return "Please consult your doctor for a detailed heart evaluation.";
  }

  Widget insightTile(
    IconData icon,
    Color color,
    String title,
    String subtitle,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: .08)),
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color, size: 30),
          ),

          const SizedBox(width: 18),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff312E81), Color(0xff4338CA), Color(0xff2563EB)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withValues(alpha: .35),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 65,
                height: 65,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.amber,
                  size: 34,
                ),
              ),

              const SizedBox(width: 18),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "AI Health Insights",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 6),

                    Text(
                      "Personalized recommendations",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Text(
                  "AI ACTIVE",
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          insightTile(
            Icons.trending_up_rounded,
            Colors.greenAccent,
            "Health Trend",
            getTrendMessage(),
          ),

          insightTile(
            Icons.health_and_safety_rounded,
            Colors.cyanAccent,
            "Current Risk",
            getRiskMessage(),
          ),

          insightTile(
            Icons.medication,
            Colors.orangeAccent,
            "Next Medicine",
            getMedicineMessage(),
          ),

          insightTile(
            Icons.favorite,
            Colors.redAccent,
            "Heart Status",
            getHeartMessage(),
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xff4338CA),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text("AI Health Summary"),
                      content: SingleChildScrollView(
                        child: Text("""
Health Trend:
${getTrendMessage()}

Current Risk:
${getRiskMessage()}

Next Medicine:
${getMedicineMessage()}

Heart Status:
${getHeartMessage()}

Recommendation:
• Continue taking medicines on time.
• Upload reports regularly.
• Maintain a healthy diet and hydration.
• Consult your doctor if symptoms worsen.
"""),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Close"),
                        ),
                      ],
                    );
                  },
                );
              },
              icon: const Icon(Icons.psychology_alt),
              label: const Text(
                "View Full AI Analysis",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
