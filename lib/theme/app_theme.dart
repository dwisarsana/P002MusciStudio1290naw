import 'package:flutter/material.dart';

class AppTheme {
  // Primary Colors - Music Studio AI Palette
  static const Color primaryDark = Color(0xFF0F172A); // Slate 900
  static const Color accentNeon = Color(0xFF8B5CF6); // Violet 500
  static const Color secondaryNeon = Color(0xFF06B6D4); // Cyan 500
  static const Color deepSoil = Color(0xFF020617); // Slate 950
  static const Color warmSand = Color(0xFF1E293B); // Slate 800
  static const Color mistWhite = Color(0xFFF1F5F9); // Slate 100
  static const Color sunGlow = Color(0xFFF59E0B); // Amber 500
  static const Color skyBlue = Color(0xFF3B82F6); // Blue 500
  static const Color slate = Color(0xFF94A3B8); // Slate 400
  static const Color charcoal = Color(0xFF0F172A); // Slate 900
  static const Color cream = Color(0xFFF5F5F5); // Off-white

  // Gradients for existing widgets compatibility
  static const LinearGradient leafGradient = LinearGradient(
    colors: [accentNeon, skyBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sunGradient = LinearGradient(
    colors: [Color(0xAAFF007F), Color(0x00FF007F)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static ThemeData get theme => ThemeData(
        fontFamily: 'SF Pro Display',
        scaffoldBackgroundColor: primaryDark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accentNeon,
          brightness: Brightness.dark,
          primary: accentNeon,
          secondary: secondaryNeon,
          surface: primaryDark,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: mistWhite,
            letterSpacing: -1.0,
            height: 1.2,
          ),
          headlineSmall: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: mistWhite,
            letterSpacing: -0.5,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: mistWhite,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: mistWhite,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: mistWhite,
            height: 1.5,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: slate,
            height: 1.4,
          ),
          labelSmall: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: slate,
            letterSpacing: 0.5,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentNeon,
            foregroundColor: primaryDark,
            textStyle: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        iconTheme: const IconThemeData(
          color: accentNeon,
        ),
      );

  // Compatibility alias for lightTheme
  static ThemeData get lightTheme => theme; // Always use dark theme for Music Studio AI
}
