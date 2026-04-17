import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background   = Color(0xFF0D0F14);
  static const Color surface      = Color(0xFF161921);
  static const Color card         = Color(0xFF1E2230);
  static const Color card2        = Color(0xFF252A3A);
  static const Color accent       = Color(0xFFF0C040);
  static const Color accentOrange = Color(0xFFFF6B35);
  static const Color green        = Color(0xFF3DDC84);
  static const Color purple       = Color(0xFF6C7AFF);
  static const Color textPrimary  = Color(0xFFEEF0F7);
  static const Color textMuted    = Color(0xFF7A8099);
  static const Color border       = Color(0xFF2A2F42);
  static const Color error        = Color(0xFFFF4D4D);
  static const Color warning      = Color(0xFFFFB020);

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, accentOrange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
