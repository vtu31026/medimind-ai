import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../onboarding/onboarding_screen.dart';
import '../navigation/main_navigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _earthController;
  late AnimationController _logoController;
  late AnimationController _textController;

  late Animation<double> _earthRotation;
  late Animation<double> _earthScale;
  late Animation<double> _earthOpacity;

  late Animation<double> _logoPosition;
  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _logoOpacity;

  late Animation<double> _textOpacity;
  late Animation<double> _textSlide;

  @override
  void initState() {
    super.initState();

    // ==========================================================
    // EARTH
    // ==========================================================

    _earthController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    _earthRotation = Tween<double>(begin: -0.25, end: math.pi * 2).animate(
      CurvedAnimation(parent: _earthController, curve: Curves.easeInOut),
    );

    _earthScale = Tween<double>(begin: 0.25, end: 1.0).animate(
      CurvedAnimation(parent: _earthController, curve: Curves.easeOutBack),
    );

    _earthOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _earthController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeIn),
      ),
    );

    // ==========================================================
    // LOGO
    // ==========================================================

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _logoPosition = Tween<double>(begin: -1.5, end: 0.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutCubic),
    );

    _logoScale = Tween<double>(begin: 0.25, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );

    _logoRotation = Tween<double>(begin: -0.45, end: 0.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutCubic),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    // ==========================================================
    // TEXT
    // ==========================================================

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _textOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeIn));

    _textSlide = Tween<double>(begin: 30, end: 0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
    );

    // ==========================================================
    // START
    // ==========================================================

    _startAnimation();
  }

  // ==========================================================
  // SPLASH SEQUENCE
  // ==========================================================

  Future<void> _startAnimation() async {
    await _earthController.forward();

    await Future.delayed(const Duration(milliseconds: 150));

    await _logoController.forward();

    await Future.delayed(const Duration(milliseconds: 150));

    await _textController.forward();

    await Future.delayed(const Duration(milliseconds: 1000));

    if (!mounted) return;

    await _checkLoginStatus();
  }

  // ==========================================================
  // CHECK FIREBASE LOGIN
  // ==========================================================

  Future<void> _checkLoginStatus() async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    if (user != null) {
      debugPrint("MediMind: Existing Firebase session found.");

      debugPrint("MediMind: Logged in user = ${user.email}");

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 800),
          pageBuilder: (context, animation, secondaryAnimation) {
            return const MainNavigation();
          },
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );

            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 1.04, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
    } else {
      debugPrint("MediMind: No Firebase session found.");

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 800),
          pageBuilder: (context, animation, secondaryAnimation) {
            return const OnboardingScreen();
          },
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            );

            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 1.08, end: 1.0).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
                child: child,
              ),
            );
          },
        ),
      );
    }
  }

  // ==========================================================
  // DISPOSE
  // ==========================================================

  @override
  void dispose() {
    _earthController.dispose();
    _logoController.dispose();
    _textController.dispose();

    super.dispose();
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff020617),
      body: Stack(
        children: [
          // ======================================================
          // BACKGROUND
          // ======================================================
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.1,
                  colors: [
                    Color(0xff123B68),
                    Color(0xff071426),
                    Color(0xff020617),
                  ],
                ),
              ),
            ),
          ),

          // ======================================================
          // STARS
          // ======================================================
          Positioned.fill(child: CustomPaint(painter: _StarsPainter())),

          // ======================================================
          // EARTH
          // ======================================================
          Center(
            child: AnimatedBuilder(
              animation: _earthController,
              builder: (context, child) {
                return Opacity(
                  opacity: _earthOpacity.value.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: _earthScale.value,
                    child: Transform.rotate(
                      angle: _earthRotation.value,
                      child: child,
                    ),
                  ),
                );
              },
              child: Container(
                width: 270,
                height: 270,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    center: Alignment(-0.35, -0.35),
                    radius: 0.9,
                    colors: [
                      Color(0xff4FC3F7),
                      Color(0xff1976D2),
                      Color(0xff0D47A1),
                      Color(0xff020617),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xff2196F3).withValues(alpha: 0.35),
                      blurRadius: 80,
                      spreadRadius: 15,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ======================================================
          // LOGO
          // ======================================================
          Center(
            child: AnimatedBuilder(
              animation: _logoController,
              builder: (context, child) {
                return Opacity(
                  opacity: _logoOpacity.value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(_logoPosition.value * 120, 0),
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: Transform.rotate(
                        angle: _logoRotation.value,
                        child: child,
                      ),
                    ),
                  ),
                );
              },
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xff22D3EE),
                      Color(0xff2563EB),
                      Color(0xff4338CA),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xff22D3EE).withValues(alpha: 0.45),
                      blurRadius: 45,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.health_and_safety_rounded,
                  color: Colors.white,
                  size: 58,
                ),
              ),
            ),
          ),

          // ======================================================
          // TEXT
          // ======================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 100,
            child: AnimatedBuilder(
              animation: _textController,
              builder: (context, child) {
                return Opacity(
                  opacity: _textOpacity.value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, _textSlide.value),
                    child: child,
                  ),
                );
              },
              child: Column(
                children: [
                  const Text(
                    "MediMind AI",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Your intelligent health companion",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.58),
                      fontSize: 14,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ======================================================
          // LOADING INDICATOR
          // ======================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 45,
            child: Center(
              child: SizedBox(
                width: 42,
                height: 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: const LinearProgressIndicator(
                    backgroundColor: Color(0xff1E293B),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xff22D3EE),
                    ),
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

// ================================================================
// STARS
// ================================================================

class _StarsPainter extends CustomPainter {
  final math.Random random = math.Random(7);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.35);

    for (int i = 0; i < 90; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;

      final radius = 0.4 + random.nextDouble() * 1.1;

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
