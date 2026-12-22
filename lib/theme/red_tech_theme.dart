import 'package:flutter/material.dart';
import '../models/loji_models.dart';

class RedTechTheme {
  static const Color obsidian = Color(0xFF0B0A0C);
  static const Color surface = Color(0xFF130E11);
  static const Color surfaceElevated = Color(0xFF1B1317);
  static const Color border = Color(0xFF331A22);
  static const Color borderSoft = Color(0xFF241319);

  static const Color crimson = Color(0xFFE11D48);
  static const Color signalRed = Color(0xFFFF2E43);
  static const Color warmAmber = Color(0xFFF59E0B);
  static const Color terminalGreen = Color(0xFF10B981);

  static const Color textPrimary = Color(0xFFF5F0F2);
  static const Color textSecondary = Color(0xFFA8989E);
  static const Color textMuted = Color(0xFF6F5E64);

  static Color accentForRoute(LojiRouteMode route) {
    switch (route) {
      case LojiRouteMode.quantum:
        return crimson;
      case LojiRouteMode.servant:
        return const Color(0xFFFB7185);
      case LojiRouteMode.entity:
        return const Color(0xFFFF1E38);
    }
  }

  static ThemeData buildTheme(LojiRouteMode route) {
    final accent = accentForRoute(route);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: obsidian,
      colorScheme: ColorScheme.dark(
        primary: accent,
        secondary: signalRed,
        surface: surface,
        onPrimary: Colors.white,
        onSurface: textPrimary,
        outline: border,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: obsidian,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: borderSoft, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        hintStyle: const TextStyle(color: textMuted, fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderSoft),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: accent, width: 1.4),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      dividerColor: borderSoft,
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surfaceElevated,
        contentTextStyle: TextStyle(color: textPrimary),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
