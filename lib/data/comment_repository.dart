import 'package:uuid/uuid.dart';

import '../models/comment.dart';
import 'app_database.dart';

class CommentRepository {
  CommentRepository(this.database);

  final AppDatabase database;
  static const _uuid = Uuid();

  static const maxLength = 500;

  Future<List<Comment>> listForPost(String postId) async {
    final rows = await database.db.query(
      'comments',
      where: 'post_id = ?',
      whereArgs: [postId],
      orderBy: 'created_at ASC',
    );
    return rows.map(Comment.fromMap).toList();
  }

  Future<Comment> add({
    required String postId,
    required String authorId,
    required String authorName,
    required String text,
  }) async {
    final content = text.trim();

    if (content.isEmpty) {
      throw ArgumentError('Le commentaire ne peut pas être vide.');
    }
    if (content.length > maxLength) {
      throw ArgumentError(
        'Le commentaire ne doit pas dépasser $maxLength caractères.',
      );
    }

    final comment = Comment(
      id: _uuid.v4(),
      postId: postId,
      authorId: authorId,
      authorName: authorName,
      text: content,
      createdAt: DateTime.now(),
    );

    await database.db.insert('comments', {
      'id': comment.id,
      'post_id': comment.postId,
      'author_id': comment.authorId,
      'author_name': comment.authorName,
      'text': comment.text,
      'created_at': comment.createdAt.millisecondsSinceEpoch,
      'sync_status': comment.syncStatus,
    });

    return comment;
  }

  /// Supprime un commentaire, uniquement s'il appartient à [authorId].
  Future<bool> delete({
    required String commentId,
    required String authorId,
  }) async {
    final count = await database.db.delete(
      'comments',
      where: 'id = ? AND author_id = ?',
      whereArgs: [commentId, authorId],
    );
    return count > 0;
  }
}
