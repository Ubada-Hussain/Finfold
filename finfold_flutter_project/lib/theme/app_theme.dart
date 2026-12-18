import 'package:flutter/material.dart';

class AppTheme {
  static const seed = Color(0xFFE8742A);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      surface: const Color(0xFFFAF6EE),
    ),
    scaffoldBackgroundColor: const Color(0xFFFAF6EE),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFFAF6EE),
      foregroundColor: Color(0xFF2A1C12),
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFE9DFD0)),
      ),
    ),
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFB7AEF5),
      brightness: Brightness.dark,
      surface: const Color(0xFF231F4F),
    ),
    scaffoldBackgroundColor: const Color(0xFF231F4F),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF231F4F),
      foregroundColor: Color(0xFFF6EEE4),
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF2E2A63),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      margin: EdgeInsets.zero,
    ),
  );
}
