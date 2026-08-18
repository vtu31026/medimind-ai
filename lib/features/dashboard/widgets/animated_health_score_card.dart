import 'package:flutter/material.dart';

class AnimatedHealthScoreCard extends StatelessWidget {
  final int score;

  const AnimatedHealthScoreCard({super.key, required this.score});

  // Keep score safely between 0 and 100.
  int get safeScore {
    return score.clamp(0, 100);
  }

  Color getScoreColor() {
    if (safeScore >= 80) {
      return const Color(0xff22C55E);
    }

    if (safeScore >= 60) {
      return const Color(0xffF59E0B);
    }

    return const Color(0xffEF4444);
  }

  String getStatus() {
    if (safeScore >= 80) {
      return "Excellent";
    }

    if (safeScore >= 60) {
      return "Good";
    }

    return "Needs Attention";
  }

  @override
  Widget build(BuildContext context) {
    final scoreColor = getScoreColor();
    final status = getStatus();

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),

        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff1E293B), Color(0xff111827), Color(0xff0F172A)],
        ),

        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),

        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.18),
            blurRadius: 35,
            spreadRadius: 2,
            offset: const Offset(0, 15),
          ),
        ],
      ),

      child: Column(
        children: [
          // =====================================================
          // HEADER
          // =====================================================
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.favorite, color: Colors.redAccent),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "AI Health Score",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      "Updated just now",
                      style: TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scoreColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: scoreColor.withValues(alpha: 0.25)),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: scoreColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // =====================================================
          // HEALTH SCORE CIRCLE
          // =====================================================
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: safeScore.toDouble()),
            duration: const Duration(seconds: 2),
            curve: Curves.easeOutCubic,

            builder: (BuildContext context, double value, Widget? child) {
              final safeValue = value.clamp(0.0, 100.0);

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Outer glow
                  Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: scoreColor.withValues(alpha: 0.12),
                          blurRadius: 35,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  ),

                  // Progress circle
                  SizedBox(
                    width: 170,
                    height: 170,
                    child: CircularProgressIndicator(
                      value: safeValue / 100.0,
                      strokeWidth: 14,
                      backgroundColor: Colors.white10,
                      color: scoreColor,
                    ),
                  ),

                  // Center score
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        safeValue.toInt().toString(),
                        style: TextStyle(
                          fontSize: 48,
                          color: scoreColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Text(
                        "/100",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 28),

          // =====================================================
          // HEALTH INFORMATION
          // =====================================================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.035),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _info(
                  Icons.trending_up_rounded,
                  "Trend",
                  "+4%",
                  const Color(0xff22C55E),
                ),

                _divider(),

                _info(
                  Icons.monitor_heart_rounded,
                  "Heart",
                  "72 BPM",
                  const Color(0xff22D3EE),
                ),

                _divider(),

                _info(
                  Icons.local_fire_department_rounded,
                  "Risk",
                  "Low",
                  const Color(0xff3B82F6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================
  // INFORMATION ITEM
  // ===========================================================

  Widget _info(IconData icon, String title, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),

          const SizedBox(height: 6),

          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            title,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 38,
      color: Colors.white.withValues(alpha: 0.08),
    );
  }
}
