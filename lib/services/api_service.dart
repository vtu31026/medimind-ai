import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/analysis_result.dart';

class ApiService {
  static const String baseUrl = 'https://medimind-ai-backend-3t4x.onrender.com';

  static const Duration _chatTimeout = Duration(seconds: 90);
  static const Duration _reportTimeout = Duration(seconds: 120);

  // ============================================================
  // AI CHAT
  // ============================================================

  static Future<String> askAI(String message) async {
    final cleanMessage = message.trim();

    if (cleanMessage.isEmpty) {
      return 'Please enter a question.';
    }

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/chat'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'message': cleanMessage}),
          )
          .timeout(_chatTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          final reply = decoded['reply'];

          if (reply != null && reply.toString().trim().isNotEmpty) {
            return reply.toString().trim();
          }
        }

        return 'MediMind AI returned an empty response.';
      }

      return _serverError(response);
    } on http.ClientException {
      return 'Unable to connect to MediMind AI. '
          'Please check your internet connection.';
    } on FormatException {
      return 'MediMind AI returned an invalid response.';
    } catch (_) {
      return 'MediMind AI is temporarily unavailable. '
          'Please try again.';
    }
  }

  // ============================================================
  // MEDICAL REPORT ANALYSIS
  // ============================================================

  static Future<AnalysisResult> analyzeReport(String reportText) async {
    final cleanText = reportText.trim();

    if (cleanText.isEmpty) {
      throw Exception('No medical report text was received.');
    }

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/analyze_report'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'text': cleanText}),
          )
          .timeout(_reportTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(_serverError(response));
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map) {
        throw Exception('Invalid report response received from server.');
      }

      final json = Map<String, dynamic>.from(decoded);

      return AnalysisResult.fromJson(json);
    } on http.ClientException {
      throw Exception(
        'Unable to connect to the MediMind AI server. '
        'Please check your internet connection.',
      );
    } on FormatException {
      throw Exception('The report analysis server returned invalid JSON.');
    } on Exception {
      rethrow;
    } catch (_) {
      throw Exception('Report analysis failed. Please try again.');
    }
  }

  // ============================================================
  // BACKEND HEALTH CHECK
  // ============================================================

  static Future<bool> checkBackend() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/health'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 30));

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ============================================================
  // SERVER ERROR
  // ============================================================

  static String _serverError(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'] ?? decoded['error'];

        if (message != null && message.toString().trim().isNotEmpty) {
          return 'Server error: ${message.toString()}';
        }
      }
    } catch (_) {
      // Ignore invalid server error JSON.
    }

    return 'Server error: HTTP ${response.statusCode}.';
  }
}
