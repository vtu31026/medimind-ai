import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/analysis_result.dart';
import '../../services/report_scanner_service.dart';
import '../../services/api_service.dart';
import 'report_result_screen.dart';
import '../../services/health_storage_service.dart';

class ReportScannerScreen extends StatefulWidget {
  const ReportScannerScreen({super.key});

  @override
  State<ReportScannerScreen> createState() => _ReportScannerScreenState();
}

class _ReportScannerScreenState extends State<ReportScannerScreen>
    with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();

  bool loading = false;

  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 0.92, end: 1.05).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // ============================================================
  // IMAGE SCANNING
  // ============================================================

  Future<void> _scan(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source);

    if (image == null) return;

    setState(() => loading = true);

    try {
      final text = await ReportScannerService.extractText(File(image.path));

      final AnalysisResult result = await ApiService.analyzeReport(text);

      await HealthStorageService.saveRecord({
        "date": DateTime.now().toString(),
        "score": result.healthScore,
        "risk": result.riskLevel,
        "summary": result.summary,
        "recommendations": result.recommendations,
        "tests": result.tests
            .map(
              (e) => {
                "name": e.name,
                "value": e.value,
                "unit": e.unit,
                "normal_range": e.normalRange,
                "difference": e.difference,
                "status": e.status,
                "severity": e.severity,
                "importance": e.explanation,
                "possible_effects": e.possibleEffects,
                "possible_causes": e.possibleCauses,
                "foods": e.foods,
                "lifestyle": e.lifestyle,
                "doctor_advice": e.doctorAdvice,
              },
            )
            .toList(),
      });

      if (!mounted) return;

      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, animation, secondaryAnimation) =>
              ReportResultScreen(result: result),
          transitionsBuilder: (_, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );

            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: const Color(0xffB91C1C),
        ),
      );
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  // ============================================================
  // PDF
  // ============================================================

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result == null) return;

    final path = result.files.single.path;

    if (path == null) return;

    final file = File(path);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Selected PDF: ${result.files.single.name}\n\n"
          "PDF AI analysis will be implemented next.",
        ),
      ),
    );

    debugPrint(file.path);
  }

  // ============================================================
  // MAIN UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff020617),

      body: Stack(
        children: [
          // ------------------------------------------------------
          // BACKGROUND
          // ------------------------------------------------------
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xff061A2E),
                    Color(0xff03101D),
                    Color(0xff020617),
                  ],
                ),
              ),
            ),
          ),

          // ------------------------------------------------------
          // TOP BLUE GLOW
          // ------------------------------------------------------
          Positioned(
            top: -150,
            right: -100,
            child: _Glow(size: 350, color: const Color(0xff00E5FF)),
          ),

          // ------------------------------------------------------
          // BOTTOM BLUE GLOW
          // ------------------------------------------------------
          Positioned(
            bottom: -180,
            left: -130,
            child: _Glow(size: 380, color: const Color(0xff1565C0)),
          ),

          // ------------------------------------------------------
          // CONTENT
          // ------------------------------------------------------
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
              child: Column(
                children: [
                  _buildHeader(),

                  const SizedBox(height: 30),

                  _buildScannerCore(),

                  const SizedBox(height: 32),

                  _buildScanInfo(),

                  const SizedBox(height: 25),

                  _buildActionButtons(),

                  const SizedBox(height: 25),

                  _buildSecurityInfo(),
                ],
              ),
            ),
          ),

          // ------------------------------------------------------
          // LOADING OVERLAY
          // ------------------------------------------------------
          if (loading) _buildLoadingOverlay(),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.07),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: const Icon(
            Icons.document_scanner_rounded,
            color: Colors.cyanAccent,
            size: 24,
          ),
        ),

        const SizedBox(width: 14),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "MEDICAL SCANNER",
                style: TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),

              SizedBox(height: 5),

              Text(
                "Analyze Your Report",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.greenAccent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.greenAccent.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.greenAccent,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                "READY",
                style: TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SCANNER CORE
  // ============================================================

  Widget _buildScannerCore() {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: SizedBox(
            width: 270,
            height: 270,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer glow
                Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyanAccent.withValues(alpha: 0.12),
                        blurRadius: 55,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),

                // Outer ring
                CustomPaint(
                  size: const Size(250, 250),
                  painter: _ScannerRingPainter(
                    rotation: _rotationAnimation.value,
                  ),
                ),

                // Inner glass
                Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.cyanAccent.withValues(alpha: 0.12),
                        Colors.blue.withValues(alpha: 0.06),
                        Colors.transparent,
                      ],
                    ),
                    border: Border.all(
                      color: Colors.cyanAccent.withValues(alpha: 0.18),
                    ),
                  ),
                ),

                // Medical icon
                Container(
                  width: 115,
                  height: 115,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xff071A2E),
                    border: Border.all(
                      color: Colors.cyanAccent.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyanAccent.withValues(alpha: 0.18),
                        blurRadius: 25,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.health_and_safety_rounded,
                    size: 58,
                    color: Colors.cyanAccent,
                  ),
                ),

                // Corner HUD labels
                const Positioned(
                  top: 18,
                  left: 24,
                  child: Text(
                    "SCAN",
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),

                const Positioned(
                  bottom: 18,
                  right: 24,
                  child: Text(
                    "AI",
                    style: TextStyle(
                      color: Colors.cyanAccent,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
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

  // ============================================================
  // INFORMATION
  // ============================================================

  Widget _buildScanInfo() {
    return Column(
      children: [
        const Text(
          "TURN YOUR REPORT INTO INSIGHTS",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          "MediMind AI reads your medical report, "
          "extracts important values and provides "
          "personalized health insights.",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.48),
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ACTION BUTTONS
  // ============================================================

  Widget _buildActionButtons() {
    return Column(
      children: [
        _ScannerButton(
          icon: Icons.camera_alt_rounded,
          title: "Scan With Camera",
          subtitle: "Capture your medical report",
          primary: true,
          onTap: () => _scan(ImageSource.camera),
        ),

        const SizedBox(height: 13),

        _ScannerButton(
          icon: Icons.photo_library_rounded,
          title: "Choose From Gallery",
          subtitle: "Select an existing report image",
          onTap: () => _scan(ImageSource.gallery),
        ),

        const SizedBox(height: 13),

        _ScannerButton(
          icon: Icons.picture_as_pdf_rounded,
          title: "Upload PDF",
          subtitle: "Select a medical PDF document",
          onTap: _pickPdf,
        ),
      ],
    );
  }

  // ============================================================
  // SECURITY INFO
  // ============================================================

  Widget _buildSecurityInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withValues(alpha: 0.035),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.greenAccent.withValues(alpha: 0.08),
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: Colors.greenAccent,
              size: 20,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "PRIVATE & SECURE",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  "Your medical information is handled securely.",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // LOADING OVERLAY
  // ============================================================

  Widget _buildLoadingOverlay() {
    return Positioned.fill(
      child: Container(
        color: const Color(0xff020617).withValues(alpha: 0.92),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _rotationAnimation.value * 6.28,
                    child: Container(
                      width: 95,
                      height: 95,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.cyanAccent, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.cyanAccent.withValues(alpha: 0.3),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.document_scanner_rounded,
                        color: Colors.cyanAccent,
                        size: 42,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 30),

              const Text(
                "ANALYZING REPORT",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Extracting medical information...",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.45),
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: 150,
                child: LinearProgressIndicator(
                  minHeight: 3,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Colors.cyanAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================================
// SCANNER BUTTON
// ==================================================================

class _ScannerButton extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool primary;
  final VoidCallback onTap;

  const _ScannerButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.primary = false,
  });

  @override
  State<_ScannerButton> createState() => _ScannerButtonState();
}

class _ScannerButtonState extends State<_ScannerButton> {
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
        scale: pressed ? 0.975 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: widget.primary
                ? LinearGradient(
                    colors: [
                      const Color(0xff0EA5E9).withValues(alpha: 0.22),
                      const Color(0xff06B6D4).withValues(alpha: 0.10),
                    ],
                  )
                : null,
            color: widget.primary
                ? null
                : Colors.white.withValues(alpha: 0.045),
            border: Border.all(
              color: widget.primary
                  ? Colors.cyanAccent.withValues(alpha: 0.28)
                  : Colors.white.withValues(alpha: 0.09),
            ),
            boxShadow: widget.primary
                ? [
                    BoxShadow(
                      color: Colors.cyanAccent.withValues(alpha: 0.10),
                      blurRadius: 22,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.primary
                      ? Colors.cyanAccent.withValues(alpha: 0.12)
                      : Colors.white.withValues(alpha: 0.06),
                  border: Border.all(
                    color: widget.primary
                        ? Colors.cyanAccent.withValues(alpha: 0.22)
                        : Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Icon(
                  widget.icon,
                  color: widget.primary ? Colors.cyanAccent : Colors.white70,
                  size: 25,
                ),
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
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.40),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: widget.primary
                    ? Colors.cyanAccent.withValues(alpha: 0.65)
                    : Colors.white24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================================
// GLOW
// ==================================================================

class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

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
              color.withValues(alpha: 0.15),
              color.withValues(alpha: 0.04),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================================
// SCANNER RING PAINTER
// ==================================================================

class _ScannerRingPainter extends CustomPainter {
  final double rotation;

  _ScannerRingPainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final radius = size.width / 2 - 8;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = Colors.cyanAccent.withValues(alpha: 0.25);

    canvas.drawCircle(center, radius, paint);

    final activePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.cyanAccent;

    const startAngle = -1.57;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle + rotation * 6.28,
      1.4,
      false,
      activePaint,
    );

    final smallPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, radius - 18, smallPaint);

    // Small scanner markers.

    for (int i = 0; i < 8; i++) {
      final angle = (i / 8) * 6.28;

      final x1 = center.dx + (radius - 5) * _cos(angle);

      final y1 = center.dy + (radius - 5) * _sin(angle);

      final x2 = center.dx + (radius - 14) * _cos(angle);

      final y2 = center.dy + (radius - 14) * _sin(angle);

      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), smallPaint);
    }
  }

  double _cos(double value) {
    return _cosInternal(value);
  }

  double _sin(double value) {
    return _sinInternal(value);
  }

  double _cosInternal(double value) {
    // Small approximation is enough for visual marker placement.
    return value == 0 ? 1 : _dartCos(value);
  }

  double _sinInternal(double value) {
    return value == 0 ? 0 : _dartSin(value);
  }

  double _dartCos(double value) {
    return _trigCos(value);
  }

  double _dartSin(double value) {
    return _trigSin(value);
  }

  double _trigCos(double x) {
    double result = 1;
    double term = 1;

    for (int i = 1; i <= 8; i++) {
      term *= -x * x / ((2 * i - 1) * (2 * i));
      result += term;
    }

    return result;
  }

  double _trigSin(double x) {
    double result = x;
    double term = x;

    for (int i = 1; i <= 8; i++) {
      term *= -x * x / ((2 * i) * (2 * i + 1));
      result += term;
    }

    return result;
  }

  @override
  bool shouldRepaint(covariant _ScannerRingPainter oldDelegate) {
    return oldDelegate.rotation != rotation;
  }
}
