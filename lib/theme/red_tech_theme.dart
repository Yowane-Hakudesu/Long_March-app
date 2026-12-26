import 'package:flutter/material.dart';
import '../models/loji_models.dart';

class RedTechTheme {
  static const Color obsidian = Color(0xFF060405);
  static const Color surface = Color(0xFF0E090B);
  static const Color surfaceElevated = Color(0xFF170F12);
  static const Color border = Color(0xFF471A25);
  static const Color borderSoft = Color(0xFF281016);

  static const Color crimson = Color(0xFFE11D48);
  static const Color signalRed = Color(0xFFFF243D);
  static const Color warmAmber = Color(0xFFF59E0B);
  static const Color terminalGreen = Color(0xFF10B981);

  static const Color textPrimary = Color(0xFFF5ECEF);
  static const Color textSecondary = Color(0xFFB39EA4);
  static const Color textMuted = Color(0xFF6F565E);

  static Color accentForRoute(LojiRouteMode route) {
    switch (route) {
      case LojiRouteMode.quantum:
        return crimson;
      case LojiRouteMode.servant:
        return const Color(0xFFFF5C77);
      case LojiRouteMode.entity:
        return const Color(0xFFFF1832);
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
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: borderSoft, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        hintStyle: const TextStyle(color: textMuted, fontSize: 12.5, fontFamily: 'monospace'),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: borderSoft),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide(color: accent, width: 1.3),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      dividerColor: borderSoft,
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surfaceElevated,
        contentTextStyle: TextStyle(color: textPrimary, fontFamily: 'monospace', fontSize: 12),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
