import '../data/app_database.dart';
import '../data/outbox_repository.dart';
import '../models/outbox_item.dart';

/// Résultat d'un envoi : éléments confirmés et éléments en échec.
class SyncPushResult {
  const SyncPushResult({
    this.acknowledgedIds = const {},
    this.failures = const {},
  });

  /// Identifiants d'`outbox` confirmés par le serveur.
  final Set<String> acknowledgedIds;

  /// Identifiant d'`outbox` -> message d'erreur.
  final Map<String, String> failures;
}

/// Passerelle vers un futur serveur. Aucune implémentation réseau n'existe
/// dans cette version : [NotConfiguredSyncTransport] est utilisée.
abstract class SyncTransport {
  bool get isConfigured;

  Future<SyncPushResult> push(List<OutboxItem> items);
}

class NotConfiguredSyncTransport implements SyncTransport {
  const NotConfiguredSyncTransport();

  @override
  bool get isConfigured => false;

  @override
  Future<SyncPushResult> push(List<OutboxItem> items) async {
    throw StateError('Aucun serveur de synchronisation n’est configuré.');
  }
}

enum SyncOutcome {
  /// Aucun transport : rien n'est envoyé, rien n'est marqué « synchronisé ».
  notConfigured,
  offline,
  nothingToSync,
  completed,
  partial,
  failed,
}

class SyncReport {
  const SyncReport({
    required this.outcome,
    this.pushed = 0,
    this.failed = 0,
    this.remaining = 0,
    this.message,
  });

  final SyncOutcome outcome;
  final int pushed;
  final int failed;
  final int remaining;
  final String? message;
}

class SyncEngine {
  SyncEngine(
    this.database, {
    OutboxRepository? outbox,
    SyncTransport? transport,
  })  : outbox = outbox ?? OutboxRepository(database),
        transport = transport ?? const NotConfiguredSyncTransport();

  final AppDatabase database;
  final OutboxRepository outbox;
  final SyncTransport transport;

  bool get isConfigured => transport.isConfigured;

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

  /// Tente d'envoyer la file d'attente. N'altère aucune donnée si aucun
  /// transport n'est configuré ou si l'appareil est hors ligne.
  Future<SyncReport> syncNow({required bool online}) async {
    final total = await outbox.count();

    if (!transport.isConfigured) {
      return SyncReport(outcome: SyncOutcome.notConfigured, remaining: total);
    }

    if (!online) {
      return SyncReport(outcome: SyncOutcome.offline, remaining: total);
    }

    final items = await outbox.pending();

    if (items.isEmpty) {
      return const SyncReport(outcome: SyncOutcome.nothingToSync);
    }

    SyncPushResult result;

    try {
      result = await transport.push(items);
    } catch (error) {
      for (final item in items) {
        await outbox.recordFailure(item.id, '$error');
      }
      return SyncReport(
        outcome: SyncOutcome.failed,
        failed: items.length,
        remaining: total,
        message: '$error',
      );
    }

    var pushed = 0;
    var failed = 0;

    for (final item in items) {
      if (result.acknowledgedIds.contains(item.id)) {
        if (item.entityType == 'post' && item.operation == 'create') {
          await markAsSynced(item.entityId);
        }
        await outbox.remove(item.id);
        pushed++;
      } else {
        failed++;
        await outbox.recordFailure(
          item.id,
          result.failures[item.id] ?? 'Non confirmé par le serveur.',
        );
      }
    }

    final remaining = await outbox.count();

    final outcome = failed == 0
        ? SyncOutcome.completed
        : (pushed == 0 ? SyncOutcome.failed : SyncOutcome.partial);

    return SyncReport(
      outcome: outcome,
      pushed: pushed,
      failed: failed,
      remaining: remaining,
    );
  }
}
