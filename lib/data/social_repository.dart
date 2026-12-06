import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/validators.dart';
import '../models/post.dart';
import '../models/profile.dart';
import 'app_database.dart';
import 'outbox_repository.dart';

class SocialRepository {
  SocialRepository(this.database);

  final AppDatabase database;
  static const _uuid = Uuid();

  static const maxPostLength = 2000;
  static const maxBioLength = 160;
  static const visibilityEveryone = 'everyone';
  static const visibilityLocalOnly = 'local_only';

  static const _postsQuery = '''
    SELECT p.*,
      (SELECT COUNT(*) FROM post_likes l WHERE l.post_id = p.id) AS like_count,
      (SELECT COUNT(*) FROM comments c WHERE c.post_id = p.id) AS comment_count,
      EXISTS (
        SELECT 1 FROM post_likes l WHERE l.post_id = p.id AND l.user_id = ?
      ) AS liked_by_me,
      EXISTS (
        SELECT 1 FROM post_favorites f WHERE f.post_id = p.id AND f.user_id = ?
      ) AS favorited_by_me
    FROM posts p
    ORDER BY p.created_at DESC
  ''';

  Future<void> ensureLocalProfile() async {
    final existing = await getLocalProfile();
    if (existing != null) return;

    final id = _uuid.v4();

    await database.db.insert('profiles', {
      'id': id,
      'display_name': 'Utilisateur KOTEYO',
      'handle': 'local_${id.substring(0, 8)}',
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<Profile?> getLocalProfile() async {
    final rows = await database.db.query('profiles', limit: 1);

    if (rows.isEmpty) return null;

    return Profile.fromMap(rows.first);
  }

  /// Met à jour le profil local. Seuls les champs fournis sont modifiés.
  Future<Profile> updateProfile({
    String? displayName,
    String? handle,
    String? bio,
    String? avatarPath,
    bool clearAvatar = false,
  }) async {
    final current = await getLocalProfile();
    if (current == null) {
      throw StateError('Profil local introuvable.');
    }

    final values = <String, Object?>{};

    if (displayName != null) {
      final error = validateDisplayName(displayName);
      if (error != null) throw ArgumentError(error);
      values['display_name'] = displayName.trim();
    }

    if (handle != null) {
      final error = validateHandle(handle);
      if (error != null) throw ArgumentError(error);
      values['handle'] = normalizeHandle(handle);
    }

    if (bio != null) {
      if (bio.trim().length > maxBioLength) {
        throw ArgumentError(
          'La bio ne doit pas dépasser $maxBioLength caractères.',
        );
      }
      values['bio'] = bio.trim();
    }

    if (clearAvatar) {
      values['avatar_path'] = null;
    } else if (avatarPath != null) {
      values['avatar_path'] = avatarPath;
    }

    if (values.isEmpty) return current;

    try {
      await database.db.transaction((txn) async {
        await txn.update(
          'profiles',
          values,
          where: 'id = ?',
          whereArgs: [current.id],
        );

        final newName = values['display_name'];
        if (newName != null) {
          await txn.update(
            'posts',
            {'author_name': newName},
            where: 'author_id = ?',
            whereArgs: [current.id],
          );
          await txn.update(
            'comments',
            {'author_name': newName},
            where: 'author_id = ?',
            whereArgs: [current.id],
          );
        }
      });
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw ArgumentError('Ce pseudo est déjà utilisé.');
      }
      rethrow;
    }

    final updated = await getLocalProfile();
    return updated ?? current;
  }

  /// Toutes les publications, les plus récentes d'abord, avec compteurs et
  /// états « aimé » / « favori » du profil local.
  Future<List<Post>> getPosts() async {
    final profile = await getLocalProfile();
    final viewerId = profile?.id ?? '';

    final rows = await database.db.rawQuery(_postsQuery, [viewerId, viewerId]);

    return rows.map(Post.fromMap).toList();
  }

  Future<String> createTextPost(
    String text, {
    String visibility = visibilityEveryone,
  }) async {
    final content = text.trim();

    if (content.isEmpty) {
      throw ArgumentError('La publication ne peut pas être vide.');
    }

    return _createPost(
      text: content,
      mediaType: 'text',
      visibility: visibility,
    );
  }

  Future<String> createMediaPost({
    required String text,
    required String mediaPath,
    required String mediaType,
    String visibility = visibilityEveryone,
  }) async {
    if (mediaType != 'image' && mediaType != 'video') {
      throw ArgumentError('Type de média non pris en charge.');
    }

    if (mediaPath.trim().isEmpty) {
      throw ArgumentError('Le chemin du média est obligatoire.');
    }

    return _createPost(
      text: text.trim(),
      mediaType: mediaType,
      mediaPath: mediaPath,
      visibility: visibility,
    );
  }

  Future<String> _createPost({
    required String text,
    required String mediaType,
    required String visibility,
    String? mediaPath,
  }) async {
    if (visibility != visibilityEveryone && visibility != visibilityLocalOnly) {
      throw ArgumentError('Visibilité non prise en charge.');
    }

    if (text.length > maxPostLength) {
      throw ArgumentError(
        'La publication ne doit pas dépasser $maxPostLength caractères.',
      );
    }

    final profile = await getLocalProfile();

    if (profile == null) {
      throw StateError('Profil local introuvable.');
    }

    final id = _uuid.v4();
    final now = DateTime.now();
    final localOnly = visibility == visibilityLocalOnly;

    await database.db.transaction((txn) async {
      await txn.insert('posts', {
        'id': id,
        'author_id': profile.id,
        'author_name': profile.displayName,
        'text': text,
        'created_at': now.millisecondsSinceEpoch,
        'sync_status': localOnly ? 'local_only' : 'pending',
        'media_type': mediaType,
        'media_path': mediaPath,
        'visibility': visibility,
      }, conflictAlgorithm: ConflictAlgorithm.abort);

      if (!localOnly) {
        await OutboxRepository.enqueueIn(
          txn,
          entityType: 'post',
          entityId: id,
          operation: 'create',
          now: now,
        );
      }
    });

    return id;
  }

  /// Supprime une publication et tout ce qui s'y rattache. Retourne le chemin
  /// du média à effacer du disque (à la charge de l'appelant), ou `null`.
  Future<String?> deletePost(String postId) async {
    String? mediaPath;

    await database.db.transaction((txn) async {
      final rows = await txn.query(
        'posts',
        columns: ['media_path', 'sync_status'],
        where: 'id = ?',
        whereArgs: [postId],
        limit: 1,
      );

      if (rows.isEmpty) return;

      mediaPath = rows.first['media_path'] as String?;
      final wasSynced = rows.first['sync_status'] == 'synced';

      await txn.delete(
        'outbox',
        where:
            "entity_type = 'comment' AND entity_id IN "
            '(SELECT id FROM comments WHERE post_id = ?)',
        whereArgs: [postId],
      );
      await txn.delete(
        'outbox',
        where: "entity_type = 'post' AND entity_id = ?",
        whereArgs: [postId],
      );
      await txn.delete('comments', where: 'post_id = ?', whereArgs: [postId]);
      await txn.delete('post_likes', where: 'post_id = ?', whereArgs: [postId]);
      await txn.delete(
        'post_favorites',
        where: 'post_id = ?',
        whereArgs: [postId],
      );
      await txn.delete('posts', where: 'id = ?', whereArgs: [postId]);

      if (wasSynced) {
        await OutboxRepository.enqueueIn(
          txn,
          entityType: 'post',
          entityId: postId,
          operation: 'delete',
        );
      }
    });

    return mediaPath;
  }

  /// Supprime toutes les données locales (publications, interactions,
  /// messages, communautés, file de synchronisation). Le profil et les
  /// paramètres sont conservés. Retourne les chemins de médias à effacer.
  Future<List<String>> deleteAllContent() async {
    final paths = <String>[];

    await database.db.transaction((txn) async {
      final rows = await txn.query(
        'posts',
        columns: ['media_path'],
        where: 'media_path IS NOT NULL',
      );
      for (final row in rows) {
        final path = row['media_path'] as String?;
        if (path != null && path.isNotEmpty) paths.add(path);
      }

      for (final table in const [
        'outbox',
        'comments',
        'post_likes',
        'post_favorites',
        'posts',
        'messages',
        'conversations',
        'community_members',
        'communities',
        'follows',
      ]) {
        await txn.delete(table);
      }
    });

    return paths;
  }
}
