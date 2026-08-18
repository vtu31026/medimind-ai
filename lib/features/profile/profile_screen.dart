import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'edit_profile_screen.dart';
import '../history/history_screen.dart';
import '../medicine/medicine_reminder_screen.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final String userName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!
        : "MediMind User";

    final String email = user?.email ?? "";

    return Scaffold(
      backgroundColor: const Color(0xff020617),

      body: Stack(
        children: [
          // =====================================================
          // BACKGROUND
          // =====================================================
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xff071A2E),
                    Color(0xff04111F),
                    Color(0xff020617),
                  ],
                ),
              ),
            ),
          ),

          // =====================================================
          // GLOW 1
          // =====================================================
          Positioned(
            top: -100,
            right: -80,
            child: _GlowCircle(size: 260, color: const Color(0xff2196F3)),
          ),

          // =====================================================
          // GLOW 2
          // =====================================================
          Positioned(
            bottom: 80,
            left: -130,
            child: _GlowCircle(size: 300, color: const Color(0xff00BCD4)),
          ),

          // =====================================================
          // CONTENT
          // =====================================================
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),

              child: Column(
                children: [
                  // =================================================
                  // HEADER
                  // =================================================
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "MY PROFILE",
                              style: TextStyle(
                                color: Colors.cyanAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2,
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              "MediMind Identity",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),

                      _HeaderIcon(
                        icon: Icons.edit_rounded,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EditProfileScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // =================================================
                  // PROFILE IDENTITY CARD
                  // =================================================
                  _IdentityCard(name: userName, email: email),

                  const SizedBox(height: 28),

                  // =================================================
                  // HEALTH SECTION
                  // =================================================
                  const _SectionTitle(
                    title: "HEALTH SPACE",
                    subtitle: "Your personal health information",
                  ),

                  const SizedBox(height: 14),

                  _ProfileAction(
                    icon: Icons.history_rounded,
                    title: "Health History",
                    subtitle: "View previous reports and health records",
                    iconColor: const Color(0xff42A5F5),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HistoryScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  _ProfileAction(
                    icon: Icons.notifications_active_rounded,
                    title: "Medicine Reminders",
                    subtitle: "Manage your medication schedule",
                    iconColor: const Color(0xff26C6DA),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MedicineReminderScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 28),

                  // =================================================
                  // ACCOUNT SECTION
                  // =================================================
                  const _SectionTitle(
                    title: "ACCOUNT",
                    subtitle: "Manage your MediMind experience",
                  ),

                  const SizedBox(height: 14),

                  _ProfileAction(
                    icon: Icons.person_outline_rounded,
                    title: "Edit Profile",
                    subtitle: "Update your personal information",
                    iconColor: const Color(0xff7E57C2),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfileScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  _ProfileAction(
                    icon: Icons.shield_outlined,
                    title: "Privacy",
                    subtitle: "Learn how your health data is protected",
                    iconColor: const Color(0xff66BB6A),
                    onTap: () {
                      _showPrivacyDialog(context);
                    },
                  ),

                  const SizedBox(height: 12),

                  _ProfileAction(
                    icon: Icons.info_outline_rounded,
                    title: "About MediMind AI",
                    subtitle: "AI-powered healthcare assistant",
                    iconColor: const Color(0xffAB47BC),
                    onTap: () {
                      _showAboutDialog(context);
                    },
                  ),

                  const SizedBox(height: 28),

                  // =================================================
                  // LOGOUT
                  // =================================================
                  _LogoutButton(
                    onTap: () async {
                      await AuthService.logout();

                      if (!context.mounted) return;

                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                  ),

                  const SizedBox(height: 25),

                  // =================================================
                  // BRAND
                  // =================================================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.cyanAccent,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.cyanAccent, blurRadius: 8),
                          ],
                        ),
                      ),

                      const SizedBox(width: 9),

                      Text(
                        "MEDIMIND AI",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.35),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =============================================================
  // PRIVACY DIALOG
  // =============================================================

  static void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return _GlassDialog(
          icon: Icons.shield_rounded,
          title: "Your Privacy",
          content:
              "Your health reports and personal information are stored securely. "
              "MediMind AI does not share your information without your permission.",
        );
      },
    );
  }

  // =============================================================
  // ABOUT DIALOG
  // =============================================================

  static void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return _GlassDialog(
          icon: Icons.health_and_safety_rounded,
          title: "MediMind AI",
          content:
              "MediMind AI is an AI-powered healthcare assistant designed "
              "to help you analyze reports, manage medicines and understand "
              "your health information.",
        );
      },
    );
  }
}

// ===============================================================
// IDENTITY CARD
// ===============================================================

class _IdentityCard extends StatelessWidget {
  final String name;
  final String email;

