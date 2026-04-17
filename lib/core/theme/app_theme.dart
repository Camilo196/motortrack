import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = GoogleFonts.dmSansTextTheme();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.surface,
        primary: AppColors.accent,
        secondary: AppColors.accentOrange,
        error: AppColors.error,
        onPrimary: AppColors.background,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: base.copyWith(
        displayLarge:  base.displayLarge?.copyWith(fontFamily: 'Syne', fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        displayMedium: base.displayMedium?.copyWith(fontFamily: 'Syne', fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        displaySmall:  base.displaySmall?.copyWith(fontFamily: 'Syne', fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        headlineMedium:base.headlineMedium?.copyWith(fontFamily: 'Syne', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        headlineSmall: base.headlineSmall?.copyWith(fontFamily: 'Syne', fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1, color: AppColors.textMuted),
        bodyLarge:     base.bodyLarge?.copyWith(fontSize: 14, color: AppColors.textPrimary),
        bodyMedium:    base.bodyMedium?.copyWith(fontSize: 13, color: AppColors.textPrimary),
        bodySmall:     base.bodySmall?.copyWith(fontSize: 11, color: AppColors.textMuted),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(fontFamily: 'Syne', fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        border:        OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
        errorBorder:   OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.error)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.card,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    );
  }
}
