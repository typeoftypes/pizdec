import 'package:flutter/material.dart';

class AppColors {
  static const Color gold = Color(0xFFFFD700);
  static const Color goldLight = Color(0xFFFFF1A8);
  static const Color goldSoft = Color(0xFFE8C547);
  static const Color goldDark = Color(0xFFB8860B);
  static const Color goldDeep = Color(0xFF8B6914);
  static const Color goldMuted = Color(0xFFC9A227);
  static const Color black = Color(0xFF0A0A0A);
  static const Color blackSoft = Color(0xFF121212);
  static const Color panel = Color(0xFF0F0C04);
  static const Color diamond = Color(0xFFE8F4FF);
  static const Color diamondBlue = Color(0xFFA8D8FF);
  static const Color red = Color(0xFFE53935);
  static const Color green = Color(0xFF4CAF50);
  /// Readable body text on dark gold panels
  static const Color readable = Color(0xFFFFF8E7);
  static const Color readableDim = Color(0xFFD4C48A);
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
        surface: AppColors.panel,
        onPrimary: Colors.black,
        onSurface: AppColors.readable,
      ),
      dividerColor: AppColors.gold.withOpacity(0.25),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.gold,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: AppColors.gold,
          fontWeight: FontWeight.bold,
          fontSize: 42,
          letterSpacing: 4,
        ),
        headlineMedium: TextStyle(
          color: AppColors.gold,
          fontWeight: FontWeight.w600,
          fontSize: 22,
        ),
        titleMedium: TextStyle(
          color: AppColors.readable,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: TextStyle(
          color: AppColors.readable,
          fontSize: 14,
        ),
        bodySmall: TextStyle(
          color: AppColors.readableDim,
          fontSize: 12,
        ),
        labelLarge: TextStyle(
          color: AppColors.gold,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.gold : AppColors.goldMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.gold.withOpacity(0.45)
              : AppColors.gold.withOpacity(0.15),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1A1500),
        contentTextStyle: const TextStyle(color: AppColors.readable),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.gold.withOpacity(0.4)),
        ),
      ),
    );
  }
}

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
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF1A1508),
        Color(0xFF0C0A04),
        Color(0xFF080600),
      ],
    ),
    border: Border.all(
      color: AppColors.gold.withOpacity(0.55),
      width: 1.4,
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.gold.withOpacity(0.18),
        blurRadius: 14,
        spreadRadius: 0,
      ),
      BoxShadow(
        color: AppColors.gold.withOpacity(0.08),
        blurRadius: 28,
        spreadRadius: 2,
      ),
    ],
  );
}

BoxDecoration goldScaffoldGradient() {
  return const BoxDecoration(
    gradient: RadialGradient(
      center: Alignment(0, -0.5),
      radius: 1.2,
      colors: [
        Color(0xFF4A3800),
        Color(0xFF2A1F00),
        Color(0xFF120E00),
        Color(0xFF050505),
      ],
      stops: [0.0, 0.35, 0.7, 1.0],
    ),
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

InputDecoration goldInputDecoration({
  required String label,
  String? hint,
}) {
  return InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: AppColors.gold.withOpacity(0.85)),
    hintText: hint,
    hintStyle: TextStyle(color: AppColors.readableDim.withOpacity(0.5)),
    filled: true,
    fillColor: const Color(0xFF0A0800),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.gold.withOpacity(0.45)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
    ),
  );
}
