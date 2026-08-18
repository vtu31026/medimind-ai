import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/medicine.dart';

class MedicineService {
  static const String _key = "medicines";

  // GET ALL MEDICINES
  static Future<List<Medicine>> getMedicines() async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> data = prefs.getStringList(_key) ?? [];

    return data.map((item) => Medicine.fromJson(jsonDecode(item))).toList();
  }

  // SAVE MEDICINE
  static Future<void> saveMedicine(Medicine medicine) async {
    final prefs = await SharedPreferences.getInstance();

    final medicines = await getMedicines();

    medicines.add(medicine);

    await prefs.setStringList(
      _key,
      medicines.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  // UPDATE MEDICINE
  static Future<void> updateMedicine(Medicine medicine) async {
    final prefs = await SharedPreferences.getInstance();

    final medicines = await getMedicines();

    final index = medicines.indexWhere((m) => m.id == medicine.id);

    if (index != -1) {
      medicines[index] = medicine;
    }

    await prefs.setStringList(
      _key,
      medicines.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  // DELETE MEDICINE
  static Future<void> deleteMedicine(String id) async {
    final prefs = await SharedPreferences.getInstance();

    final medicines = await getMedicines();

    medicines.removeWhere((m) => m.id == id);

    await prefs.setStringList(
      _key,
      medicines.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  // MARK MEDICINE AS TAKEN
  static Future<void> markAsTaken(String id) async {
    final medicines = await getMedicines();

    final index = medicines.indexWhere((m) => m.id == id);

    if (index == -1) return;

    medicines[index] = medicines[index].copyWith(taken: true);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      _key,
      medicines.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  // REMOVE ALL DATA
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_key);
  }
}
