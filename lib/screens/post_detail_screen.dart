import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../models/post.dart';
import '../ui/ui.dart';
import '../widgets/post_card.dart';

/// Détail d'une publication (ouverte depuis une grille).
class PostDetailScreen extends StatelessWidget {
  const PostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    Post? post;
    for (final item in app.posts) {
      if (item.id == postId) {
        post = item;
        break;
      }
    }

    return Column(
      children: [
        ScreenHeader(
          title: 'Publication',
          onBack: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: post == null
              ? const EmptyState(
                  icon: Icons.delete_outline,
                  title: 'Publication introuvable',
                  message: 'Cette publication a été supprimée.',
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: PostCard(post: post),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
