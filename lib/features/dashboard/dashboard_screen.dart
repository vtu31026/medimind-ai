import 'package:flutter/material.dart';

import '../../services/health_storage_service.dart';
import '../reports/report_analyzer_screen.dart';
import '../analytics/analytics_screen.dart';
import '../ai_chat/ai_chat_screen.dart';
import '../ai_insights/ai_insights_screen.dart';
import '../history/history_screen.dart';
import '../medicine/medicine_screen.dart';

import '../health_status/health_status_screen.dart';
import 'widgets/medicine_reminder_card.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/animated_health_score_card.dart';
import 'widgets/ai_assistant_card.dart';

import 'widgets/health_analytics_card.dart';
import 'widgets/health_status_card.dart';
import 'widgets/ai_insights_card.dart';
import 'widgets/quick_action_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int healthScore = 80;

  late AnimationController _animationController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // =========================================================
    // MAIN DASHBOARD ANIMATION
    // =========================================================

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // IMPORTANT:
    // Opacity must always remain between 0.0 and 1.0.
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    // Scale is separate from opacity.
    // easeOutBack is safe here because this is ScaleTransition.
    _scaleAnimation = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _animationController.forward();

    Future.microtask(loadHealthScore);
  }

  // ===========================================================
  // LOAD HEALTH SCORE
  // ===========================================================

  Future<void> loadHealthScore() async {
    try {
      final latest = await HealthStorageService.getLatestRecord();

      if (!mounted) return;

      if (latest == null) return;

      final score = latest["score"];

      int finalScore = 80;

      if (score is int) {
        finalScore = score;
      } else if (score is double) {
        finalScore = score.round();
      } else if (score is String) {
        finalScore = int.tryParse(score) ?? 80;
      }

      // Keep score between 0 and 100.
      finalScore = finalScore.clamp(0, 100);

      setState(() {
        healthScore = finalScore;
      });
    } catch (e) {
      // Dashboard should continue working even if health history
      // is unavailable.
      if (!mounted) return;

      setState(() {
        healthScore = 80;
      });
    }
  }

  // ===========================================================
  // PAGE NAVIGATION
  // ===========================================================

  void openPage(Widget page) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 650),
        reverseTransitionDuration: const Duration(milliseconds: 450),

        pageBuilder: (_, animation, secondaryAnimation) {
          return page;
        },

        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );

          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // ===========================================================
  // BUILD
  // ===========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff020617),

      body: Stack(
        children: [
          // =====================================================
          // FUTURISTIC BACKGROUND
          // =====================================================
          const Positioned.fill(child: _DashboardBackground()),

          // =====================================================
          // MAIN CONTENT
          // =====================================================
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,

              child: ScaleTransition(
                scale: _scaleAnimation,

                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),

                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 40),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      // =================================================
                      // DASHBOARD HEADER
                      // =================================================
                      const DashboardHeader(),

                      const SizedBox(height: 28),

                      // =================================================
                      // AI HEALTH SCORE
                      // =================================================
                      _DepthCard(
                        glowColor: const Color(0xff2196F3),

                        child: AnimatedHealthScoreCard(score: healthScore),
                      ),

                      const SizedBox(height: 22),

                      // =================================================
                      // AI ASSISTANT
                      // =================================================
                      _DepthCard(
                        glowColor: const Color(0xff00BCD4),

                        child: const AIAssistantCard(),
                      ),

                      const SizedBox(height: 22),

                      // =================================================
                      // MEDICINE REMINDER
                      // =================================================
                      _DepthCard(
                        glowColor: const Color(0xff7C4DFF),

                        child: _TapWrapper(
                          onTap: () {
                            openPage(const MedicineScreen());
                          },

                          child: const MedicineReminderCard(),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // =================================================
                      // HEALTH ANALYTICS
                      // =================================================
                      _DepthCard(
                        glowColor: const Color(0xff26A69A),

                        child: _TapWrapper(
                          onTap: () {
                            openPage(const AnalyticsScreen());
                          },

                          child: const HealthAnalyticsCard(),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // =================================================
                      // HEALTH STATUS
                      // =================================================
                      _DepthCard(
                        glowColor: const Color(0xff42A5F5),

                        child: _TapWrapper(
                          onTap: () {
                            openPage(const HealthStatusScreen());
                          },

                          child: const HealthStatusCard(),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // =================================================
                      // AI INSIGHTS
                      // =================================================
                      _DepthCard(
                        glowColor: const Color(0xffAB47BC),

                        child: _TapWrapper(
                          onTap: () {
                            openPage(const AIInsightsScreen());
                          },

                          child: const AIInsightsCard(),
                        ),
                      ),

                      const SizedBox(height: 34),

                      // =================================================
                      // QUICK ACTIONS HEADER
                      // =================================================
                      const Text(
                        "Quick Actions",

                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        "Everything you need in one place",

                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // =================================================
                      // QUICK ACTION GRID
                      // =================================================
                      GridView.count(
                        shrinkWrap: true,

                        physics: const NeverScrollableScrollPhysics(),

                        crossAxisCount: 2,

                        crossAxisSpacing: 16,

                        mainAxisSpacing: 16,

                        childAspectRatio: 1.05,

                        children: [
                          // =============================================
                          // SCAN REPORT
                          // =============================================
                          _DepthCard(
                            glowColor: const Color(0xff2196F3),

                            child: QuickActionCard(
                              icon: Icons.document_scanner_outlined,

                              title: "Scan Report",

                              onTap: () {
                                openPage(const ReportAnalyzerScreen());
                              },
                            ),
                          ),

                          // =============================================
                          // AI ASSISTANT
                          // =============================================
                          _DepthCard(
                            glowColor: const Color(0xff00BCD4),

                            child: QuickActionCard(
                              icon: Icons.smart_toy_outlined,

                              title: "AI Assistant",

                              onTap: () {
                                openPage(const AIChatScreen());
                              },
                            ),
                          ),

                          // =============================================
                          // MEDICINE
                          // =============================================
                          _DepthCard(
                            glowColor: const Color(0xff7C4DFF),

                            child: QuickActionCard(
                              icon: Icons.medication_outlined,

                              title: "Medicine",

                              onTap: () {
                                openPage(const MedicineScreen());
                              },
                            ),
                          ),

                          // =============================================
                          // HISTORY
                          // =============================================
                          _DepthCard(
                            glowColor: const Color(0xff26A69A),

                            child: QuickActionCard(
                              icon: Icons.analytics_outlined,

                              title: "History",

                              onTap: () {
                                openPage(const HistoryScreen());
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 36),

                      // =================================================
                      // FOOTER
                      // =================================================
                      Center(
                        child: Column(
                          children: [
                            Container(
                              width: 45,
                              height: 2,

                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    Color(0xff22D3EE),
                                    Colors.transparent,
                                  ],
                                ),

                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),

                            const SizedBox(height: 14),

                            Text(
                              "MediMind AI",

                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.35),

                                fontSize: 13,

                                fontWeight: FontWeight.w600,

                                letterSpacing: 1.2,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              "Your intelligent health companion",

                              textAlign: TextAlign.center,

                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.25),

                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// 3D DEPTH CARD
// =============================================================

class _DepthCard extends StatefulWidget {
  final Widget child;
  final Color glowColor;

  const _DepthCard({required this.child, required this.glowColor});

  @override
  State<_DepthCard> createState() => _DepthCardState();
}

class _DepthCardState extends State<_DepthCard> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          pressed = true;
        });
      },

      onTapUp: (_) {
        setState(() {
          pressed = false;
        });
      },

      onTapCancel: () {
        setState(() {
          pressed = false;
        });
      },

      child: AnimatedScale(
        scale: pressed ? 0.97 : 1.0,

        duration: const Duration(milliseconds: 120),

        curve: Curves.easeOut,

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),

          curve: Curves.easeOut,

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),

            boxShadow: [
              BoxShadow(
                color: widget.glowColor.withValues(
                  alpha: pressed ? 0.08 : 0.16,
                ),

                blurRadius: pressed ? 14 : 28,

                spreadRadius: pressed ? 0 : 2,

                offset: Offset(0, pressed ? 5 : 12),
              ),

              BoxShadow(
                color: Colors.black.withValues(alpha: pressed ? 0.18 : 0.38),

                blurRadius: pressed ? 10 : 25,

                spreadRadius: pressed ? 0 : 2,

                offset: Offset(0, pressed ? 4 : 12),
              ),
            ],
          ),

          child: widget.child,
        ),
      ),
    );
  }
}

// =============================================================
// TAP WRAPPER
// =============================================================

class _TapWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _TapWrapper({required this.child, required this.onTap});

  @override
  State<_TapWrapper> createState() => _TapWrapperState();
}

class _TapWrapperState extends State<_TapWrapper> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,

      onTap: widget.onTap,

      onTapDown: (_) {
        setState(() {
          pressed = true;
        });
      },

      onTapUp: (_) {
        setState(() {
          pressed = false;
        });
      },

      onTapCancel: () {
        setState(() {
          pressed = false;
        });
      },

      child: AnimatedScale(
        scale: pressed ? 0.985 : 1.0,

        duration: const Duration(milliseconds: 120),

        curve: Curves.easeOut,

        child: widget.child,
      ),
    );
  }
}