  const _IdentityCard({required this.name, required this.email});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),

      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),

        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),

            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xff2196F3).withValues(alpha: 0.18),
                Colors.white.withValues(alpha: 0.06),
              ],
            ),

            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),

            boxShadow: [
              BoxShadow(
                color: const Color(0xff2196F3).withValues(alpha: 0.12),
                blurRadius: 35,
                spreadRadius: 2,
              ),
            ],
          ),

          child: Row(
            children: [
              // Avatar
              Container(
                width: 82,
                height: 82,

                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xff4FC3F7), Color(0xff1565C0)],
                  ),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyanAccent.withValues(alpha: 0.25),
                      blurRadius: 22,
                    ),
                  ],
                ),

                child: const Icon(
                  Icons.person_rounded,
                  size: 48,
                  color: Colors.white,
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      email,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,

                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Colors.greenAccent,
                            shape: BoxShape.circle,
                          ),
                        ),

                        const SizedBox(width: 7),

                        Text(
                          "ACCOUNT ACTIVE",
                          style: TextStyle(
                            color: Colors.greenAccent.withValues(alpha: 0.85),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===============================================================
// SECTION TITLE
// ===============================================================

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 34,

          decoration: BoxDecoration(
            color: Colors.cyanAccent,
            borderRadius: BorderRadius.circular(5),

            boxShadow: [
              BoxShadow(
                color: Colors.cyanAccent.withValues(alpha: 0.5),
                blurRadius: 10,
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),

            const SizedBox(height: 3),

            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ===============================================================
// PROFILE ACTION
// ===============================================================

class _ProfileAction extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final VoidCallback onTap;

  const _ProfileAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.onTap,
  });

  @override
  State<_ProfileAction> createState() => _ProfileActionState();
}

class _ProfileActionState extends State<_ProfileAction> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => pressed = true);
      },

      onTapUp: (_) {
        setState(() => pressed = false);
        widget.onTap();
      },

      onTapCancel: () {
        setState(() => pressed = false);
      },

      child: AnimatedScale(
        scale: pressed ? 0.975 : 1.0,

        duration: const Duration(milliseconds: 120),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),

          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),

            child: Container(
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),

                color: Colors.white.withValues(alpha: 0.055),

                border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
              ),

              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,

                      color: widget.iconColor.withValues(alpha: 0.14),

                      border: Border.all(
                        color: widget.iconColor.withValues(alpha: 0.2),
                      ),
                    ),

                    child: Icon(widget.icon, color: widget.iconColor, size: 25),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          widget.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,

                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.43),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 15,
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===============================================================
// LOGOUT BUTTON
// ===============================================================

class _LogoutButton extends StatefulWidget {
  final VoidCallback onTap;

  const _LogoutButton({required this.onTap});

  @override
  State<_LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends State<_LogoutButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => pressed = true);
      },

      onTapUp: (_) {
        setState(() => pressed = false);
        widget.onTap();
      },

      onTapCancel: () {
        setState(() => pressed = false);
      },

      child: AnimatedScale(
        scale: pressed ? 0.97 : 1.0,

        duration: const Duration(milliseconds: 120),

        child: Container(
          width: double.infinity,
          height: 58,

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),

            color: const Color(0xffEF4444).withValues(alpha: 0.09),

            border: Border.all(
              color: const Color(0xffEF4444).withValues(alpha: 0.22),
            ),
          ),

          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout_rounded, color: Color(0xffF87171), size: 20),

              SizedBox(width: 10),

              Text(
                "SIGN OUT",
                style: TextStyle(
                  color: Color(0xffF87171),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===============================================================
// HEADER ICON
// ===============================================================

class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        width: 46,
        height: 46,

        decoration: BoxDecoration(
          shape: BoxShape.circle,

          color: Colors.white.withValues(alpha: 0.07),

          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),

        child: Icon(icon, color: Colors.cyanAccent, size: 21),
      ),
    );
  }
}

// ===============================================================
// GLow
// ===============================================================

class _GlowCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,

        decoration: BoxDecoration(
          shape: BoxShape.circle,

          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.14),
              color.withValues(alpha: 0.03),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

// ===============================================================
// GLASS DIALOG
// ===============================================================

class _GlassDialog extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _GlassDialog({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,

      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),

        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),

          child: Container(
            padding: const EdgeInsets.all(25),

            decoration: BoxDecoration(
              color: const Color(0xff0B1728).withValues(alpha: 0.94),

              borderRadius: BorderRadius.circular(28),

              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 65,
                  height: 65,

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,

                    color: Colors.cyanAccent.withValues(alpha: 0.12),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyanAccent.withValues(alpha: 0.18),
                        blurRadius: 20,
                      ),
                    ],
                  ),

                  child: Icon(icon, color: Colors.cyanAccent, size: 32),
                ),

                const SizedBox(height: 18),

                Text(
                  title,
                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 15),

                Text(
                  content,
                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,

                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },

                    style: TextButton.styleFrom(
                      backgroundColor: Colors.cyanAccent.withValues(alpha: 0.1),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),

                    child: const Text(
                      "CLOSE",
                      style: TextStyle(
                        color: Colors.cyanAccent,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
