import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xff2563EB);
  static const Color secondary = Color(0xff38BDF8);

  static const Color background = Color(0xffF8FAFC);

  static const Color text = Color(0xff1E293B);

  static const LinearGradient mainGradient = LinearGradient(
    colors: [Color(0xff2563EB), Color(0xff0EA5E9), Color(0xff06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
