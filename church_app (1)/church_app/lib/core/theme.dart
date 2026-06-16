// lib/core/theme.dart
import 'package:flutter/material.dart';
import 'constants.dart';

class AppTheme {
  AppTheme._();

  static ThemeData lightTheme(double fontScale) {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppConstants.primaryColor,
        brightness: Brightness.light,
        primary: AppConstants.primaryColor,
        secondary: AppConstants.secondaryColor,
        error: AppConstants.errorColor,
      ),
      scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        actionsIconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppConstants.primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
              color: AppConstants.primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
              color: AppConstants.errorColor, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          textStyle: TextStyle(
            fontSize: 16 * fontScale,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppConstants.primaryColor,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppConstants.primaryColor.withValues(alpha: 0.1),
        labelStyle: const TextStyle(color: AppConstants.primaryColor),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE0E0E0),
        thickness: 1,
      ),
      textTheme: _buildTextTheme(Brightness.light, fontScale),
      iconTheme: const IconThemeData(color: AppConstants.primaryColor),
    );
  }

  static ThemeData darkTheme(double fontScale) {
    const darkBg = Color(0xFF121212);
    const darkSurface = Color(0xFF1E1E1E);
    const darkCard = Color(0xFF2A2A2A);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppConstants.primaryColor,
        brightness: Brightness.dark,
        primary: const Color(0xFF7986CB),
        secondary: AppConstants.secondaryColor,
        error: AppConstants.errorColor,
        surface: darkSurface,
      ),
      scaffoldBackgroundColor: darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        actionsIconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkSurface,
        selectedItemColor: Color(0xFF7986CB),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2C2C2C),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(0xFF7986CB), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
              color: AppConstants.errorColor, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF7986CB),
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          textStyle: TextStyle(
            fontSize: 16 * fontScale,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFF7986CB),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Color(0xFF7986CB),
        foregroundColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF7986CB).withValues(alpha: 0.2),
        labelStyle: const TextStyle(color: Color(0xFF7986CB)),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF3A3A3A),
        thickness: 1,
      ),
      textTheme: _buildTextTheme(Brightness.dark, fontScale),
      iconTheme: const IconThemeData(color: Color(0xFF7986CB)),
    );
  }

  static TextTheme _buildTextTheme(Brightness brightness, double fontScale) {
    final baseColor =
        brightness == Brightness.light ? Colors.black87 : Colors.white;
    final subtleColor =
        brightness == Brightness.light ? Colors.black54 : Colors.white70;

    return TextTheme(
      displayLarge: TextStyle(
          fontSize: 57 * fontScale, color: baseColor, fontWeight: FontWeight.w300),
      displayMedium: TextStyle(
          fontSize: 45 * fontScale, color: baseColor, fontWeight: FontWeight.w300),
      displaySmall: TextStyle(
          fontSize: 36 * fontScale, color: baseColor, fontWeight: FontWeight.w400),
      headlineLarge: TextStyle(
          fontSize: 32 * fontScale, color: baseColor, fontWeight: FontWeight.w600),
      headlineMedium: TextStyle(
          fontSize: 28 * fontScale, color: baseColor, fontWeight: FontWeight.w600),
      headlineSmall: TextStyle(
          fontSize: 24 * fontScale, color: baseColor, fontWeight: FontWeight.w600),
      titleLarge: TextStyle(
          fontSize: 22 * fontScale, color: baseColor, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(
          fontSize: 16 * fontScale, color: baseColor, fontWeight: FontWeight.w500),
      titleSmall: TextStyle(
          fontSize: 14 * fontScale, color: baseColor, fontWeight: FontWeight.w500),
      bodyLarge: TextStyle(
          fontSize: 16 * fontScale, color: baseColor, fontWeight: FontWeight.w400),
      bodyMedium: TextStyle(
          fontSize: 14 * fontScale, color: baseColor, fontWeight: FontWeight.w400),
      bodySmall: TextStyle(
          fontSize: 12 * fontScale, color: subtleColor, fontWeight: FontWeight.w400),
      labelLarge: TextStyle(
          fontSize: 14 * fontScale, color: baseColor, fontWeight: FontWeight.w500),
      labelMedium: TextStyle(
          fontSize: 12 * fontScale, color: baseColor, fontWeight: FontWeight.w500),
      labelSmall: TextStyle(
          fontSize: 11 * fontScale, color: subtleColor, fontWeight: FontWeight.w500),
    );
  }
}
