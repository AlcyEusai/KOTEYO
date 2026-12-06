import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/theme/koteyo_tokens.dart';
import '../core/utils/format.dart';
import '../models/post.dart';
import '../ui/ui.dart';
import '../widgets/post_grid_tile.dart';
import 'edit_profile_screen.dart';
import 'navigation.dart';

/// Profil : avatar, statistiques et publications (grille, vidéos, j'aime, favoris).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _tabIcons = [
    Icons.grid_view_outlined,
    Icons.videocam_outlined,
    Icons.favorite_border,
    Icons.bookmark_border,
  ];
  static const _tabLabels = ['Publications', 'Vidéos', 'J’aime', 'Favoris'];
  static const _emptyMessages = [
    'Vos publications apparaîtront ici.',
    'Vos vidéos apparaîtront ici.',
    'Les publications que vous aimez apparaîtront ici.',
    'Les publications que vous ajoutez aux favoris apparaîtront ici.',
  ];

  int _tab = 0;

  List<Post> _itemsFor(List<Post> mine, List<Post> all) {
    switch (_tab) {
      case 1:
        return mine.where((post) => post.isVideo).toList();
      case 2:
        return all.where((post) => post.likedByMe).toList();
      case 3:
        return all.where((post) => post.favoritedByMe).toList();
      default:
        return mine;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final profile = app.profile;

    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final mine = app.myPosts;
    final items = _itemsFor(mine, app.posts);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4, right: 8),
                        child: IconButton(
                          onPressed: widget.onOpenSettings,
                          tooltip: 'Paramètres',
                          icon: const Icon(Icons.settings_outlined),
                        ),
                      ),
                    ),
                    KoteyoAvatar(
                      name: profile.displayName,
                      imagePath: profile.avatarPath,
                      size: 92,
                      ring: true,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      profile.displayName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile.displayHandle,
                      style: const TextStyle(color: KoteyoColors.textSecondary),
                    ),
                    if (profile.bio.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(32, 10, 32, 0),
                        child: Text(
                          profile.bio,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14, height: 1.4),
                        ),
                      ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Stat(value: mine.length, label: 'Publications'),
                        _Stat(value: app.followerCount, label: 'Abonnés'),
                        _Stat(value: app.followingCount, label: 'Abonnements'),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                      child: OutlineActionButton(
                        label: 'Modifier le profil',
                        height: 44,
                        onPressed: () => pushKoteyoPage<void>(
                          context,
                          const EditProfileScreen(),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < _tabIcons.length; i++)
                          Expanded(
                            child: _IconTab(
                              icon: _tabIcons[i],
                              label: _tabLabels[i],
                              selected: i == _tab,
                              onTap: () => setState(() => _tab = i),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (items.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24, bottom: 32),
                    child: EmptyState(
                      icon: _tabIcons[_tab],
                      title: 'Aucune publication',
                      message: _emptyMessages[_tab],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(2),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 3,
                          crossAxisSpacing: 3,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => PostGridTile(
                        post: items[index],
                        onTap: () => openPostDetail(context, items[index].id),
                      ),
                      childCount: items.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Semantics(
        label: '$value $label',
        excludeSemantics: true,
        child: Column(
          children: [
            Text(
              formatCount(value),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: KoteyoColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconTab extends StatelessWidget {
  const _IconTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Icon(
                icon,
                color: selected
                    ? KoteyoColors.turquoise
                    : KoteyoColors.textSecondary,
              ),
            ),
            Container(
              height: 2,
              color: selected ? KoteyoColors.turquoise : KoteyoColors.divider,
            ),
          ],
        ),
      ),
    );
  }
}
