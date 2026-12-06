import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/responsive.dart';
import '../core/theme/koteyo_tokens.dart';
import '../models/post.dart';
import '../ui/ui.dart';
import '../widgets/post_card.dart';
import 'navigation.dart';
import 'video_feed_screen.dart';

/// Accueil : fil vidéo vertical sur mobile, fil de cartes sur bureau.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenDiscover});

  final VoidCallback onOpenDiscover;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (isDesktopWidth(width)) {
      return const DesktopFeed();
    }

    return VideoFeedScreen(onSearch: onOpenDiscover);
  }
}

/// Fil de cartes (bureau) avec recherche locale dans les publications.
class DesktopFeed extends StatefulWidget {
  const DesktopFeed({super.key});

  @override
  State<DesktopFeed> createState() => _DesktopFeedState();
}

class _DesktopFeedState extends State<DesktopFeed> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Post> _filter(List<Post> posts) {
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return posts;

    return posts
        .where(
          (post) =>
              post.text.toLowerCase().contains(query) ||
              post.authorName.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final posts = _filter(app.posts);

    return SafeArea(
      child: Column(
        children: [
          ScreenHeader(
            title: 'Accueil',
            actions: [
              SizedBox(
                width: 320,
                child: KoteyoSearchField(
                  controller: _search,
                  hint: 'Rechercher…',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
          Expanded(
            child: app.posts.isEmpty
                ? EmptyState(
                    icon: Icons.video_library_outlined,
                    title: 'Aucune publication',
                    message:
                        'Créez votre première vidéo, photo ou texte : '
                        'elle apparaîtra ici, même sans Internet.',
                    action: GradientButton(
                      label: 'Créer une publication',
                      expand: false,
                      icon: Icons.add,
                      onPressed: () => openPublishScreen(context),
                    ),
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        itemCount: posts.isEmpty ? 2 : posts.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _Composer(
                                name: app.profile?.displayName ?? 'KOTEYO',
                                avatarPath: app.profile?.avatarPath,
                              ),
                            );
                          }

                          if (posts.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 32),
                              child: EmptyState(
                                icon: Icons.search_off,
                                title: 'Aucun résultat',
                                message: 'Aucune publication ne correspond à votre recherche.',
                              ),
                            );
                          }

                          final post = posts[index - 1];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: PostCard(key: ValueKey(post.id), post: post),
                          );
                        },
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.name, required this.avatarPath});

  final String name;
  final String? avatarPath;

  @override
  Widget build(BuildContext context) {
    return KoteyoCard(
      onTap: () => openPublishScreen(context),
      child: Row(
        children: [
          KoteyoAvatar(name: name, imagePath: avatarPath, size: 40),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Que souhaitez-vous partager ?',
              style: TextStyle(color: KoteyoColors.textSecondary, fontSize: 15),
            ),
          ),
          const Icon(Icons.add_circle_outline, color: KoteyoColors.violetLight),
        ],
      ),
    );
  }
}
