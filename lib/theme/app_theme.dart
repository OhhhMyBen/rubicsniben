import 'package:flutter/material.dart';

class AppTheme {
  // Core dark theme palette
  static const Color background = Color(0xFF0F1117);
  static const Color card = Color(0xFF1A1D27);
  static const Color cardElevated = Color(0xFF222634);
  static const Color border = Color(0xFF2A2F3E);
  static const Color accent = Color(0xFF3B82F6);
  static const Color warningAmber = Color(0xFFF59E0B);

  // Cube sticker colors
  static const Color stickerWhite = Color(0xFFF8FAFC);
  static const Color stickerYellow = Color(0xFFFACC15);
  static const Color stickerUnsolved = Color(0xFF2D3348);
  static const Color stickerRed = Color(0xFFEF4444);
  static const Color stickerOrange = Color(0xFFF97316);
  static const Color stickerGreen = Color(0xFF22C55E);
  static const Color stickerBlue = Color(0xFF3B82F6);

  // Text colors
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);

  static ThemeData darkTheme() {
    const colorScheme = ColorScheme.dark(
      primary: accent,
      secondary: stickerYellow,
      surface: card,
      onPrimary: Colors.white,
      onSurface: textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      cardColor: card,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.3,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}
