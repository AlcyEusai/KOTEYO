import 'package:flutter/material.dart';

import '../../core/theme/koteyo_tokens.dart';
import '../koteyo_logo.dart';
import 'nav_item.dart';

/// Barre latérale bureau : logo, destinations, état hors ligne en pied.
class KoteyoSideNav extends StatelessWidget {
  const KoteyoSideNav({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    this.footer,
    this.width = 232,
  });

  final List<NavItem> items;
  final NavTarget? selected;
  final ValueChanged<NavTarget> onSelect;
  final Widget? footer;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: const BoxDecoration(
        color: KoteyoColors.surface,
        border: Border(right: BorderSide(color: KoteyoColors.border)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 20, 14, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(8, 0, 8, 24),
                child: KoteyoLogo(markSize: 30, wordmarkSize: 19),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    for (final item in items)
                      _SideItem(
                        item: item,
                        selected: item.target == selected,
                        onTap: () => onSelect(item.target),
                      ),
                  ],
                ),
              ),
              if (footer != null) ...[
                const SizedBox(height: 12),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Semantics(
        button: true,
        selected: selected,
        label: item.label,
        child: Material(
          color: selected ? KoteyoColors.navActive : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    selected ? item.activeIcon : item.icon,
                    size: 21,
                    color: selected
                        ? Colors.white
                        : KoteyoColors.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected
                            ? Colors.white
                            : KoteyoColors.textSecondary,
                      ),
                    ),
                  ),
                  if (item.badge > 0) NavBadge(count: item.badge),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
