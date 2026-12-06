import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/core/theme/koteyo_theme.dart';
import 'package:koteyo/core/theme/koteyo_tokens.dart';

void main() {
  test('le thème est sombre et utilise les couleurs de la maquette', () {
    final theme = buildKoteyoTheme();

    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, KoteyoColors.background);
    expect(theme.colorScheme.primary, KoteyoColors.violet);
    expect(theme.colorScheme.secondary, KoteyoColors.turquoise);
  });

  test('jetons issus de la maquette', () {
    expect(KoteyoColors.background, const Color(0xFF0A081A));
    expect(KoteyoColors.violet, const Color(0xFF8B3AFB));
    expect(KoteyoColors.turquoise, const Color(0xFF00D6FD));
    expect(KoteyoGradients.cta.colors.length, 3);
  });
}
