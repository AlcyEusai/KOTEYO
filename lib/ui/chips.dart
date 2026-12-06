import 'package:flutter/material.dart';

import '../core/theme/koteyo_tokens.dart';

/// Hashtag affiché en pastille (`#voyage`). Fournir [onDeleted] pour le rendre
/// supprimable.
class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.label, this.onDeleted});

  /// Hashtag sans le « # ».
  final String label;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: KoteyoColors.surfaceInput,
        borderRadius: BorderRadius.circular(KoteyoRadius.pill),
        border: Border.all(color: KoteyoColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '#$label',
            style: const TextStyle(
              color: KoteyoColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (onDeleted != null) ...[
            const SizedBox(width: 6),
            Semantics(
              button: true,
              label: 'Retirer #$label',
              child: GestureDetector(
                onTap: onDeleted,
                child: const Icon(
                  Icons.close,
                  size: 14,
                  color: KoteyoColors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Filtre en pastille (« Tendances », « Photos »…).
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(KoteyoRadius.pill);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? KoteyoColors.pillActive : KoteyoColors.surfacePill,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : KoteyoColors.textSecondary,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
