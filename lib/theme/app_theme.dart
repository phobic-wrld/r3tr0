import 'package:flutter/material.dart';

class AppTheme {
  // 🔥 Core Brand Colors
  static const Color racingRed = Color(0xFFD50000);
  static const Color carbonBlack = Color(0xFF121212);
  static const Color carbonGrey = Color(0xFF1E1E1E);
  static const Color softWhite = Color(0xFFF5F5F5);

  // ✅ Added Missing Colors (for HomePage + future UI)
  static const Color blueprintBlue = Color(0xFF1E3A5F);
  static const Color asphaltBlack = Color(0xFF0D0D0D);
  static const Color paperWhite = Color(0xFFF4F1EA);

  /// =========================
  /// 🌙 DARK RETRO THEME
  /// =========================
  static final ThemeData darkRetroTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: carbonBlack,

    colorScheme: const ColorScheme.dark(
      primary: racingRed,
      secondary: Colors.redAccent,
      surface: carbonGrey,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: carbonBlack,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: softWhite,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: softWhite),
    ),

    cardTheme: CardThemeData(
      color: carbonGrey,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: racingRed.withOpacity(0.3),
        ),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: racingRed,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: carbonGrey,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );

  /// =========================
  /// ☀ LIGHT RETRO THEME
  /// =========================
  static final ThemeData lightRetroTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: paperWhite,

    colorScheme: const ColorScheme.light(
      primary: racingRed,
      secondary: Colors.redAccent,
      surface: Colors.white,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.black,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: Colors.black),
    ),

    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: racingRed.withOpacity(0.2),
        ),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: racingRed,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}
