import 'package:flutter/material.dart';

import '../../core/theme/koteyo_tokens.dart';

enum NavTarget {
  home,
  discover,
  create,
  messages,
  communities,
  profile,
  settings,
}

class NavItem {
  const NavItem({
    required this.target,
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badge = 0,
  });

  final NavTarget target;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;
}

/// Pastille rouge de notification (compteur).
class NavBadge extends StatelessWidget {
  const NavBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: KoteyoColors.badge,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
