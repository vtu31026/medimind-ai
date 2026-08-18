import 'dart:ui';

import 'package:flutter/material.dart';

import '../profile/profile_screen.dart';
import '../ai_chat/ai_chat_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../medicine/medicine_screen.dart';
import '../report_scanner/report_scanner_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentIndex = 0;

  final List<Widget> pages = const [
    DashboardScreen(),
    ReportScannerScreen(),
    MedicineScreen(),
    AIChatScreen(),
    ProfileScreen(),
  ];

  void changePage(int index) {
    if (currentIndex == index) return;

    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xff020617),

      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.98, end: 1.0).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(currentIndex),
          child: pages[currentIndex],
        ),
      ),

      bottomNavigationBar: _buildNavigationBar(),
    );
  }

  Widget _buildNavigationBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: 78,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),

              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.12),
                  Colors.white.withValues(alpha: 0.05),
                ],
              ),

              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 1,
              ),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),

                BoxShadow(
                  color: const Color(0xff2196F3).withValues(alpha: 0.08),
                  blurRadius: 35,
                  spreadRadius: 2,
                ),
              ],
            ),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(icon: Icons.home_rounded, label: "Home", index: 0),

                _navItem(
                  icon: Icons.description_rounded,
                  label: "Reports",
                  index: 1,
                ),

                _navItem(
                  icon: Icons.medication_rounded,
                  label: "Medicine",
                  index: 2,
                ),

                _navItem(icon: Icons.smart_toy_rounded, label: "AI", index: 3),

                _navItem(
                  icon: Icons.person_rounded,
                  label: "Profile",
                  index: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final bool selected = currentIndex == index;

    return GestureDetector(
      onTap: () => changePage(index),

      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,

        width: 64,
        height: 62,

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),

          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xff2196F3).withValues(alpha: 0.35),
                    const Color(0xff00BCD4).withValues(alpha: 0.18),
                  ],
                )
              : null,

          border: selected
              ? Border.all(color: Colors.cyanAccent.withValues(alpha: 0.25))
              : null,

          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.cyanAccent.withValues(alpha: 0.18),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 250),

              child: Icon(
                icon,
                size: 24,
                color: selected
                    ? Colors.cyanAccent
                    : Colors.white.withValues(alpha: 0.55),
              ),
            ),

            const SizedBox(height: 4),

            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),

              style: TextStyle(
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.48),
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: 0.2,
              ),

              child: Text(label),
            ),

            const SizedBox(height: 3),

            AnimatedContainer(
              duration: const Duration(milliseconds: 250),

              width: selected ? 5 : 0,
              height: selected ? 5 : 0,

              decoration: const BoxDecoration(
                color: Colors.cyanAccent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
