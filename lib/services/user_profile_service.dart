import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';

class UserProfileService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String collection = "users";

  // =========================================================
  // SAVE PROFILE
  // =========================================================

  static Future<void> saveProfile(UserProfile profile) async {
    try {
      debugPrint("Saving profile...");

      await _firestore
          .collection(collection)
          .doc(profile.uid)
          .set(profile.toMap());

      debugPrint("Profile saved successfully.");
    } catch (e) {
      debugPrint("Error saving profile: $e");
      rethrow;
    }
  }

  // =========================================================
  // GET PROFILE
  // =========================================================

  static Future<UserProfile?> getProfile(String uid) async {
    try {
      final doc = await _firestore.collection(collection).doc(uid).get();

      if (!doc.exists || doc.data() == null) {
        return null;
      }

      return UserProfile.fromMap(doc.data()!);
    } catch (e) {
      debugPrint("Error loading profile: $e");
      return null;
    }
  }
}
