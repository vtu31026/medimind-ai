import 'package:flutter/material.dart';
import '../../models/analysis_result.dart';

class ReportResultScreen extends StatelessWidget {
  final AnalysisResult result;

  const ReportResultScreen({super.key, required this.result});

  Color getScoreColor() {
    if (result.healthScore >= 80) {
      return Colors.green;
    } else if (result.healthScore >= 60) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "normal":
        return Colors.green;
      case "low":
        return Colors.orange;
      case "high":
        return Colors.red;
      case "critical":
        return Colors.deepPurple;
      default:
        return Colors.blueGrey;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case "normal":
        return Icons.check_circle;
      case "low":
        return Icons.arrow_downward;
      case "high":
        return Icons.arrow_upward;
      case "critical":
        return Icons.warning_rounded;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0B1120),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "AI Report Analysis",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //==============================
            // HEALTH SCORE
            //==============================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xff2563EB), Color(0xff7C3AED)],
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    "Overall Health Score",
                    style: TextStyle(color: Colors.white70, fontSize: 18),
                  ),

                  const SizedBox(height: 20),

                  CircleAvatar(
                    radius: 65,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 58,
                      backgroundColor: getScoreColor(),
                      child: Text(
                        "${result.healthScore}",
                        style: const TextStyle(
                          fontSize: 42,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "${result.riskLevel} Risk",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
            //==============================
            // HEALTH SUMMARY
            //==============================
            Card(
              color: const Color(0xff1E293B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.health_and_safety,
                          color: Colors.greenAccent,
                        ),

                        SizedBox(width: 10),

                        Text(
                          "Health Summary",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    Text(
                      "Risk Status: ${result.riskLevel}",
                      style: const TextStyle(
                        color: Colors.orangeAccent,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      "Total Tests Analyzed: ${result.tests.length}",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "AI has reviewed your laboratory values and identified possible health conditions.",
                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.5,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            //==============================
            // SUMMARY
            //==============================
            Card(
              color: const Color(0xff1E293B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.smart_toy, color: Colors.cyan),

                        SizedBox(width: 10),

                        Text(
                          "AI Summary",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    Text(
                      result.summary,
                      style: const TextStyle(
                        color: Colors.white70,
                        height: 1.6,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Detected Laboratory Tests",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            ...result.tests.map((test) {
              return Card(
                color: const Color(0xff1E293B),
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: getStatusColor(test.status),
                            child: Icon(
                              getStatusIcon(test.status),
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(width: 14),

                          Expanded(
                            child: Text(
                              test.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: getStatusColor(test.status),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              test.status,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      Text(
                        "${test.value} ${test.unit}",
                        style: const TextStyle(
                          color: Colors.cyanAccent,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Text(
                        test.explanation,
                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),

                      Text(
                        "Normal Range: ${test.normalRange}",
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "Difference: ${test.difference}",
                        style: const TextStyle(color: Colors.orangeAccent),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "Severity: ${test.severity}",
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        "Possible Causes",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      ...test.possibleCauses.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "• $e",
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        "Possible Effects",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      ...test.possibleEffects.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "• $e",
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        "Recommended Foods",
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      ...test.foods.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "• $e",
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        "Lifestyle",
                        style: TextStyle(
                          color: Colors.cyanAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      ...test.lifestyle.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "• $e",
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        "Doctor Advice",
                        style: const TextStyle(
                          color: Colors.orangeAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        test.doctorAdvice,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),

            const Text(
              "Recommendations",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            ...result.recommendations.map((item) {
              return Card(
                color: const Color(0xff1E293B),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check, color: Colors.white),
                  ),
                  title: Text(
                    item,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              );
            }),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.home),
                label: const Text("Back", style: TextStyle(fontSize: 18)),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
