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
      'display_name': 'Utilisateur OFFLINECORE',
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
    final profile = await getLocalProfile();
    if (profile == null) throw StateError('Local profile missing');

    await database.db.insert('posts', {
      'id': _uuid.v4(),
      'author_id': profile.id,
      'author_name': profile.displayName,
      'text': text,
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'sync_status': 'pending',
    }, conflictAlgorithm: ConflictAlgorithm.abort);
  }
}
