import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/responsive.dart';
import '../ui/ui.dart';
import 'chat_screen.dart';
import 'communities_screen.dart';
import 'home_screen.dart';
import 'navigation.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'settings/settings_screen.dart';

/// Coquille de navigation : barre latérale (bureau) ou barre basse (mobile).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  NavTarget _current = NavTarget.home;

  void _select(NavTarget target) {
    if (target == NavTarget.create) {
      openPublishScreen(context);
      return;
    }
    setState(() => _current = target);
  }

  void _openSettings() {
    if (isDesktopWidth(MediaQuery.sizeOf(context).width)) {
      _select(NavTarget.settings);
    } else {
      pushKoteyoPage<void>(
        context,
        SettingsScreen(onBack: () => Navigator.of(context).pop()),
      );
    }
  }

  void _openCommunities() {
    if (isDesktopWidth(MediaQuery.sizeOf(context).width)) {
      _select(NavTarget.communities);
    } else {
      pushKoteyoPage<void>(
        context,
        CommunitiesScreen(onBack: () => Navigator.of(context).pop()),
      );
    }
  }

  Widget _body() {
    switch (_current) {
      case NavTarget.home:
        return HomeScreen(onOpenDiscover: () => _select(NavTarget.discover));
      case NavTarget.discover:
        return DiscoverScreen(onOpenCommunities: _openCommunities);
      case NavTarget.messages:
        return const MessagesScreen();
      case NavTarget.communities:
        return const SafeArea(child: CommunitiesScreen());
      case NavTarget.profile:
        return ProfileScreen(onOpenSettings: _openSettings);
      case NavTarget.settings:
        return const SafeArea(child: SettingsScreen());
      case NavTarget.create:
        return HomeScreen(onOpenDiscover: () => _select(NavTarget.discover));
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    final desktopItems = [
      const NavItem(
        target: NavTarget.home,
        icon: Icons.home_outlined,
        activeIcon: Icons.home,
        label: 'Accueil',
      ),
      const NavItem(
        target: NavTarget.discover,
        icon: Icons.explore_outlined,
        activeIcon: Icons.explore,
        label: 'Découvrir',
      ),
      const NavItem(
        target: NavTarget.create,
        icon: Icons.add_circle_outline,
        activeIcon: Icons.add_circle,
        label: 'Créer',
      ),
      NavItem(
        target: NavTarget.messages,
        icon: Icons.chat_bubble_outline,
        activeIcon: Icons.chat_bubble,
        label: 'Messages',
        badge: app.unreadMessages,
      ),
      const NavItem(
        target: NavTarget.communities,
        icon: Icons.groups_outlined,
        activeIcon: Icons.groups,
        label: 'Communautés',
      ),
      const NavItem(
        target: NavTarget.profile,
        icon: Icons.person_outline,
        activeIcon: Icons.person,
        label: 'Profil',
      ),
      const NavItem(
        target: NavTarget.settings,
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
        label: 'Paramètres',
      ),
    ];

    final mobileTargets = {
      NavTarget.home,
      NavTarget.discover,
      NavTarget.create,
      NavTarget.messages,
      NavTarget.profile,
    };
    final mobileItems = desktopItems
        .where((item) => mobileTargets.contains(item.target))
        .toList();

    return KoteyoNavScaffold(
      desktopItems: desktopItems,
      mobileItems: mobileItems,
      selected: _current,
      onSelect: _select,
      sideFooter: NetworkStatusMini(status: app.networkStatus),
      body: _body(),
    );
  }
}
