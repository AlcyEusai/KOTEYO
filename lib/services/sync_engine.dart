import '../data/app_database.dart';

class SyncEngine {
  SyncEngine(this.database);

  final AppDatabase database;

  Future<List<Map<String, Object?>>> pendingPosts() async {
    return database.db.query(
      'posts',
      where: 'sync_status = ?',
      whereArgs: ['pending'],
      orderBy: 'created_at ASC',
    );
  }

  Future<void> markAsSynced(String postId) async {
    await database.db.update(
      'posts',
      {'sync_status': 'synced'},
      where: 'id = ?',
      whereArgs: [postId],
    );
  }
}
