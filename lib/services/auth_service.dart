import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // =========================================================
  // REGISTER
  // =========================================================

  static Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      debugPrint('Registration successful.');

      return result;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      debugPrint('Registration error: $e');
      throw Exception(e.toString());
    }
  }

  // =========================================================
  // LOGIN
  // =========================================================

  static Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    debugPrint('Starting Firebase login...');

    try {
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      debugPrint('Firebase login successful.');

      return result;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      debugPrint('Login error: $e');
      rethrow;
    }
  }

  // =========================================================
  // FORGOT PASSWORD
  // =========================================================

  static Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // =========================================================
  // LOGOUT
  // =========================================================

  static Future<void> logout() async {
    await _auth.signOut();
  }

  // =========================================================
  // CURRENT USER
  // =========================================================

  static User? get currentUser => _auth.currentUser;
}
