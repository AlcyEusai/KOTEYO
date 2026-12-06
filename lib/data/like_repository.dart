import 'app_database.dart';

/// J'aime et favoris du profil local.
class LikeRepository {
  LikeRepository(this.database);

  final AppDatabase database;

  /// Bascule le « j'aime ». Retourne `true` si la publication est désormais aimée.
  Future<bool> toggleLike({required String postId, required String userId}) {
    return _toggle('post_likes', postId, userId);
  }

  /// Bascule le favori. Retourne `true` si la publication est désormais en favori.
  Future<bool> toggleFavorite({
    required String postId,
    required String userId,
  }) {
    return _toggle('post_favorites', postId, userId);
  }

  Future<bool> _toggle(String table, String postId, String userId) async {
    return database.db.transaction((txn) async {
      final existing = await txn.query(
        table,
        where: 'post_id = ? AND user_id = ?',
        whereArgs: [postId, userId],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        await txn.delete(
          table,
          where: 'post_id = ? AND user_id = ?',
          whereArgs: [postId, userId],
        );
        return false;
      }

      await txn.insert(table, {
        'post_id': postId,
        'user_id': userId,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });
      return true;
    });
  }
}
