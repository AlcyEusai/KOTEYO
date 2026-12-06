import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/theme/koteyo_tokens.dart';
import '../core/utils/format.dart';
import '../models/comment.dart';
import '../models/post.dart';
import '../ui/ui.dart';

/// Ouvre la feuille de commentaires d'une publication.
Future<void> showCommentSheet(BuildContext context, Post post) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => CommentSheet(post: post),
  );
}

class CommentSheet extends StatefulWidget {
  const CommentSheet({super.key, required this.post});

  final Post post;

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final _controller = TextEditingController();

  List<Comment>? _comments;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final app = AppScope.read(context);

    try {
      final comments = await app.loadComments(widget.post);
      if (!mounted) return;
      setState(() => _comments = comments);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _comments = const [];
        _error = 'Impossible de charger les commentaires : $error';
      });
    }
  }

  Future<void> _send() async {
    final text = _controller.text;
    if (text.trim().isEmpty || _sending) return;

    final app = AppScope.read(context);
    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final comment = await app.addComment(widget.post, text);
      if (!mounted) return;
      setState(() {
        _comments = [...?_comments, comment];
        _controller.clear();
      });
    } on ArgumentError catch (error) {
      if (!mounted) return;
      setState(() => _error = '${error.message}');
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Envoi impossible : $error');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _delete(Comment comment) async {
    final app = AppScope.read(context);

    try {
      await app.deleteComment(widget.post, comment);
      if (!mounted) return;
      setState(() {
        _comments = _comments?.where((item) => item.id != comment.id).toList();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Suppression impossible : $error');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final me = app.profile;
    final comments = _comments;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: [
                  const Text(
                    'Commentaires',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatCount(comments?.length ?? widget.post.commentCount),
                    style: const TextStyle(color: KoteyoColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Divider(),
            Flexible(
              child: comments == null
                  ? const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : comments.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'Aucun commentaire pour le moment.',
                            style: TextStyle(color: KoteyoColors.textSecondary),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          itemCount: comments.length,
                          itemBuilder: (context, index) {
                            final comment = comments[index];
                            final mine = comment.authorId == me?.id;

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  KoteyoAvatar(
                                    name: comment.authorName,
                                    imagePath: mine ? me?.avatarPath : null,
                                    size: 34,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                comment.authorName,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13.5,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              formatRelativeTime(comment.createdAt),
                                              style: const TextStyle(
                                                color: KoteyoColors.textSecondary,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        HashtagText(
                                          comment.text,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (mine)
                                    IconButton(
                                      onPressed: () => _delete(comment),
                                      tooltip: 'Supprimer le commentaire',
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 20,
                                        color: KoteyoColors.textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  _error!,
                  style: const TextStyle(color: KoteyoColors.danger, fontSize: 13),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 500,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: koteyoInputDecoration(
                        hint: 'Ajouter un commentaire…',
                      ).copyWith(counterText: ''),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    tooltip: 'Envoyer',
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
