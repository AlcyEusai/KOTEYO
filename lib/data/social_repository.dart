import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../models/post.dart';
import '../models/profile.dart';
import 'app_database.dart';

class SocialRepository {
  SocialRepository(this.database);

  final AppDatabase database;
  static const _uuid = Uuid();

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

  Future<List<Post>> getPosts() async {
    final rows = await database.db.query('posts', orderBy: 'created_at DESC');

    return rows.map(Post.fromMap).toList();
  }

  Future<void> createTextPost(String text) async {
    final content = text.trim();

    if (content.isEmpty) {
      throw ArgumentError('La publication ne peut pas être vide.');
    }

    await _createPost(text: content, mediaType: 'text');
  }

  Future<void> createMediaPost({
    required String text,
    required String mediaPath,
    required String mediaType,
  }) async {
    if (mediaType != 'image' && mediaType != 'video') {
      throw ArgumentError('Type de média non pris en charge.');
    }

    if (mediaPath.trim().isEmpty) {
      throw ArgumentError('Le chemin du média est obligatoire.');
    }

    if (text.trim().isEmpty && mediaPath.trim().isEmpty) {
      throw ArgumentError('La publication ne peut pas être vide.');
    }

    await _createPost(
      text: text.trim(),
      mediaType: mediaType,
      mediaPath: mediaPath,
    );
  }

  Future<void> _createPost({
    required String text,
    required String mediaType,
    String? mediaPath,
  }) async {
    final profile = await getLocalProfile();

    if (profile == null) {
      throw StateError('Profil local introuvable.');
    }

    await database.db.insert('posts', {
      'id': _uuid.v4(),
      'author_id': profile.id,
      'author_name': profile.displayName,
      'text': text,
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'sync_status': 'pending',
      'media_type': mediaType,
      'media_path': mediaPath,
    }, conflictAlgorithm: ConflictAlgorithm.abort);
  }
}
