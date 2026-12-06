import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/platform/media_platform.dart';
import '../core/responsive.dart';
import '../core/theme/koteyo_tokens.dart';
import '../core/utils/format.dart';
import '../models/post.dart';
import '../ui/ui.dart';
import '../widgets/post_card.dart';
import '../widgets/post_grid_tile.dart';
import 'navigation.dart';

class TagStat {
  TagStat(this.tag);

  final String tag;
  int count = 0;
  String? imagePath;
}

/// Hashtags classés par fréquence dans les publications locales.
List<TagStat> computeTrending(List<Post> posts) {
  final stats = <String, TagStat>{};

  for (final post in posts) {
    for (final tag in extractHashtags(post.text)) {
      final stat = stats.putIfAbsent(tag, () => TagStat(tag));
      stat.count++;
      if (stat.imagePath == null && post.isImage) {
        stat.imagePath = post.mediaPath;
      }
    }
  }

  final list = stats.values.toList()
    ..sort((a, b) {
      final byCount = b.count.compareTo(a.count);
      return byCount != 0 ? byCount : a.tag.compareTo(b.tag);
    });

  return list;
}

/// Publications correspondant à une recherche (texte, auteur ou hashtag).
List<Post> searchPosts(List<Post> posts, String rawQuery) {
  final query = rawQuery.trim().toLowerCase();
  if (query.isEmpty) return posts;

  final tag = query.startsWith('#') ? query.substring(1) : null;

  return posts.where((post) {
    if (post.text.toLowerCase().contains(query)) return true;
    if (post.authorName.toLowerCase().contains(query)) return true;
    return tag != null && extractHashtags(post.text).contains(tag);
  }).toList();
}

/// Découvrir : recherche et tendances calculées sur les publications locales.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key, required this.onOpenCommunities});

  final VoidCallback onOpenCommunities;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  static const _filters = ['Tendances', 'Photos', 'Vidéos', 'Textes'];

  final TextEditingController _search = TextEditingController();
  int _filter = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Widget _centered(Widget child, {double maxWidth = 760}) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }

  Widget _postList(List<Post> posts, {String? header}) {
    return _centered(
      ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        itemCount: posts.length + (header == null ? 0 : 1),
        itemBuilder: (context, index) {
          if (header != null && index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                header,
                style: const TextStyle(color: KoteyoColors.textSecondary),
              ),
            );
          }

          final post = posts[header == null ? index : index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: PostCard(key: ValueKey(post.id), post: post),
          );
        },
      ),
    );
  }

  Widget _mediaGrid(List<Post> posts) {
    return _centered(
      GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 180,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
        ),
        itemCount: posts.length,
        itemBuilder: (context, index) => ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: PostGridTile(
            post: posts[index],
            onTap: () => openPostDetail(context, posts[index].id),
          ),
        ),
      ),
      maxWidth: 900,
    );
  }

  Widget _trendingGrid(List<TagStat> tags) {
    const gradients = [
      KoteyoGradients.brand,
      KoteyoGradients.plus,
      KoteyoGradients.logo,
      KoteyoGradients.ring,
    ];

    return _centered(
      GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.9,
        ),
        itemCount: tags.length,
        itemBuilder: (context, index) {
          final stat = tags[index];
          final path = stat.imagePath;

          return Semantics(
            button: true,
            label: 'Voir les publications #${stat.tag}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(KoteyoRadius.card),
              child: Material(
                color: KoteyoColors.surface,
                child: InkWell(
                  onTap: () => setState(() => _search.text = '#${stat.tag}'),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (path != null)
                        buildLocalImage(
                          path,
                          fit: BoxFit.cover,
                          fallback: (context) => const SizedBox.shrink(),
                        )
                      else
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: gradients[index % gradients.length],
                          ),
                        ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: KoteyoGradients.scrimBottom,
                        ),
                      ),
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '#${stat.tag}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              stat.count == 1
                                  ? '1 publication'
                                  : '${formatCount(stat.count)} publications',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      maxWidth: 900,
    );
  }

  Widget _content(List<Post> all) {
    final query = _search.text.trim();

    if (query.isNotEmpty) {
      final results = searchPosts(all, query);

      if (results.isEmpty) {
        return const EmptyState(
          icon: Icons.search_off,
          title: 'Aucun résultat',
          message: 'Aucune publication ne correspond à votre recherche.',
        );
      }

      return _postList(
        results,
        header: results.length == 1
            ? '1 résultat'
            : '${results.length} résultats',
      );
    }

    switch (_filter) {
      case 1:
        final photos = all.where((post) => post.isImage).toList();
        return photos.isEmpty
            ? const EmptyState(
                icon: Icons.photo_outlined,
                title: 'Aucune photo',
                message: 'Les photos que vous publiez apparaîtront ici.',
              )
            : _mediaGrid(photos);
      case 2:
        final videos = all.where((post) => post.isVideo).toList();
        return videos.isEmpty
            ? const EmptyState(
                icon: Icons.videocam_outlined,
                title: 'Aucune vidéo',
                message: 'Les vidéos que vous publiez apparaîtront ici.',
              )
            : _mediaGrid(videos);
      case 3:
        final texts = all.where((post) => !post.hasMedia).toList();
        return texts.isEmpty
            ? const EmptyState(
                icon: Icons.notes,
                title: 'Aucun texte',
                message: 'Les publications textuelles apparaîtront ici.',
              )
            : _postList(texts);
      default:
        final tags = computeTrending(all);
        return tags.isEmpty
            ? const EmptyState(
                icon: Icons.tag,
                title: 'Aucune tendance pour le moment',
                message:
                    'Ajoutez des #hashtags à vos publications : '
                    'les plus utilisés apparaîtront ici.',
              )
            : _trendingGrid(tags);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final mobile = !isDesktopWidth(MediaQuery.sizeOf(context).width);
    final searching = _search.text.trim().isNotEmpty;

    return SafeArea(
      child: Column(
        children: [
          const ScreenHeader(title: 'Découvrir'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: KoteyoSearchField(
              controller: _search,
              hint: 'Rechercher des publications, hashtags…',
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 12),
          if (!searching)
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filters.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) => FilterPill(
                  label: _filters[index],
                  selected: index == _filter,
                  onTap: () => setState(() => _filter = index),
                ),
              ),
            ),
          if (!searching && mobile)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: KoteyoCard(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                onTap: widget.onOpenCommunities,
                child: const SettingsTile(
                  icon: Icons.groups_outlined,
                  title: 'Communautés',
                  subtitle: 'Nécessitent un service en ligne',
                  trailing: Icon(
                    Icons.chevron_right,
                    color: KoteyoColors.textSecondary,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Expanded(child: _content(app.posts)),
        ],
      ),
    );
  }
}
