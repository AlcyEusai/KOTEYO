import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/platform/media_platform.dart';
import '../core/theme/koteyo_tokens.dart';
import '../core/utils/format.dart';
import '../models/post.dart';
import '../ui/ui.dart';
import 'comment_sheet.dart';
import 'post_card.dart';
import 'video_player_widget.dart';

/// Une page du fil vertical : média plein écran, infos de l'auteur et colonne
/// d'actions (j'aime, commentaires, copier, favori).
class FeedPostPage extends StatelessWidget {
  const FeedPostPage({super.key, required this.post, required this.active});

  final Post post;

  /// Seule la page active lit sa vidéo.
  final bool active;

  Widget _background(BuildContext context, bool autoplay, bool muted) {
    final path = post.mediaPath;

    if (post.isVideo && path != null) {
      return KoteyoVideoPlayer(
        videoPath: path,
        active: active,
        autoplay: autoplay,
        muted: muted,
        cover: true,
      );
    }

    if (post.isImage && path != null) {
      return SizedBox.expand(
        child: buildLocalImage(
          path,
          fit: BoxFit.cover,
          fallback: (context) => const ColoredBox(color: KoteyoColors.surface),
        ),
      );
    }

    // Publication texte : fond en dégradé, texte centré.
    return Container(
      decoration: const BoxDecoration(gradient: KoteyoGradients.screen),
      alignment: Alignment.center,
      padding: const EdgeInsets.fromLTRB(32, 96, 96, 120),
      child: HashtagText(
        post.text,
        maxLines: 10,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final isMine = post.authorId == app.profile?.id;
    final authorLabel = isMine
        ? (app.profile?.displayHandle ?? post.authorName)
        : post.authorName;
    final showCaption = post.hasMedia && post.text.isNotEmpty;

    return Stack(
      fit: StackFit.expand,
      children: [
        _background(
          context,
          app.settings.autoplayVideos,
          app.settings.muteVideos,
        ),
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 280,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: KoteyoGradients.scrimBottom),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 88,
          bottom: 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      authorLabel,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
                      ),
                    ),
                  ),
                  if (post.isLocalOnly) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.lock_outline,
                      size: 15,
                      color: Colors.white70,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                formatRelativeTime(post.createdAt),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                ),
              ),
              if (showCaption) ...[
                const SizedBox(height: 8),
                HashtagText(
                  post.text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    height: 1.35,
                    shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned(
          right: 8,
          bottom: 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              KoteyoAvatar(
                name: post.authorName,
                imagePath: isMine ? app.profile?.avatarPath : null,
                size: 46,
                ring: true,
              ),
              const SizedBox(height: 12),
              ActionRailButton(
                icon: post.likedByMe ? Icons.favorite : Icons.favorite_border,
                color: post.likedByMe ? KoteyoColors.like : Colors.white,
                label: formatCount(post.likeCount),
                semanticLabel: post.likedByMe ? 'Retirer le j’aime' : 'J’aime',
                onTap: () => app.toggleLike(post),
              ),
              ActionRailButton(
                icon: Icons.chat_bubble_outline,
                label: formatCount(post.commentCount),
                semanticLabel: 'Commentaires',
                onTap: () => showCommentSheet(context, post),
              ),
              ActionRailButton(
                icon: post.favoritedByMe
                    ? Icons.bookmark
                    : Icons.bookmark_border,
                color: post.favoritedByMe
                    ? KoteyoColors.turquoise
                    : Colors.white,
                semanticLabel: post.favoritedByMe
                    ? 'Retirer des favoris'
                    : 'Ajouter aux favoris',
                onTap: () => app.toggleFavorite(post),
              ),
              ActionRailButton(
                icon: Icons.content_copy_outlined,
                size: 26,
                semanticLabel: 'Copier le texte',
                onTap: () => copyPostText(context, post),
              ),
              if (isMine)
                ActionRailButton(
                  icon: Icons.delete_outline,
                  size: 26,
                  semanticLabel: 'Supprimer la publication',
                  onTap: () => confirmDeletePost(context, post),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
