import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Palette RoboSort : fond sombre, cartes bleu clair, accent bleu.
class AppColors {
  static const bgTop = Color(0xFF2E3A44);
  static const bgBottom = Color(0xFF1B242B);
  static const bar = Color(0xFF232C33);
  static const card = Color(0xF2DDE8F1);
  static const border = Color(0xFFC9D6E2);
  static const accent = Color(0xFF4C9BD6);
  static const accentDark = Color(0xFF1D4E7A);
  static const text = Color(0xFF26323B);
  static const muted = Color(0xFF5B6B78);
  static const onDark = Color(0xFFE6EDF3);
  static const onDarkMuted = Color(0xFF9FB0BD);
}

class AppTheme {
  static ThemeData get theme {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
    ).copyWith(primary: AppColors.accent);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      // Transparent : le fond à engrenages (GearBackground) reste visible.
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bar,
        foregroundColor: AppColors.onDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          color: AppColors.onDark,
          fontSize: 20,
          fontWeight: FontWeight.w500,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.bar,
        indicatorColor: AppColors.card,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, color: AppColors.onDark),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.text
                : AppColors.onDarkMuted,
          ),
        ),
      ),
      // Card « simple » (variante sombre lisible). Pour le style clair
      // du Dashboard, utiliser AppCard.
      cardTheme: CardThemeData(
        color: const Color(0xCC2B3640),
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0x33FFFFFF)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}