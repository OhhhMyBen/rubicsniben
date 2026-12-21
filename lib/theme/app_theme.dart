import 'package:flutter/material.dart';

/// Design tokens and themes for Rubics ni Ben.
/// Uses deep dark studio surfaces (#0F1117, #1A1D27) so the 6 Rubik's Cube
/// sticker colors pop with maximum contrast.
class AppTheme {
  static const Color darkBackground = Color(0xFF0F1117);
  static const Color darkSurface = Color(0xFF141720);
  static const Color darkCard = Color(0xFF1A1D27);
  static const Color darkCardElevated = Color(0xFF232735);
  static const Color darkBorder = Color(0xFF2D3343);

  static const Color primaryAccent = Color(0xFF4D8EFF);
  static const Color primaryLight = Color(0xFFADC6FF);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFFACC15);
  static const Color error = Color(0xFFFFB4AB);

  // Standard 6-face Rubik's Cube sticker colors
  static const Color cubeWhite = Color(0xFFF8FAFC);
  static const Color cubeYellow = Color(0xFFFACC15);
  static const Color cubeRed = Color(0xFFEF4444);
  static const Color cubeOrange = Color(0xFFF97316);
  static const Color cubeGreen = Color(0xFF22C55E);
  static const Color cubeBlue = Color(0xFF3B82F6);

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: primaryAccent,
        onPrimary: Color(0xFF001C46),
        secondary: Color(0xFF304671),
        onSecondary: Color(0xFFD8E2FF),
        surface: darkCard,
        onSurface: Color(0xFFF1F5F9),
        error: error,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F7FC),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF0058BE),
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: Color(0xFF11131A),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFC2C6D6)),
        ),
      ),
    );
  }
}
