import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/app_scope.dart';
import '../core/platform/media_platform.dart';
import '../core/theme/koteyo_tokens.dart';
import '../core/utils/format.dart';
import '../models/post.dart';
import '../ui/ui.dart';
import 'comment_sheet.dart';
import 'video_player_widget.dart';

enum _PostMenuAction { copy, delete }

/// Carte de publication reliée à l'état global (like, commentaires, favoris,
/// copie, suppression).
class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final isMine = post.authorId == app.profile?.id;

    return PostCardView(
      post: post,
      authorAvatarPath: isMine ? app.profile?.avatarPath : null,
      muteVideos: app.settings.muteVideos,
      onLike: () => app.toggleLike(post),
      onFavorite: () => app.toggleFavorite(post),
      onComment: () => showCommentSheet(context, post),
      onCopy: () => copyPostText(context, post),
      onDelete: isMine ? () => confirmDeletePost(context, post) : null,
    );
  }
}

/// Copie le texte de la publication dans le presse-papiers.
Future<void> copyPostText(BuildContext context, Post post) async {
  final messenger = ScaffoldMessenger.of(context);
  final text = post.text.trim();

  if (text.isEmpty) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Cette publication n’a pas de texte à copier.'),
      ),
    );
    return;
  }

  await Clipboard.setData(ClipboardData(text: text));
  messenger.showSnackBar(const SnackBar(content: Text('Texte copié.')));
}

/// Demande confirmation puis supprime la publication (et son média).
Future<void> confirmDeletePost(BuildContext context, Post post) async {
  final app = AppScope.read(context);
  final messenger = ScaffoldMessenger.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Supprimer la publication ?'),
      content: const Text(
        'La publication, ses commentaires et son média seront supprimés de '
        'cet appareil. Cette action est définitive.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text(
            'Supprimer',
            style: TextStyle(color: KoteyoColors.danger),
          ),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  try {
    await app.deletePost(post);
    messenger.showSnackBar(
      const SnackBar(content: Text('Publication supprimée.')),
    );
  } catch (error) {
    messenger.showSnackBar(
      SnackBar(content: Text('Suppression impossible : $error')),
    );
  }
}

/// Carte de publication « pure » : aucune dépendance à l'état global.
class PostCardView extends StatelessWidget {
  const PostCardView({
    super.key,
    required this.post,
    required this.onLike,
    required this.onFavorite,
    required this.onComment,
    required this.onCopy,
    this.onDelete,
    this.authorAvatarPath,
    this.muteVideos = false,
    this.now,
  });

  final Post post;
  final String? authorAvatarPath;
  final bool muteVideos;
  final VoidCallback onLike;
  final VoidCallback onFavorite;
  final VoidCallback onComment;
  final VoidCallback onCopy;
  final VoidCallback? onDelete;

  /// Date de référence pour l'affichage relatif (tests).
  final DateTime? now;

  Widget _media() {
    final path = post.mediaPath;
    if (path == null || path.isEmpty) return const SizedBox.shrink();

    final radius = BorderRadius.circular(KoteyoRadius.control);

    if (post.mediaType == 'image') {
      return ClipRRect(
        borderRadius: radius,
        child: buildLocalImage(
          path,
          width: double.infinity,
          height: 320,
          fit: BoxFit.cover,
          fallback: (context) => const SizedBox(
            height: 160,
            child: Center(child: Text('Image indisponible')),
          ),
        ),
      );
    }

    return KoteyoVideoPlayer(
      videoPath: path,
      lazy: true,
      autoplay: false,
      muted: muteVideos,
      borderRadius: radius,
    );
  }

  @override
  Widget build(BuildContext context) {
    return KoteyoCard(
      padding: const EdgeInsets.all(KoteyoSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              KoteyoAvatar(
                name: post.authorName,
                imagePath: authorAvatarPath,
                size: 40,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.authorName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          formatRelativeTime(post.createdAt, now: now),
                          style: const TextStyle(
                            color: KoteyoColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _SyncBadge(post: post),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_PostMenuAction>(
                tooltip: 'Plus d’options',
                icon: const Icon(
                  Icons.more_horiz,
                  color: KoteyoColors.textSecondary,
                ),
                onSelected: (action) {
                  switch (action) {
                    case _PostMenuAction.copy:
                      onCopy();
                    case _PostMenuAction.delete:
                      onDelete?.call();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: _PostMenuAction.copy,
                    child: Text('Copier le texte'),
                  ),
                  if (onDelete != null)
                    const PopupMenuItem(
                      value: _PostMenuAction.delete,
                      child: Text(
                        'Supprimer',
                        style: TextStyle(color: KoteyoColors.danger),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (post.text.isNotEmpty) ...[
            const SizedBox(height: 12),
            HashtagText(
              post.text,
              style: const TextStyle(fontSize: 15.5, height: 1.4),
            ),
          ],
          if (post.hasMedia) ...[const SizedBox(height: 12), _media()],
          const SizedBox(height: 12),
          Row(
            children: [
              PostActionButton(
                icon: post.likedByMe ? Icons.favorite : Icons.favorite_border,
                color: post.likedByMe
                    ? KoteyoColors.like
                    : KoteyoColors.textSecondary,
                label: formatCount(post.likeCount),
                semanticLabel: post.likedByMe ? 'Retirer le j’aime' : 'J’aime',
                onTap: onLike,
              ),
              const SizedBox(width: 18),
              PostActionButton(
                icon: Icons.chat_bubble_outline,
                label: formatCount(post.commentCount),
                semanticLabel: 'Commentaires',
                onTap: onComment,
              ),
              const SizedBox(width: 18),
              PostActionButton(
                icon: Icons.content_copy_outlined,
                semanticLabel: 'Copier le texte',
                onTap: onCopy,
              ),
              const Spacer(),
              PostActionButton(
                icon: post.favoritedByMe
                    ? Icons.bookmark
                    : Icons.bookmark_border,
                color: post.favoritedByMe
                    ? KoteyoColors.turquoise
                    : KoteyoColors.textSecondary,
                semanticLabel: post.favoritedByMe
                    ? 'Retirer des favoris'
                    : 'Ajouter aux favoris',
                onTap: onFavorite,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PostActionButton extends StatelessWidget {
  const PostActionButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.label,
    this.color = KoteyoColors.textSecondary,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;
  final String? label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KoteyoRadius.control),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color),
              if (label != null) ...[
                const SizedBox(width: 6),
                Text(
                  label!,
                  style: const TextStyle(
                    color: KoteyoColors.textSecondary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// État de synchronisation de la publication (sans rien promettre de plus).
class _SyncBadge extends StatelessWidget {
  const _SyncBadge({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final String label;

    switch (post.syncStatus) {
      case 'synced':
        icon = Icons.cloud_done_outlined;
        label = 'Synchronisé';
      case 'local_only':
        icon = Icons.lock_outline;
        label = 'Local';
      default:
        icon = Icons.schedule;
        label = 'En attente';
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: KoteyoColors.textMuted),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(color: KoteyoColors.textMuted, fontSize: 11.5),
        ),
      ],
    );
  }
}
