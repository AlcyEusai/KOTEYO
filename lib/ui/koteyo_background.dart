import 'package:flutter/material.dart';

import '../core/theme/koteyo_tokens.dart';

/// Fond d'écran général de KOTEYO (dégradé sombre violet/bleu nuit).
class KoteyoBackground extends StatelessWidget {
  const KoteyoBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: KoteyoGradients.screen),
      child: child,
    );
  }
}

/// Page poussée par la navigation : fond KOTEYO + zone sûre.
class KoteyoPage extends StatelessWidget {
  const KoteyoPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KoteyoBackground(
        child: SafeArea(child: child),
      ),
    );
  }
}
