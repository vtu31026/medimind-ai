import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class HealthStorageService {
  static const String key = "health_records";

  static Future<void> saveRecord(Map<String, dynamic> record) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> records = prefs.getStringList(key) ?? [];

    records.add(jsonEncode(record));

    await prefs.setStringList(key, records);
  }

  static Future<List<Map<String, dynamic>>> getRecords() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> records = prefs.getStringList(key) ?? [];

    return records
        .map((e) => Map<String, dynamic>.from(jsonDecode(e)))
        .toList();
  }

  // ==============================
  // Latest Report
  // ==============================
  static Future<Map<String, dynamic>?> getLatestRecord() async {
    final records = await getRecords();

    if (records.isEmpty) {
      return null;
    }

    return records.last;
  }

  // ==============================
  // Total Reports
  // ==============================
  static Future<int> getTotalReports() async {
    final records = await getRecords();
    return records.length;
  }

  // ==============================
  // Average Health Score
  // ==============================
  static Future<double> getAverageScore() async {
    final records = await getRecords();

    if (records.isEmpty) {
      return 0;
    }

    double total = 0;

    for (final record in records) {
      total += (record["score"] ?? 0).toDouble();
    }

    return total / records.length;
  }

  // ==============================
  // Highest Health Score
  // ==============================
  static Future<int> getHighestScore() async {
    final records = await getRecords();

    if (records.isEmpty) {
      return 0;
    }

    int highest = 0;

    for (final record in records) {
      final score = (record["score"] ?? 0) as int;

      if (score > highest) {
        highest = score;
      }
    }

    return highest;
  }

  // ==============================
  // Lowest Health Score
  // ==============================
  static Future<int> getLowestScore() async {
    final records = await getRecords();

    if (records.isEmpty) {
      return 0;
    }

    int lowest = (records.first["score"] ?? 0) as int;

    for (final record in records) {
      final score = (record["score"] ?? 0) as int;

      if (score < lowest) {
        lowest = score;
      }
    }

    return lowest;
  }

  // ==============================
  // Health Trend
  // ==============================
  static Future<String> getHealthTrend() async {
    final records = await getRecords();

    if (records.length < 2) {
      return "Not enough data";
    }

    final latest = (records.last["score"] ?? 0) as int;
    final previous = (records[records.length - 2]["score"] ?? 0) as int;

    if (latest > previous) {
      return "Improving";
    } else if (latest < previous) {
      return "Declining";
    } else {
      return "Stable";
    }
  }

  // ==============================
  // Clear All Records
  // ==============================
  static Future<void> clearAllRecords() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
