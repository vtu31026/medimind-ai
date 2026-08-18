import 'package:flutter/material.dart';

import '../../../services/api_service.dart';
import '../../../models/analysis_result.dart';

class ReportAnalyzerScreen extends StatefulWidget {
  const ReportAnalyzerScreen({super.key});

  @override
  State<ReportAnalyzerScreen> createState() => _ReportAnalyzerScreenState();
}

class _ReportAnalyzerScreenState extends State<ReportAnalyzerScreen> {
  final TextEditingController reportController = TextEditingController();

  bool loading = false;

  AnalysisResult? result;

  // ============================================================
  // ANALYZE REPORT
  // ============================================================

  Future<void> analyzeReport() async {
    final text = reportController.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your report text")),
      );

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      loading = true;
      result = null;
    });

    try {
      final response = await ApiService.analyzeReport(text);

      if (!mounted) return;

      setState(() {
        result = response;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst("Exception: ", ""))),
      );
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    reportController.dispose();
    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AI Report Analyzer")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ==================================================
              // REPORT INPUT
              // ==================================================
              TextField(
                controller: reportController,
                maxLines: 8,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  hintText: "Paste blood report text here",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              // ==================================================
              // ANALYZE BUTTON
              // ==================================================
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: loading ? null : analyzeReport,
                  child: loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text("Analyze Report"),
                ),
              ),

              const SizedBox(height: 20),

              // ==================================================
              // RESULT
              // ==================================================
              if (result != null)
                Expanded(child: _ReportResultView(result: result!)),
            ],
          ),
        ),
      ),
    );
  }
}

// ================================================================
// REPORT RESULT VIEW
// ================================================================

class _ReportResultView extends StatelessWidget {
  final AnalysisResult result;

  const _ReportResultView({required this.result});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        // ========================================================
        // HEALTH SCORE
        // ========================================================
        Text(
          "Health Score: ${result.healthScore}",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        // ========================================================
        // RISK LEVEL
        // ========================================================
        Text("Risk Level: ${result.riskLevel}"),

        const SizedBox(height: 12),

        // ========================================================
        // SUMMARY
        // ========================================================
        if (result.summary.isNotEmpty) ...[
          Text(result.summary),
          const SizedBox(height: 12),
        ],

        // ========================================================
        // RECOMMENDATIONS
        // ========================================================
        if (result.recommendations.isNotEmpty) ...[
          const Text(
            "Recommendations",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          ...result.recommendations.map(
            (recommendation) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text("• $recommendation"),
            ),
          ),
        ],
      ],
    );
  }
}
