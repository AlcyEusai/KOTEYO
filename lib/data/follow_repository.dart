import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

/// Abonnements. Stockés localement et prêts pour un futur réseau : sans
/// serveur, le profil local n'a aucun autre profil à suivre.
class FollowRepository {
  FollowRepository(this.database);

  final AppDatabase database;

  Future<void> follow({
    required String followerId,
    required String followeeId,
  }) async {
    if (followerId == followeeId) {
      throw ArgumentError('Impossible de s’abonner à soi-même.');
    }

    await database.db.insert('follows', {
      'follower_id': followerId,
      'followee_id': followeeId,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> unfollow({
    required String followerId,
    required String followeeId,
  }) async {
    await database.db.delete(
      'follows',
      where: 'follower_id = ? AND followee_id = ?',
      whereArgs: [followerId, followeeId],
    );
  }

  Future<bool> isFollowing({
    required String followerId,
    required String followeeId,
  }) async {
    final rows = await database.db.query(
      'follows',
      where: 'follower_id = ? AND followee_id = ?',
      whereArgs: [followerId, followeeId],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Identifiants des profils suivis par [userId].
  Future<Set<String>> followingIds(String userId) async {
    final rows = await database.db.query(
      'follows',
      columns: ['followee_id'],
      where: 'follower_id = ?',
      whereArgs: [userId],
    );
    return rows.map((row) => row['followee_id'] as String).toSet();
  }

  Future<int> followerCount(String userId) async {
    final result = await database.db.rawQuery(
      'SELECT COUNT(*) FROM follows WHERE followee_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> followingCount(String userId) async {
    final result = await database.db.rawQuery(
      'SELECT COUNT(*) FROM follows WHERE follower_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
