import 'package:flutter/material.dart';
import '../../../services/health_storage_service.dart';

class HealthAnalyticsCard extends StatefulWidget {
  const HealthAnalyticsCard({super.key});

  @override
  State<HealthAnalyticsCard> createState() => _HealthAnalyticsCardState();
}

class _HealthAnalyticsCardState extends State<HealthAnalyticsCard> {
  double averageScore = 0;
  int highestScore = 0;
  int lowestScore = 0;
  int totalReports = 0;
  String trend = "Not enough data";

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    averageScore = await HealthStorageService.getAverageScore();

    highestScore = await HealthStorageService.getHighestScore();

    lowestScore = await HealthStorageService.getLowestScore();

    totalReports = await HealthStorageService.getTotalReports();

    trend = await HealthStorageService.getHealthTrend();

    if (mounted) {
      setState(() {});
    }
  }

  Widget metricCard(
    String title,
    String value,
    String unit,
    IconData icon,
    Color color,
  ) {
    if (totalReports == 0) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: const LinearGradient(
            colors: [Color(0xff111827), Color(0xff1E293B)],
          ),
        ),
        child: const Column(
          children: [
            Icon(Icons.analytics_outlined, color: Colors.white54, size: 70),

            SizedBox(height: 20),

            Text(
              "No Health Reports Yet",
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 10),

            Text(
              "Scan your first medical report to unlock AI Health Analytics.",
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                height: 1.3,
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: .08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color.withValues(alpha: .18),
            child: Icon(icon, color: color),
          ),

          const Spacer(),

          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            unit,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),

          const SizedBox(height: 10),

          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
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
          colors: [Color(0xff111827), Color(0xff1E293B)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .30),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.analytics_rounded, color: Colors.cyanAccent, size: 30),

              SizedBox(width: 12),

              Text(
                "Health Analytics",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            "Today's health overview",
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 360,
            child: GridView.count(
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: .95,
              children: [
                metricCard(
                  "Average Score",
                  averageScore.toStringAsFixed(1),
                  "/100",
                  Icons.analytics_rounded,
                  Colors.cyanAccent,
                ),

                metricCard(
                  "Highest Score",
                  highestScore.toString(),
                  "/100",
                  Icons.emoji_events_rounded,
                  Colors.amber,
                ),

                metricCard(
                  "Lowest Score",
                  lowestScore.toString(),
                  "/100",
                  Icons.trending_down_rounded,
                  Colors.redAccent,
                ),

                metricCard(
                  "Reports",
                  totalReports.toString(),
                  "Saved",
                  Icons.description_rounded,
                  Colors.green,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.green.withValues(alpha: .25)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xff10B981),
                  child: Icon(Icons.auto_awesome, color: Colors.white),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Text(
                    "AI Insight:\n"
                    "Health Trend: $trend\n\n"
                    "Average Health Score: ${averageScore.toStringAsFixed(1)}/100\n\n"
                    "Continue taking medicines on time and upload reports regularly for better AI analysis.",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
