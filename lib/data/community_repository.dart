import 'package:uuid/uuid.dart';

import '../models/community.dart';
import 'app_database.dart';

/// Communautés stockées localement. Préparé pour un futur réseau : cette
/// version ne découvre ni ne partage aucune communauté.
class CommunityRepository {
  CommunityRepository(this.database);

  final AppDatabase database;
  static const _uuid = Uuid();

  Future<List<Community>> communities({bool joinedOnly = false}) async {
    final rows = await database.db.rawQuery('''
      SELECT c.*,
        (SELECT COUNT(*) FROM community_members m
          WHERE m.community_id = c.id) AS member_count
      FROM communities c
      ${joinedOnly ? 'WHERE c.is_joined = 1' : ''}
      ORDER BY c.name COLLATE NOCASE ASC
    ''');
    return rows.map(Community.fromMap).toList();
  }

  Future<Community> create({
    required String name,
    required String creatorId,
    String description = '',
  }) async {
    final title = name.trim();
    if (title.isEmpty) {
      throw ArgumentError('Le nom de la communauté est obligatoire.');
    }

    final now = DateTime.now();
    final id = _uuid.v4();

    await database.db.transaction((txn) async {
      await txn.insert('communities', {
        'id': id,
        'name': title,
        'description': description.trim(),
        'created_at': now.millisecondsSinceEpoch,
        'is_joined': 1,
      });
      await txn.insert('community_members', {
        'community_id': id,
        'user_id': creatorId,
        'joined_at': now.millisecondsSinceEpoch,
      });
    });

    return Community(
      id: id,
      name: title,
      description: description.trim(),
      createdAt: now,
      memberCount: 1,
      isJoined: true,
    );
  }

  Future<void> leave({
    required String communityId,
    required String userId,
  }) async {
    await database.db.transaction((txn) async {
      await txn.delete(
        'community_members',
        where: 'community_id = ? AND user_id = ?',
        whereArgs: [communityId, userId],
      );
      await txn.update(
        'communities',
        {'is_joined': 0},
        where: 'id = ?',
        whereArgs: [communityId],
      );
    });
  }
}
