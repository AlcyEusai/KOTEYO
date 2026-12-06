import 'package:sqflite/sqflite.dart';

import '../models/outbox_item.dart';
import 'app_database.dart';

/// File d'attente locale des éléments à envoyer lors d'une future
/// synchronisation. Elle ne synchronise rien par elle-même.
class OutboxRepository {
  OutboxRepository(this.database);

  final AppDatabase database;

  /// Ajoute un élément dans la file, avec l'exécuteur fourni (transaction
  /// comprise) pour rester atomique avec l'écriture de l'entité.
  static Future<void> enqueueIn(
    DatabaseExecutor executor, {
    required String entityType,
    required String entityId,
    required String operation,
    DateTime? now,
  }) async {
    await executor.insert(
      'outbox',
      {
        'id': '$entityType:$entityId:$operation',
        'entity_type': entityType,
        'entity_id': entityId,
        'operation': operation,
        'created_at': (now ?? DateTime.now()).millisecondsSinceEpoch,
        'attempts': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<OutboxItem>> pending({int limit = 100}) async {
    final rows = await database.db.query(
      'outbox',
      orderBy: 'created_at ASC',
      limit: limit,
    );
    return rows.map(OutboxItem.fromMap).toList();
  }

  Future<int> count() async {
    final result = await database.db.rawQuery('SELECT COUNT(*) AS c FROM outbox');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> remove(String id) async {
    await database.db.delete('outbox', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> recordFailure(String id, String message) async {
    await database.db.rawUpdate(
      'UPDATE outbox SET attempts = attempts + 1, last_error = ? WHERE id = ?',
      [message, id],
    );
  }

  Future<void> clear() async {
    await database.db.delete('outbox');
  }
}
