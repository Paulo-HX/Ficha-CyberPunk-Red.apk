import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF0F62FE),
      onPrimary: Colors.white,
      secondary: Color(0xFFF59E0B),
      onSecondary: Color(0xFF0F172A),
      error: Color(0xFFDC2626),
      onError: Colors.white,
      surface: Color(0xFFFCFBF7),
      onSurface: Color(0xFF0F172A),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFCFBF7),
        foregroundColor: Color(0xFF0F172A),
        elevation: 0,
      ),
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF38BDF8),
      onPrimary: Color(0xFF082F49),
      secondary: Color(0xFFF59E0B),
      onSecondary: Color(0xFF0F172A),
      error: Color(0xFFEF4444),
      onError: Colors.white,
      surface: Color(0xFF0B1017),
      onSurface: Color(0xFFF1F5F9),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0B1017),
        foregroundColor: Color(0xFFF1F5F9),
        elevation: 0,
      ),
    );
  }
}
