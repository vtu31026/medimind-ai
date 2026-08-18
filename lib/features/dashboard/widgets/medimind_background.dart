import 'dart:math' as math;
import 'package:flutter/material.dart';

class MediMindBackground extends StatelessWidget {
  final Widget child;

  const MediMindBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff020617), Color(0xff071A2F), Color(0xff06111F)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -100,
            child: _glow(260, Colors.blue.withValues(alpha: 0.10)),
          ),

          Positioned(
            bottom: -140,
            left: -100,
            child: _glow(280, Colors.cyan.withValues(alpha: 0.08)),
          ),

          Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _StarPainter())),
          ),

          child,
        ],
      ),
    );
  }

  Widget _glow(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 40)],
      ),
    );
  }
}

class MediMindEarth extends StatelessWidget {
  final double size;

  const MediMindEarth({super.key, this.size = 190});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                center: Alignment(-0.35, -0.35),
                radius: 0.9,
                colors: [
                  Color(0xff38BDF8),
                  Color(0xff2563EB),
                  Color(0xff0F3B70),
                  Color(0xff020617),
                ],
                stops: [0.0, 0.35, 0.72, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.cyan.withValues(alpha: 0.45),
                  blurRadius: 35,
                  spreadRadius: 3,
                ),
              ],
            ),
          ),

          ClipOval(
            child: SizedBox(
              width: size,
              height: size,
              child: CustomPaint(painter: _EarthPainter()),
            ),
          ),

          Container(
            width: size - 8,
            height: size - 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.20),
                width: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EarthPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final radius = size.width / 2;

    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.16);

    // Longitude lines
    for (int i = -2; i <= 2; i++) {
      final width = radius * (0.35 + (i.abs() * 0.16));

      canvas.drawOval(
        Rect.fromCenter(center: center, width: width, height: radius * 2),
        gridPaint,
      );
    }

    // Latitude lines
    for (int i = -2; i <= 2; i++) {
      final y = center.dy + i * radius * 0.28;

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx, y),
          width: radius * 1.75,
          height: radius * 0.45,
        ),
        gridPaint,
      );
    }

    // Simple continent-like shapes
    final landPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.greenAccent.withValues(alpha: 0.22);

    final path1 = Path();

    path1.moveTo(center.dx - radius * 0.62, center.dy - radius * 0.35);
    path1.lineTo(center.dx - radius * 0.30, center.dy - radius * 0.52);
    path1.lineTo(center.dx - radius * 0.10, center.dy - radius * 0.22);
    path1.lineTo(center.dx - radius * 0.28, center.dy + radius * 0.02);
    path1.lineTo(center.dx - radius * 0.50, center.dy - radius * 0.05);
    path1.close();

    canvas.drawPath(path1, landPaint);

    final path2 = Path();

    path2.moveTo(center.dx + radius * 0.05, center.dy - radius * 0.05);
    path2.lineTo(center.dx + radius * 0.35, center.dy - radius * 0.30);
    path2.lineTo(center.dx + radius * 0.58, center.dy - radius * 0.12);
    path2.lineTo(center.dx + radius * 0.42, center.dy + radius * 0.22);
    path2.lineTo(center.dx + radius * 0.12, center.dy + radius * 0.12);
    path2.close();

    canvas.drawPath(path2, landPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _StarPainter extends CustomPainter {
  final math.Random random = math.Random(10);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.18);

    for (int i = 0; i < 70; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.3;

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
