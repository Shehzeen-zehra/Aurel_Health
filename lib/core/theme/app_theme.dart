import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Main colors
  static const Color primaryColor = Color(0xFF5B4BE6);
  static const Color primaryLight = Color(0xFF6D5BF0);
  static const Color primaryDark = Color(0xFF4A3CD6);
  static const Color deepViolet = Color(0xFF2E2699);
  static const Color midnight = Color(0xFF1F1B3A);

  // Text colors
  static const Color textColor = Color(0xFF1F1B3A);
  static const Color mutedText = Color(0xFF5E5B7A);

  // Background
  static const Color backgroundColor = Color(0xFFF7F5FF);
  static const Color white = Colors.white;

  // Pastel colors
  static const Color lavender = Color(0xFFECE8FF);
  static const Color peach = Color(0xFFFFE3D3);
  static const Color mint = Color(0xFFD9F5EA);
  static const Color sky = Color(0xFFDCEEFF);
  static const Color rose = Color(0xFFFFE0EA);
  static const Color coral = Color(0xFFFF8A6B);

  // Allergy alert
  static const Color alertBackground = Color(0xFFFFE9E2);
  static const Color alertText = Color(0xFFA3301A);

  // Shapes
  static const double cardRadius = 24;
  static const double buttonRadius = 18;
  static const double screenPadding = 20;

  // Shadows
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: deepViolet.withValues(alpha: 0.07),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
  ];

  // Typography
  static TextTheme get textTheme => GoogleFonts.outfitTextTheme(
    const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        color: midnight,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: midnight,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: midnight,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: midnight,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: textColor,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textColor,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: mutedText,
      ),
    ),
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: coral,
        surface: white,
      ),
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        foregroundColor: midnight,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: white,
          minimumSize: const Size(44, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lavender),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lavender),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
    );
  }
}
