import 'package:flutter/material.dart';

/// The five colors that change between dark and light mode.
class _Palette {
  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color textPrimary;
  final Color textSecondary;

  const _Palette({
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.textPrimary,
    required this.textSecondary,
  });
}

const _darkPalette = _Palette(
  background: Color(0xFF0B0F1A),
  surface: Color(0xFF151B2B),
  surfaceHigh: Color(0xFF1E2640),
  textPrimary: Color(0xFFF2F4FA),
  textSecondary: Color(0xFF8D96B0),
);

const _lightPalette = _Palette(
  background: Color(0xFFF4F6FB),
  surface: Color(0xFFFFFFFF),
  surfaceHigh: Color(0xFFE6EBF7),
  textPrimary: Color(0xFF12162B),
  textSecondary: Color(0xFF6B7490),
);

class AppColors {
  static _Palette _current = _darkPalette;

  /// Switches every AppColors getter between the dark and light palette.
  static void setDark(bool dark) {
    _current = dark ? _darkPalette : _lightPalette;
  }

  // These change with the theme, so they are getters (not constants).
  static Color get background => _current.background;
  static Color get surface => _current.surface;
  static Color get surfaceHigh => _current.surfaceHigh;
  static Color get textPrimary => _current.textPrimary;
  static Color get textSecondary => _current.textSecondary;

  // These look fine in both themes, so they stay constants.
  static const accent = Color(0xFF5B7CFF);
  static const call = Color(0xFF2ECC71);
  static const danger = Color(0xFFFF5C6C);
}

class AppTheme {
  static ThemeData get dark => _build(isDark: true);
  static ThemeData get light => _build(isDark: false);

  static ThemeData _build({required bool isDark}) {
    final palette = isDark ? _darkPalette : _lightPalette;
    final base = isDark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);
    final scheme = isDark
        ? ColorScheme.dark(
            primary: AppColors.accent,
            surface: palette.surface,
            error: AppColors.danger,
          )
        : ColorScheme.light(
            primary: AppColors.accent,
            surface: palette.surface,
            error: AppColors.danger,
          );

    return base.copyWith(
      scaffoldBackgroundColor: palette.background,
      colorScheme: scheme,
      textTheme: base.textTheme.apply(
        bodyColor: palette.textPrimary,
        displayColor: palette.textPrimary,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        indicatorColor: AppColors.accent.withValues(alpha: 0.2),
      ),
    );
  }
}