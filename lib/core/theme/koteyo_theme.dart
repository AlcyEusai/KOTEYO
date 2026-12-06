import 'package:flutter/material.dart';

import 'koteyo_tokens.dart';

/// Thème sombre officiel de KOTEYO (violet électrique et turquoise).
ThemeData buildKoteyoTheme() {
  const scheme = ColorScheme.dark(
    primary: KoteyoColors.violet,
    onPrimary: Colors.white,
    secondary: KoteyoColors.turquoise,
    onSecondary: KoteyoColors.backgroundDeep,
    tertiary: KoteyoColors.magenta,
    surface: KoteyoColors.surface,
    onSurface: KoteyoColors.textPrimary,
    onSurfaceVariant: KoteyoColors.textSecondary,
    surfaceContainerLowest: KoteyoColors.backgroundDeep,
    surfaceContainerLow: KoteyoColors.surface,
    surfaceContainer: KoteyoColors.surface,
    surfaceContainerHigh: KoteyoColors.surfaceInput,
    surfaceContainerHighest: KoteyoColors.surfaceSelected,
    error: KoteyoColors.danger,
    onError: Colors.white,
    outline: KoteyoColors.borderStrong,
    outlineVariant: KoteyoColors.border,
  );

  final base = ThemeData(
    brightness: Brightness.dark,
    colorScheme: scheme,
  );

  return base.copyWith(
    scaffoldBackgroundColor: KoteyoColors.background,
    canvasColor: KoteyoColors.background,
    textTheme: base.textTheme.apply(
      bodyColor: KoteyoColors.textPrimary,
      displayColor: KoteyoColors.textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: KoteyoColors.textPrimary,
    ),
    cardTheme: const CardThemeData(
      color: KoteyoColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(KoteyoRadius.card)),
        side: BorderSide(color: KoteyoColors.border),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: KoteyoColors.divider,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: KoteyoColors.surfaceSelected,
      contentTextStyle: TextStyle(color: KoteyoColors.textPrimary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(KoteyoRadius.control)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith<Color?>(
        (states) => states.contains(WidgetState.selected)
            ? Colors.white
            : KoteyoColors.textSecondary,
      ),
      trackColor: WidgetStateProperty.resolveWith<Color?>(
        (states) => states.contains(WidgetState.selected)
            ? KoteyoColors.switchOn
            : KoteyoColors.surfaceInput,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith<Color?>(
        (states) => states.contains(WidgetState.selected)
            ? Colors.transparent
            : KoteyoColors.borderStrong,
      ),
    ),
  );
}
