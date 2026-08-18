import 'dart:convert';
import 'package:http/http.dart' as http;

class AiApiService {
  // CHANGE THIS IP AFTER YOU SEND YOUR ipconfig RESULT
  static const String baseUrl =
      "https://interpreted-microphone-managed-movement.trycloudflare.com";

  static Future<Map<String, dynamic>> analyzeReport(String reportText) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/analyze_report"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": reportText}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Failed to connect to MediMind AI Backend: $e");
    }
  }
}
