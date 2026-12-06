import 'package:flutter/material.dart';

import '../core/theme/koteyo_tokens.dart';

/// Panneau sombre aux coins arrondis (cartes, listes, formulaires).
class KoteyoCard extends StatelessWidget {
  const KoteyoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(KoteyoSpacing.lg),
    this.margin,
    this.onTap,
    this.glow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  /// Bordure violette lumineuse, comme les panneaux de la maquette.
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(KoteyoRadius.card);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: KoteyoColors.surface,
        borderRadius: radius,
        border: Border.all(
          color: glow ? KoteyoColors.violetBorder : KoteyoColors.border,
        ),
        boxShadow: glow
            ? const [BoxShadow(color: KoteyoColors.violetGlow, blurRadius: 24)]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
