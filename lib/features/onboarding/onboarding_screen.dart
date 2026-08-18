import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController controller = PageController();

  int currentPage = 0;

  late AnimationController _animationController;
  late AnimationController _orbController;

  late Animation<double> _pageFadeAnimation;
  late Animation<Offset> _pageSlideAnimation;

  final List<_OnboardingData> pages = const [
    _OnboardingData(
      title: "AI Health Assistant",
      subtitle:
          "Understand your health with intelligent AI insights, personalized guidance and smart health analysis.",
      icon: Icons.psychology_rounded,
      type: _VisualType.ai,
    ),
    _OnboardingData(
      title: "Smart Medicine",
      subtitle:
          "Keep your medicines organized and receive smart reminders when it is time to take them.",
      icon: Icons.medication_rounded,
      type: _VisualType.medicine,
    ),
    _OnboardingData(
      title: "Health Reports",
      subtitle:
          "Scan, understand and securely track your medical reports with intelligent analysis.",
      icon: Icons.description_rounded,
      type: _VisualType.report,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _pageFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _pageSlideAnimation =
        Tween<Offset>(begin: const Offset(0.08, 0.0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _animationController.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    _animationController.dispose();
    _orbController.dispose();
    super.dispose();
  }

  void nextPage() {
    if (currentPage < pages.length - 1) {
      controller.nextPage(
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 800),
        pageBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
            ) {
              return const LoginScreen();
            },
        transitionsBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
              Widget child,
            ) {
              final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              );

              final scaleAnimation = Tween<double>(begin: 0.94, end: 1.0)
                  .animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  );

              return FadeTransition(
                opacity: fadeAnimation,
                child: ScaleTransition(scale: scaleAnimation, child: child),
              );
            },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff020617),
      body: Stack(
        children: [
          // ==========================================================
          // BACKGROUND
          // ==========================================================
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              decoration: BoxDecoration(
                gradient: _backgroundGradient(currentPage),
              ),
            ),
          ),

          // ==========================================================
          // STARS
          // ==========================================================
          Positioned.fill(child: CustomPaint(painter: _StarsPainter())),

          // ==========================================================
          // PAGE CONTENT
          // ==========================================================
          SafeArea(
            child: Column(
              children: [
                // ======================================================
                // TOP BRANDING
                // ======================================================
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.10),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: const Icon(
                          Icons.health_and_safety_rounded,
                          color: Colors.cyanAccent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "MediMind AI",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),

                // ======================================================
                // PAGE VIEW
                // ======================================================
                Expanded(
                  child: PageView.builder(
                    controller: controller,
                    itemCount: pages.length,
                    onPageChanged: (index) {
                      setState(() {
                        currentPage = index;
                      });

                      _animationController.reset();
                      _animationController.forward();
                    },
                    itemBuilder: (BuildContext context, int index) {
                      return AnimatedBuilder(
                        animation: _animationController,
                        builder: (BuildContext context, Widget? child) {
                          return FadeTransition(
                            opacity: _pageFadeAnimation,
                            child: SlideTransition(
                              position: _pageSlideAnimation,
                              child: child,
                            ),
                          );
                        },
                        child: _buildPage(pages[index]),
                      );
                    },
                  ),
                ),

                // ======================================================
                // BOTTOM CONTROLS
                // ======================================================
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                  child: Column(
                    children: [
                      // PAGE INDICATORS
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(pages.length, (index) {
                          final selected = currentPage == index;

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: selected ? 28 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.cyanAccent
                                  : Colors.white24,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 22),

                      // CONTINUE BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff1565C0),
                            foregroundColor: Colors.white,
                            elevation: 12,
                            shadowColor: Colors.cyanAccent.withValues(
                              alpha: 0.25,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                currentPage == pages.length - 1
                                    ? "GET STARTED"
                                    : "CONTINUE",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Icon(Icons.arrow_forward_rounded),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(_OnboardingData data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ==========================================================
          // RESPONSIVE VISUAL
          // ==========================================================
          Expanded(flex: 6, child: Center(child: _buildVisual(data.type))),

          const SizedBox(height: 8),

          // ==========================================================
          // TITLE
          // ==========================================================
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),

          const SizedBox(height: 12),

          // ==========================================================
          // DESCRIPTION
          // ==========================================================
          Flexible(
            child: Text(
              data.subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.62),
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildVisual(_VisualType type) {
    switch (type) {
      case _VisualType.ai:
        return _AIVisual(controller: _orbController);

      case _VisualType.medicine:
        return _MedicineVisual(controller: _orbController);

      case _VisualType.report:
        return _ReportVisual(controller: _orbController);
    }
  }

  RadialGradient _backgroundGradient(int page) {
    switch (page) {
      case 0:
        return const RadialGradient(
          center: Alignment(0, -0.25),
          radius: 1.1,
          colors: [Color(0xff123B68), Color(0xff071426), Color(0xff020617)],
        );

      case 1:
        return const RadialGradient(
          center: Alignment(0.5, -0.2),
          radius: 1.1,
          colors: [Color(0xff123F45), Color(0xff071B26), Color(0xff020617)],
        );

      case 2:
        return const RadialGradient(
          center: Alignment(-0.4, -0.2),
          radius: 1.1,
          colors: [Color(0xff292052), Color(0xff10132C), Color(0xff020617)],
        );

      default:
        return const RadialGradient(
          colors: [Color(0xff123B68), Color(0xff020617)],
        );
    }
  }
}

// ====================================================================
// DATA
// ====================================================================

enum _VisualType { ai, medicine, report }

class _OnboardingData {
  final String title;
  final String subtitle;
  final IconData icon;
  final _VisualType type;

  const _OnboardingData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.type,
  });
}

// ====================================================================
// PAGE 1 — AI VISUAL
// ====================================================================

class _AIVisual extends StatelessWidget {
  final AnimationController controller;

  const _AIVisual({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? child) {
        final angle = controller.value * math.pi * 2;

        return FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 300,
            height: 300,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // OUTER ORBIT
                Transform.rotate(
                  angle: angle,
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.cyanAccent.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                ),

                // SECOND ORBIT
                Transform.rotate(
                  angle: -angle * 0.7,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.blueAccent.withValues(alpha: 0.22),
                      ),
                    ),
                  ),
                ),

                // AI CORE
                Container(
                  width: 145,
                  height: 145,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [
                        Color(0xff67E8F9),
                        Color(0xff2563EB),
                        Color(0xff172554),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyanAccent.withValues(alpha: 0.35),
                        blurRadius: 45,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.psychology_rounded,
                    color: Colors.white,
                    size: 75,
                  ),
                ),

                // FLOATING HEALTH ICON
                Positioned(
                  top: 38,
                  right: 45,
                  child: _floatingIcon(
                    Icons.favorite_rounded,
                    Colors.redAccent,
                  ),
                ),

                Positioned(
                  bottom: 50,
                  left: 38,
                  child: _floatingIcon(
                    Icons.monitor_heart_rounded,
                    Colors.cyanAccent,
                  ),
                ),

                Positioned(
                  bottom: 35,
                  right: 45,
                  child: _floatingIcon(
                    Icons.insights_rounded,
                    Colors.purpleAccent,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _floatingIcon(IconData icon, Color color) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.08),
        border: Border.all(color: color.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.18), blurRadius: 20),
        ],
      ),
      child: Icon(icon, color: color, size: 26),
    );
  }
}

