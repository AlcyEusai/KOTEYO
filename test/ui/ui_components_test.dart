import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/core/network_status.dart';
import 'package:koteyo/core/theme/koteyo_theme.dart';
import 'package:koteyo/ui/ui.dart';

Widget host(Widget child) => MaterialApp(
  theme: buildKoteyoTheme(),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('GradientButton déclenche onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(GradientButton(label: 'Commencer', onPressed: () => taps++)),
    );

    await tester.tap(find.text('Commencer'));
    expect(taps, 1);
  });

  testWidgets('GradientButton en chargement ne réagit pas', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        GradientButton(
          label: 'Publier',
          loading: true,
          onPressed: () => taps++,
        ),
      ),
    );

    await tester.tap(find.byType(GradientButton));
    expect(taps, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('KoteyoAvatar affiche l’initiale', (tester) async {
    await tester.pumpWidget(host(const KoteyoAvatar(name: 'alex')));
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('PillTabs notifie le changement d’onglet', (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => PillTabs(
            labels: const ['Récentes', 'Groupes'],
            selectedIndex: selected,
            onChanged: (value) => setState(() => selected = value),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Groupes'));
    await tester.pump();
    expect(selected, 1);
  });

  testWidgets('UnderlineTabs notifie le changement d’onglet', (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      host(
        UnderlineTabs(
          labels: const ['Vidéo', 'Photo', 'Texte'],
          selectedIndex: 0,
          onChanged: (value) => selected = value,
        ),
      ),
    );

    await tester.tap(find.text('Texte'));
    expect(selected, 2);
  });

  testWidgets('HashtagText colore les hashtags', (tester) async {
    await tester.pumpWidget(host(const HashtagText('Vue #nature magnifique')));

    final richText = tester.widget<RichText>(find.byType(RichText).last);
    // Text.rich enveloppe notre TextSpan dans un TextSpan racine.
    final root = (richText.text as TextSpan).children!.first as TextSpan;
    final spans = root.children!.cast<TextSpan>();

    expect(spans.map((span) => span.text), ['Vue ', '#nature', ' magnifique']);
    expect(spans[1].style?.color, isNot(spans[0].style?.color));
  });

  testWidgets('TagChip supprimable', (tester) async {
    var deleted = false;
    await tester.pumpWidget(
      host(TagChip(label: 'voyage', onDeleted: () => deleted = true)),
    );

    expect(find.text('#voyage'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    expect(deleted, isTrue);
  });

  testWidgets('EmptyState affiche titre, message et action', (tester) async {
    await tester.pumpWidget(
      host(
        EmptyState(
          icon: Icons.chat_bubble_outline,
          title: 'Aucun message',
          message: 'Les conversations apparaîtront ici.',
          action: GradientButton(label: 'Action', onPressed: () {}),
        ),
      ),
    );

    expect(find.text('Aucun message'), findsOneWidget);
    expect(find.text('Les conversations apparaîtront ici.'), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);
  });

  testWidgets('NetworkStatusCard reflète l’état fourni', (tester) async {
    final status = describeNetworkStatus(
      online: false,
      syncConfigured: false,
      pendingCount: 0,
    );
    await tester.pumpWidget(host(NetworkStatusCard(status: status)));

    expect(find.text('Mode hors ligne actif'), findsOneWidget);
    expect(
      find.text('Toutes vos données sont disponibles localement.'),
      findsOneWidget,
    );
  });

  testWidgets('SettingsSwitchTile bascule la valeur', (tester) async {
    bool? changed;
    await tester.pumpWidget(
      host(
        SettingsSwitchTile(
          icon: Icons.lock_outline,
          title: 'Local uniquement',
          value: false,
          onChanged: (value) => changed = value,
        ),
      ),
    );

    await tester.tap(find.text('Local uniquement'));
    expect(changed, isTrue);
  });
}
