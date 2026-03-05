import 'package:flutter/material.dart';

// ─── App Theme ───
class AppTheme {
  static const Color primaryColor = Color(0xFF6DA252);
  static const Color primaryDark = Color(0xFF558B3E);
  static const Color accentColor = Color(0xFF55588B);
  static const Color dangerColor = Color(0xFFE74C3C);
  static const Color warningColor = Color(0xFFF39C12);
  static const Color successColor = Color(0xFF27AE60);
  static const Color infoColor = Color(0xFF3498DB);
  static const Color bgLight = Color(0xFFF8F9FA);
  static const Color cardShadow = Color(0x1A000000);

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorSchemeSeed: primaryColor,
    brightness: Brightness.light,
    scaffoldBackgroundColor: bgLight,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shadowColor: cardShadow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
    ),
  );

  // Status colors
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return successColor;
      case 'sent':
      case 'viewed':
        return infoColor;
      case 'partial':
        return warningColor;
      case 'draft':
        return Colors.grey;
      case 'cancelled':
      case 'overdue':
        return dangerColor;
      default:
        return Colors.grey;
    }
  }
}
