import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/theme/koteyo_tokens.dart';
import '../core/utils/format.dart';
import '../models/community.dart';
import '../ui/ui.dart';
import '../widgets/network_required.dart';

/// Communautés.
///
/// Préparé pour un futur réseau : la liste est lue depuis SQLite, mais cette
/// version ne découvre ni ne partage aucune communauté.
class CommunitiesScreen extends StatefulWidget {
  const CommunitiesScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<CommunitiesScreen> createState() => _CommunitiesScreenState();
}

class _CommunitiesScreenState extends State<CommunitiesScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    final items = _tab == 0
        ? app.communities.where((c) => !c.isJoined).toList()
        : app.communities.where((c) => c.isJoined).toList();

    return Column(
      children: [
        ScreenHeader(
          title: 'Communautés',
          onBack: widget.onBack,
          actions: [
            GradientButton(
              label: 'Créer',
              icon: Icons.add,
              expand: false,
              height: 38,
              onPressed: () => showNetworkRequiredDialog(
                context,
                message: 'Créer une communauté partagée nécessite un service en ligne.',
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: PillTabs(
              labels: const ['Découvrir', 'Mes communautés'],
              selectedIndex: _tab,
              onChanged: (value) => setState(() => _tab = value),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: InfoBanner(
            message:
                'Les communautés nécessitent un service en ligne. Cette version '
                'de KOTEYO ne peut ni en découvrir ni en partager.',
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? EmptyState(
                  icon: Icons.groups_outlined,
                  title: _tab == 0
                      ? 'Aucune communauté à découvrir'
                      : 'Aucune communauté rejointe',
                  message:
                      'Les communautés apparaîtront ici quand le réseau '
                      'sera disponible.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) =>
                      _CommunityTile(community: items[index]),
                ),
        ),
      ],
    );
  }
}

class _CommunityTile extends StatelessWidget {
  const _CommunityTile({required this.community});

  final Community community;

  @override
  Widget build(BuildContext context) {
    final members = community.memberCount;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: KoteyoAvatar(name: community.name, size: 46),
      title: Text(
        community.name,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        members == 1 ? '1 membre' : '${formatCount(members)} membres',
        style: const TextStyle(color: KoteyoColors.textSecondary),
      ),
      trailing: community.isJoined
          ? null
          : OutlineActionButton(
              label: 'Rejoindre',
              expand: false,
              height: 36,
              onPressed: () => showNetworkRequiredDialog(
                context,
                message:
                    'Rejoindre une communauté nécessite un service en ligne.',
              ),
            ),
    );
  }
}
