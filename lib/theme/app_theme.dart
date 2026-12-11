import 'package:flutter/material.dart';

class AppColors {
  static const Color gold = Color(0xFFFFD700);
  static const Color goldLight = Color(0xFFFFF1A8);
  static const Color goldDark = Color(0xFFB8860B);
  static const Color goldDeep = Color(0xFF8B6914);
  static const Color black = Color(0xFF0A0A0A);
  static const Color blackSoft = Color(0xFF121212);
  static const Color diamond = Color(0xFFE8F4FF);
  static const Color diamondBlue = Color(0xFFA8D8FF);
  static const Color red = Color(0xFFE53935);
  static const Color green = Color(0xFF4CAF50);
}

class AppTheme {
  static ThemeData get darkLuxury {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.black,
      primaryColor: AppColors.gold,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        secondary: AppColors.goldLight,
        surface: AppColors.blackSoft,
        onPrimary: Colors.black,
        onSurface: AppColors.gold,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'serif',
          color: AppColors.gold,
          fontWeight: FontWeight.bold,
          fontSize: 42,
          letterSpacing: 4,
          shadows: [
            Shadow(color: AppColors.gold, blurRadius: 20),
            Shadow(color: Colors.black, blurRadius: 4, offset: Offset(2, 2)),
          ],
        ),
        headlineMedium: TextStyle(
          color: AppColors.gold,
          fontWeight: FontWeight.w600,
          fontSize: 22,
          letterSpacing: 1.2,
        ),
        titleMedium: TextStyle(
          color: AppColors.goldLight,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: TextStyle(
          color: AppColors.goldLight,
          fontSize: 14,
        ),
        labelLarge: TextStyle(
          color: AppColors.gold,
          fontWeight: FontWeight.bold,
          fontSize: 18,
          letterSpacing: 1,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          elevation: 12,
          shadowColor: AppColors.gold.withOpacity(0.6),
        ),
      ),
    );
  }
}

/// Luxury gold gradient decoration
BoxDecoration goldFrameDecoration({
  double borderRadius = 16,
  double borderWidth = 2.5,
  bool glowing = true,
}) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(borderRadius),
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFFF8DC),
        Color(0xFFFFD700),
        Color(0xFFDAA520),
        Color(0xFFB8860B),
        Color(0xFFFFD700),
      ],
      stops: [0.0, 0.25, 0.5, 0.75, 1.0],
    ),
    boxShadow: glowing
        ? [
            BoxShadow(
              color: AppColors.gold.withOpacity(0.55),
              blurRadius: 18,
              spreadRadius: 1,
            ),
            BoxShadow(
              color: AppColors.gold.withOpacity(0.25),
              blurRadius: 40,
              spreadRadius: 4,
            ),
          ]
        : null,
  );
}

BoxDecoration darkPanelDecoration({double borderRadius = 18}) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(borderRadius),
    color: const Color(0xFF0D0D0D),
    border: Border.all(
      color: AppColors.gold.withOpacity(0.7),
      width: 1.8,
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.gold.withOpacity(0.15),
        blurRadius: 12,
        spreadRadius: 0,
      ),
    ],
  );
}

LinearGradient get goldTextGradient => const LinearGradient(
      colors: [
        Color(0xFFFFF8DC),
        Color(0xFFFFD700),
        Color(0xFFFFA500),
        Color(0xFFFFD700),
        Color(0xFFFFF8DC),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