// =============================================================
// FUTURISTIC DASHBOARD BACKGROUND
// =============================================================

class _DashboardBackground extends StatelessWidget {
  const _DashboardBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // -------------------------------------------------------
        // BASE GRADIENT
        // -------------------------------------------------------
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,

              end: Alignment.bottomCenter,

              colors: [Color(0xff020617), Color(0xff071426), Color(0xff020617)],
            ),
          ),
        ),

        // -------------------------------------------------------
        // BLUE GLOW
        // -------------------------------------------------------
        Positioned(
          top: -160,
          left: -100,

          child: Container(
            width: 360,
            height: 360,

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              gradient: RadialGradient(
                colors: [
                  const Color(0xff2196F3).withValues(alpha: 0.18),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // -------------------------------------------------------
        // PURPLE GLOW
        // -------------------------------------------------------
        Positioned(
          top: 350,
          right: -160,

          child: Container(
            width: 380,
            height: 380,

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              gradient: RadialGradient(
                colors: [
                  const Color(0xff7C3AED).withValues(alpha: 0.12),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // -------------------------------------------------------
        // CYAN GLOW
        // -------------------------------------------------------
        Positioned(
          bottom: -180,
          left: -120,

          child: Container(
            width: 360,
            height: 360,

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              gradient: RadialGradient(
                colors: [
                  const Color(0xff00BCD4).withValues(alpha: 0.10),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // -------------------------------------------------------
        // SUBTLE TOP HIGHLIGHT
        // -------------------------------------------------------
        Positioned(
          top: 0,
          left: 0,
          right: 0,

          child: Container(
            height: 220,

            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,

                end: Alignment.bottomCenter,

                colors: [
                  const Color(0xff1E88E5).withValues(alpha: 0.035),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
