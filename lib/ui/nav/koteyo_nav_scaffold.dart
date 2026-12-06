import 'package:flutter/material.dart';

import '../../core/responsive.dart';
import '../koteyo_background.dart';
import 'koteyo_bottom_nav.dart';
import 'koteyo_side_nav.dart';
import 'nav_item.dart';

/// Structure responsive : barre latérale en bureau, barre basse en mobile.
class KoteyoNavScaffold extends StatelessWidget {
  const KoteyoNavScaffold({
    super.key,
    required this.desktopItems,
    required this.mobileItems,
    required this.selected,
    required this.onSelect,
    required this.body,
    this.sideFooter,
  });

  final List<NavItem> desktopItems;
  final List<NavItem> mobileItems;
  final NavTarget? selected;
  final ValueChanged<NavTarget> onSelect;
  final Widget body;
  final Widget? sideFooter;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (isDesktopWidth(constraints.maxWidth)) {
          return Scaffold(
            body: KoteyoBackground(
              child: Row(
                children: [
                  KoteyoSideNav(
                    items: desktopItems,
                    selected: selected,
                    onSelect: onSelect,
                    footer: sideFooter,
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: KoteyoBackground(
            child: Column(
              children: [
                Expanded(child: body),
                KoteyoBottomNav(
                  items: mobileItems,
                  selected: selected,
                  onSelect: onSelect,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
