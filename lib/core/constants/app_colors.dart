import 'package:flutter/material.dart';

class AppColors {
  // Theme Background & Surfaces
  static const Color background = Color(0xFFFAF6EE); // --bg
  static const Color card = Color(0xFFFFFFFF);       // --card
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE9DFD0);     // --line

  // Brand / Primaries
  static const Color primary = Color(0xFF4A2F1E);    // --pri
  static const Color onPrimary = Color(0xFFFFF6EA);  // --onpri
  static const Color brandOrange = Color(0xFFE8742A); // --acc

  // Text
  static const Color textPrimary = Color(0xFF2A1C12); // --ink
  static const Color textSecondary = Color(0xFF6B5848); // --muted
  static const Color textMuted = Color(0xFF9E8C7E);

  // Status Tones
  static const Color revenueGreen = Color(0xFF3F6B1E); // --pos
  static const Color revenueGreenLight = Color(0xFFE5EDD0); // --goodbg
  static const Color expenseRed = Color(0xFFB3361F);   // --neg
  static const Color expenseRedLight = Color(0xFFF6D9D2);  // --badbg
  static const Color warnAmber = Color(0xFF8A5200);   // --warn
  static const Color warnAmberLight = Color(0xFFF8E7C2); // --warnbg

  // Progress Bar & Chips
  static const Color track = Color(0xFFEADFCC);      // --track
  static const Color chipBackground = Color(0xFFF1E9DC);
  static const Color soft = Color(0xFFF8E3D0);

  // Dark Hero Card
  static const Color hero = Color(0xFF3B2418);       // --hero
  static const Color heroText = Color(0xFFFFF6EA);   // --herotxt

  // Multi-color Stacked Bar & Dot Palette
  static const List<Color> palette = [
    Color(0xFFE8742A), // Orange
    Color(0xFF8FA85A), // Olive green
    Color(0xFFF2C14E), // Gold yellow
    Color(0xFFA99BEE), // Soft purple
    Color(0xFFD6A77A), // Tan
    Color(0xFFB08968), // Brown
    Color(0xFF8C7B6B), // Gray-brown
  ];
}
