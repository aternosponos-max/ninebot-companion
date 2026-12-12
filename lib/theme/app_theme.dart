import 'package:flutter/material.dart';

enum ThemePreset {
  midnightViolet,
  neonCyan,
  bloodRed,
  matrixGreen,
  sunsetAmber,
  arcticBlue
}

class AppTheme {
  const AppTheme(this.name, this.primary, this.secondary);
  final String name;
  final Color primary;
  final Color secondary;
  ThemeData get data => ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0A0A0F),
      colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.dark,
          surface: const Color(0xFF12121A)),
      useMaterial3: true,
      fontFamily: 'Arial',
      cardTheme: CardThemeData(
          color: const Color(0xFF12121A),
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))));
}

AppTheme themeFor(ThemePreset preset) => switch (preset) {
      ThemePreset.midnightViolet =>
        const AppTheme('Midnight Violet', Color(0xFF8B5CF6), Color(0xFFC4B5FD)),
      ThemePreset.neonCyan =>
        const AppTheme('Neon Cyan', Color(0xFF06B6D4), Color(0xFF67E8F9)),
      ThemePreset.bloodRed =>
        const AppTheme('Blood Red', Color(0xFFEF4444), Color(0xFFFCA5A5)),
      ThemePreset.matrixGreen =>
        const AppTheme('Matrix Green', Color(0xFF22C55E), Color(0xFF86EFAC)),
      ThemePreset.sunsetAmber =>
        const AppTheme('Sunset Amber', Color(0xFFF59E0B), Color(0xFFFCD34D)),
      ThemePreset.arcticBlue =>
        const AppTheme('Arctic Blue', Color(0xFF3B82F6), Color(0xFF93C5FD)),
    };
