import 'package:flutter/material.dart';

/// Bouton vertical de la colonne d'actions du fil vidéo (like, commentaire…).
class ActionRailButton extends StatelessWidget {
  const ActionRailButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.label,
    this.onTap,
    this.color = Colors.white,
    this.size = 32,
  });

  final IconData icon;
  final String semanticLabel;
  final String? label;
  final VoidCallback? onTap;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: size,
                color: color,
                shadows: const [Shadow(blurRadius: 6, color: Colors.black54)],
              ),
              if (label != null) ...[
                const SizedBox(height: 2),
                Text(
                  label!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
