import 'package:flutter/material.dart';

import '../../core/theme/koteyo_tokens.dart';
import 'nav_item.dart';

/// Barre de navigation mobile : 4 destinations + bouton « + » central.
class KoteyoBottomNav extends StatelessWidget {
  const KoteyoBottomNav({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  final List<NavItem> items;
  final NavTarget? selected;
  final ValueChanged<NavTarget> onSelect;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: KoteyoColors.backgroundDeep,
        border: Border(top: BorderSide(color: KoteyoColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (final item in items)
                Expanded(
                  child: item.target == NavTarget.create
                      ? _CreateButton(
                          item: item,
                          onTap: () => onSelect(item.target),
                        )
                      : _BottomNavButton(
                          item: item,
                          selected: item.target == selected,
                          onTap: () => onSelect(item.target),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateButton extends StatelessWidget {
  const _CreateButton({required this.item, required this.onTap});

  final NavItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Container(
            width: 46,
            height: 38,
            decoration: BoxDecoration(
              gradient: KoteyoGradients.plus,
              borderRadius: BorderRadius.circular(13),
              boxShadow: const [
                BoxShadow(color: KoteyoColors.violetGlow, blurRadius: 14),
              ],
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 26),
          ),
        ),
      ),
    );
  }
}

class _BottomNavButton extends StatelessWidget {
  const _BottomNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? KoteyoColors.violetLight
        : KoteyoColors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    selected ? item.activeIcon : item.icon,
                    size: 26,
                    color: color,
                  ),
                  if (item.badge > 0)
                    Positioned(
                      right: -10,
                      top: -5,
                      child: NavBadge(count: item.badge),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                item.label,
                style: TextStyle(
                  fontSize: 10.5,
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
