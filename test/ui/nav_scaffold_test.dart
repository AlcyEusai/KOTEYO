import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/core/theme/koteyo_theme.dart';
import 'package:koteyo/ui/ui.dart';

const _desktopItems = [
  NavItem(
    target: NavTarget.home,
    icon: Icons.home_outlined,
    activeIcon: Icons.home,
    label: 'Accueil',
  ),
  NavItem(
    target: NavTarget.discover,
    icon: Icons.search,
    activeIcon: Icons.search,
    label: 'Découvrir',
  ),
  NavItem(
    target: NavTarget.messages,
    icon: Icons.chat_bubble_outline,
    activeIcon: Icons.chat_bubble,
    label: 'Messages',
    badge: 3,
  ),
];

const _mobileItems = [
  NavItem(
    target: NavTarget.home,
    icon: Icons.home_outlined,
    activeIcon: Icons.home,
    label: 'Accueil',
  ),
  NavItem(
    target: NavTarget.create,
    icon: Icons.add,
    activeIcon: Icons.add,
    label: 'Créer',
  ),
  NavItem(
    target: NavTarget.messages,
    icon: Icons.chat_bubble_outline,
    activeIcon: Icons.chat_bubble,
    label: 'Messages',
  ),
];

Future<void> pumpScaffold(
  WidgetTester tester, {
  required Size logicalSize,
  ValueChanged<NavTarget>? onSelect,
}) async {
  tester.view.physicalSize = logicalSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: buildKoteyoTheme(),
      home: KoteyoNavScaffold(
        desktopItems: _desktopItems,
        mobileItems: _mobileItems,
        selected: NavTarget.home,
        onSelect: onSelect ?? (_) {},
        body: const Center(child: Text('Contenu')),
      ),
    ),
  );
}

void main() {
  testWidgets('mobile (390 px) : barre basse, pas de barre latérale', (
    tester,
  ) async {
    await pumpScaffold(tester, logicalSize: const Size(390, 844));

    expect(find.byType(KoteyoBottomNav), findsOneWidget);
    expect(find.byType(KoteyoSideNav), findsNothing);
    expect(find.text('Contenu'), findsOneWidget);
  });

  testWidgets('bureau (1280 px) : barre latérale, pas de barre basse', (
    tester,
  ) async {
    await pumpScaffold(tester, logicalSize: const Size(1280, 800));

    expect(find.byType(KoteyoSideNav), findsOneWidget);
    expect(find.byType(KoteyoBottomNav), findsNothing);
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('limite à 900 px', (tester) async {
    await pumpScaffold(tester, logicalSize: const Size(899, 800));
    expect(find.byType(KoteyoBottomNav), findsOneWidget);

    await pumpScaffold(tester, logicalSize: const Size(900, 800));
    expect(find.byType(KoteyoSideNav), findsOneWidget);
  });

  testWidgets('le bouton + envoie NavTarget.create', (tester) async {
    NavTarget? tapped;
    await pumpScaffold(
      tester,
      logicalSize: const Size(390, 844),
      onSelect: (target) => tapped = target,
    );

    await tester.tap(find.byIcon(Icons.add));
    expect(tapped, NavTarget.create);
  });

  testWidgets('tablette étroite 600 px sans débordement', (tester) async {
    await pumpScaffold(tester, logicalSize: const Size(600, 900));
    expect(tester.takeException(), isNull);
  });
}