// ====================================================================
// PAGE 2 — MEDICINE VISUAL
// ====================================================================

class _MedicineVisual extends StatelessWidget {
  final AnimationController controller;

  const _MedicineVisual({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? child) {
        final float = math.sin(controller.value * math.pi * 2) * 8;

        return FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 300,
            height: 300,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // GLOW CIRCLE
                Container(
                  width: 270,
                  height: 270,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.tealAccent.withValues(alpha: 0.14),
                    ),
                  ),
                ),

                // MEDICINE BOTTLE
                Transform.translate(
                  offset: Offset(0, float),
                  child: Container(
                    width: 125,
                    height: 155,
                    decoration: BoxDecoration(
                      color: const Color(0xffF8FAFC),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.tealAccent.withValues(alpha: 0.25),
                          blurRadius: 35,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 70,
                          height: 22,
                          decoration: BoxDecoration(
                            color: const Color(0xffCBD5E1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Icon(
                          Icons.medication_rounded,
                          color: Color(0xff0EA5E9),
                          size: 55,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "MEDICINE",
                          style: TextStyle(
                            color: Color(0xff0F172A),
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // CLOCK
                Positioned(
                  top: 28,
                  right: 32,
                  child: Transform.translate(
                    offset: Offset(0, -float),
                    child: Container(
                      width: 75,
                      height: 75,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xff0F172A),
                        border: Border.all(
                          color: Colors.tealAccent.withValues(alpha: 0.6),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.tealAccent.withValues(alpha: 0.2),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.access_time_rounded,
                        color: Colors.tealAccent,
                        size: 38,
                      ),
                    ),
                  ),
                ),

                // REMINDER
                Positioned(
                  left: 32,
                  bottom: 45,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.notifications_active_rounded,
                          color: Colors.orangeAccent,
                          size: 20,
                        ),
                        SizedBox(width: 7),
                        Text(
                          "08:00 AM",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ====================================================================
// PAGE 3 — REPORT VISUAL
// ====================================================================

class _ReportVisual extends StatelessWidget {
  final AnimationController controller;

  const _ReportVisual({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? child) {
        final scanPosition = -82 + controller.value * 164;

        return FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 300,
            height: 300,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // ====================================================
                // HOLOGRAPHIC RINGS
                // ====================================================
                Container(
                  width: 285,
                  height: 285,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.purpleAccent.withValues(alpha: 0.12),
                    ),
                  ),
                ),

                Container(
                  width: 235,
                  height: 235,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.cyanAccent.withValues(alpha: 0.12),
                    ),
                  ),
                ),

                // ====================================================
                // REPORT CARD
                // ====================================================
                Transform.rotate(
                  angle: -0.05,
                  child: Container(
                    width: 190,
                    height: 250,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xffF8FAFC),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.purpleAccent.withValues(alpha: 0.25),
                          blurRadius: 35,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // REPORT HEADER
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xff1565C0),
                              ),
                              child: const Icon(
                                Icons.health_and_safety_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              "REPORT",
                              style: TextStyle(
                                color: Color(0xff0F172A),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        _reportLine(0.85),
                        _reportLine(0.65),
                        _reportLine(0.78),

                        const SizedBox(height: 12),

                        // ANALYSIS BOX
                        Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xffE0F2FE),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.analytics_rounded,
                              color: Color(0xff0284C7),
                              size: 27,
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        _reportLine(0.55),
                        _reportLine(0.72),
                      ],
                    ),
                  ),
                ),

                // ====================================================
                // SCANNING BEAM
                // ====================================================
                Transform.translate(
                  offset: Offset(0, scanPosition),
                  child: Container(
                    width: 200,
                    height: 3,
                    decoration: BoxDecoration(
                      color: Colors.cyanAccent,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyanAccent.withValues(alpha: 0.8),
                          blurRadius: 15,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                  ),
                ),

                // ====================================================
                // AI ANALYSIS LABEL
                // ====================================================
                Positioned(
                  right: 15,
                  bottom: 25,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xff0F172A).withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.cyanAccent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: Colors.cyanAccent,
                          size: 16,
                        ),
                        SizedBox(width: 5),
                        Text(
                          "AI ANALYSIS",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _reportLine(double width) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: FractionallySizedBox(
        widthFactor: width,
        child: Container(
          height: 7,
          decoration: BoxDecoration(
            color: const Color(0xffCBD5E1),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

// ====================================================================
// STARS
// ====================================================================

class _StarsPainter extends CustomPainter {
  final List<Offset> stars = List.generate(80, (index) {
    final random = math.Random(index * 31);

    return Offset(random.nextDouble(), random.nextDouble());
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.18);

    for (final star in stars) {
      final dx = star.dx * size.width;
      final dy = star.dy * size.height;

      canvas.drawCircle(Offset(dx, dy), 1.0, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
