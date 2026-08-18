import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../models/user_profile.dart';
import '../../../services/user_profile_service.dart';

class DashboardHeader extends StatefulWidget {
  const DashboardHeader({super.key});

  @override
  State<DashboardHeader> createState() => _DashboardHeaderState();
}

class _DashboardHeaderState extends State<DashboardHeader>
    with TickerProviderStateMixin {
  UserProfile? profile;

  late final AnimationController _entranceController;
  late final AnimationController _floatController;

  late final Animation<double> _earthAnimation;
  late final Animation<double> _logoAnimation;
  late final Animation<double> _contentAnimation;
  late final Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    // ============================================================
    // MAIN ENTRANCE ANIMATION
    // ============================================================

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // Earth animation.
    _earthAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    // IMPORTANT:
    // easeOutBack can overshoot above 1.0.
    // Therefore it must NOT be used directly as an Opacity value.
    //
    // We use a bounded Tween so opacity is ALWAYS 0.0 - 1.0.
    _logoAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.20, 0.82, curve: Curves.easeOutCubic),
      ),
    );

    // Content animation.
    _contentAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    // Glow animation.
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeInOut),
    );

    // ============================================================
    // FLOATING ANIMATION
    // ============================================================

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    _floatController.repeat(reverse: true);

    _entranceController.forward();

    loadProfile();
  }

  // ============================================================
  // LOAD USER PROFILE
  // ============================================================

  Future<void> loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      final data = await UserProfileService.getProfile(user.uid);

      if (!mounted) return;

      setState(() {
        profile = data;
      });
    } catch (_) {
      // Keep default profile text if loading fails.
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _entranceController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  // ============================================================
  // DISPLAY NAME
  // ============================================================

  String get displayName {
    if (profile != null && profile!.name.isNotEmpty) {
      return profile!.name;
    }

    return "MediMind User";
  }

  // ============================================================
  // SUBTITLE
  // ============================================================

  String get subtitle {
    if (profile != null && profile!.bloodGroup.isNotEmpty) {
      return "Blood Group : ${profile!.bloodGroup}";
    }

    return "Complete your profile";
  }

  // ============================================================
  // SAFE OPACITY
  // ============================================================
  //
  // Extra protection against animation values outside the
  // valid Flutter opacity range.
  //
  double _safeOpacity(double value) {
    return value.clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_entranceController, _floatController]),
      builder: (context, child) {
        final floatValue = math.sin(_floatController.value * math.pi * 2) * 3;

        final earthOpacity = _safeOpacity(_earthAnimation.value);

        final logoOpacity = _safeOpacity(_logoAnimation.value);

        final contentOpacity = _safeOpacity(_contentAnimation.value);

        final glowValue = _safeOpacity(_glowAnimation.value);

        final logoPosition = 25 + (logoOpacity * 85);

        final logoScale = 0.65 + (logoOpacity * 0.35);

        final earthPosition = -30 + (earthOpacity * 20);

        final earthScale = 0.82 + (earthOpacity * 0.18);

        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff0B1F3A), Color(0xff071426), Color(0xff020617)],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            boxShadow: [
              BoxShadow(
                color: const Color(
                  0xff2196F3,
                ).withValues(alpha: 0.10 + (glowValue * 0.08)),
                blurRadius: 35,
                spreadRadius: 1,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            children: [
              // ==================================================
              // BACKGROUND GLOW
              // ==================================================
              Positioned(
                top: -90,
                right: -70,
                child: Container(
                  width: 230,
                  height: 230,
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

              Positioned(
                bottom: -100,
                left: -70,
                child: Container(
                  width: 220,
                  height: 220,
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

              // ==================================================
              // MAIN HEADER
              // ==================================================
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                child: Column(
                  children: [
                    // =================================================
                    // EARTH + LOGO AREA
                    // =================================================
                    SizedBox(
                      height: 125,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // ------------------------------------------------
                          // EARTH
                          // ------------------------------------------------
                          Positioned(
                            left: earthPosition,
                            top: 25 - (floatValue * 0.25),
                            child: Transform.scale(
                              scale: earthScale,
                              child: Opacity(
                                opacity: earthOpacity,
                                child: const _EarthWidget(),
                              ),
                            ),
                          ),

                          // ------------------------------------------------
                          // LIGHT TRAIL
                          // ------------------------------------------------
                          Positioned(
                            left: 55,
                            right: 25,
                            top: 57,
                            child: Opacity(
                              opacity: logoOpacity,
                              child: Container(
                                height: 2,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      const Color(
                                        0xff22D3EE,
                                      ).withValues(alpha: 0.55),
                                      const Color(
                                        0xff3B82F6,
                                      ).withValues(alpha: 0.15),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // ------------------------------------------------
                          // MEDIMIND LOGO
                          // ------------------------------------------------
                          Positioned(
                            left: logoPosition,
                            top: 31 + floatValue,
                            child: Transform.scale(
                              scale: logoScale,
                              child: Opacity(
                                opacity: logoOpacity,
                                child: const _MediMindLogo(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // =================================================
                    // GREETING + USER INFO
                    // =================================================
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Transform.translate(
                        offset: Offset((1 - contentOpacity) * -35, 0),
                        child: Opacity(
                          opacity: contentOpacity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Good Morning 👋",
                                style: TextStyle(
                                  color: Color(0xff94A3B8),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.8,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 27,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.7,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                subtitle,
                                style: const TextStyle(
                                  color: Color(0xff64748B),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // =================================================
                    // BOTTOM STATUS ROW
                    // =================================================
                    Row(
                      children: [
                        const Expanded(
                          child: _StatusChip(
                            icon: Icons.auto_awesome_rounded,
                            text: "AI ACTIVE",
                            color: Color(0xff22D3EE),
                          ),
                        ),

                        const SizedBox(width: 10),

                        _NotificationButton(onPressed: () {}),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ==================================================================
// EARTH
// ==================================================================

class _EarthWidget extends StatelessWidget {
  const _EarthWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      height: 82,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.35, -0.35),
          radius: 0.85,
          colors: [Color(0xff42A5F5), Color(0xff1565C0), Color(0xff071426)],
          stops: [0.0, 0.55, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff2196F3).withValues(alpha: 0.45),
            blurRadius: 28,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Continents
          Positioned(
            left: 18,
            top: 18,
            child: Transform.rotate(
              angle: -0.15,
              child: Container(
                width: 22,
                height: 15,
                decoration: BoxDecoration(
                  color: const Color(0xff4CAF50).withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Positioned(
            right: 13,
            top: 30,
            child: Container(
              width: 18,
              height: 27,
              decoration: BoxDecoration(
                color: const Color(0xff66BB6A).withValues(alpha: 0.60),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),

          Positioned(
            left: 29,
            bottom: 13,
            child: Container(
              width: 14,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xff81C784).withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Atmosphere
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xff90CAF9).withValues(alpha: 0.45),
                width: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================================
// MEDIMIND LOGO
// ==================================================================

class _MediMindLogo extends StatelessWidget {
  const _MediMindLogo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff22D3EE), Color(0xff3B82F6), Color(0xff7C3AED)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xff22D3EE).withValues(alpha: 0.40),
                blurRadius: 25,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(
            Icons.health_and_safety_rounded,
            color: Colors.white,
            size: 32,
          ),
        ),

        const SizedBox(width: 10),

        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "MediMind",
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              "AI",
              style: TextStyle(
                color: Color(0xff22D3EE),
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ==================================================================
// STATUS CHIP
// ==================================================================

class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _StatusChip({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================================
// NOTIFICATION BUTTON
// ==================================================================

class _NotificationButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _NotificationButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: const Icon(
          Icons.notifications_none_rounded,
          color: Colors.white,
          size: 23,
        ),
      ),
    );
  }
}
