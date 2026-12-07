import 'package:flutter/material.dart';

/// Colours and styles used by every screen.
class AppTheme {
  static const primary = Color(0xFF0B8457); // padel court green
  static const accent = Color(0xFFF5B700); // padel ball yellow

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: primary, secondary: accent);
    final round = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF6F8F7),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          shape: round,
        ),
      ),
      cardTheme: CardThemeData(elevation: 1, color: Colors.white, shape: round),
    );
  }
}
