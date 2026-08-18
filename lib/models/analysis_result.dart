class MedicalTest {
  final String name;
  final String value;
  final String unit;

  final String normalRange;
  final String difference;
  final String status;
  final String severity;

  final String explanation;
  final List<String> possibleEffects;
  final List<String> possibleCauses;
  final List<String> foods;
  final List<String> lifestyle;
  final String doctorAdvice;

  MedicalTest({
    required this.name,
    required this.value,
    required this.unit,
    required this.normalRange,
    required this.difference,
    required this.status,
    required this.severity,
    required this.explanation,
    required this.possibleEffects,
    required this.possibleCauses,
    required this.foods,
    required this.lifestyle,
    required this.doctorAdvice,
  });

  factory MedicalTest.fromJson(Map<String, dynamic> json) {
    return MedicalTest(
      name: json['name']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      normalRange: json['normal_range']?.toString() ?? '',
      difference: json['difference']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Unknown',
      severity: json['severity']?.toString() ?? 'None',

      explanation:
          json['explanation']?.toString() ??
          json['importance']?.toString() ??
          '',

      possibleEffects: _toStringList(json['possible_effects']),

      possibleCauses: _toStringList(json['possible_causes']),

      foods: _toStringList(json['foods']),

      lifestyle: _toStringList(json['lifestyle']),

      doctorAdvice: json['doctor_advice']?.toString() ?? '',
    );
  }

  static List<String> _toStringList(dynamic value) {
    if (value is! List) {
      return <String>[];
    }

    return value
        .map((item) => item.toString())
        .where((item) => item.trim().isNotEmpty)
        .toList();
  }
}

// ============================================================
// ANALYSIS RESULT
// ============================================================

class AnalysisResult {
  final int healthScore;
  final String riskLevel;
  final String summary;
  final List<MedicalTest> tests;
  final List<String> recommendations;

  AnalysisResult({
    required this.healthScore,
    required this.riskLevel,
    required this.summary,
    required this.tests,
    required this.recommendations,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    final rawScore = json['health_score'];

    int score = 0;

    if (rawScore is int) {
      score = rawScore;
    } else if (rawScore is num) {
      score = rawScore.round();
    } else {
      score = int.tryParse(rawScore?.toString() ?? '') ?? 0;
    }

    score = score.clamp(0, 100);

    final rawTests = json['tests'];

    final List<MedicalTest> parsedTests = [];

    if (rawTests is List) {
      for (final item in rawTests) {
        if (item is Map) {
          parsedTests.add(
            MedicalTest.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return AnalysisResult(
      healthScore: score,

      riskLevel: json['risk_level']?.toString() ?? 'Unknown',

      summary: json['summary']?.toString() ?? '',

      tests: parsedTests,

      recommendations: _toStringList(json['recommendations']),
    );
  }

  static List<String> _toStringList(dynamic value) {
    if (value is! List) {
      return <String>[];
    }

    return value
        .map((item) => item.toString())
        .where((item) => item.trim().isNotEmpty)
        .toList();
  }
}
