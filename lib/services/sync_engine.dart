import 'package:sqflite/sqflite.dart';
import '../data/app_database.dart';

class SyncEngine {
  Future<List<Map<String, Object?>>> pendingPosts() async {
    final Database db = await AppDatabase.instance;

    return db.query(
      'posts',
      where: 'sync_status = ?',
      whereArgs: ['pending'],
      orderBy: 'created_at ASC',
    );
  }

  Future<void> markAsSynced(int postId) async {
    final Database db = await AppDatabase.instance;

    await db.update(
      'posts',
      {'sync_status': 'synced'},
      where: 'id = ?',
      whereArgs: [postId],
    );
  }
}