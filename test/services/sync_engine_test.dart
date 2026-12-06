import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/data/app_database.dart';
import 'package:koteyo/data/outbox_repository.dart';
import 'package:koteyo/data/social_repository.dart';
import 'package:koteyo/models/outbox_item.dart';
import 'package:koteyo/services/sync_engine.dart';

import '../helpers/test_database.dart';

/// Faux transport pour tester la logique du moteur. Ce n'est PAS un réseau :
/// il valide seulement la gestion de la file d'attente.
class FakeTransport implements SyncTransport {
  FakeTransport({this.ack = true, this.throwError = false});

  final bool ack;
  final bool throwError;
  int pushCalls = 0;

  @override
  bool get isConfigured => true;

  @override
  Future<SyncPushResult> push(List<OutboxItem> items) async {
    pushCalls++;
    if (throwError) throw Exception('serveur injoignable');
    if (ack) {
      return SyncPushResult(acknowledgedIds: items.map((i) => i.id).toSet());
    }
    return SyncPushResult(
      failures: {for (final item in items) item.id: 'refusé'},
    );
  }
}

void main() {
  late AppDatabase database;
  late SocialRepository repository;
  late OutboxRepository outbox;

  setUp(() async {
    database = await openMemoryDatabase();
    repository = SocialRepository(database);
    outbox = OutboxRepository(database);
    await repository.ensureLocalProfile();
  });

  tearDown(() => database.close());

  test('sans transport : rien n’est envoyé ni marqué synchronisé', () async {
    final id = await repository.createTextPost('En attente');
    final engine = SyncEngine(database);

    expect(engine.isConfigured, isFalse);

    final report = await engine.syncNow(online: true);

    expect(report.outcome, SyncOutcome.notConfigured);
    expect(report.remaining, 1);
    expect((await repository.getPosts()).single.syncStatus, 'pending');
    expect((await outbox.pending()).single.entityId, id);
  });

  test('hors ligne : le transport n’est pas appelé', () async {
    await repository.createTextPost('x');
    final transport = FakeTransport();
    final engine = SyncEngine(database, transport: transport);

    final report = await engine.syncNow(online: false);

    expect(report.outcome, SyncOutcome.offline);
    expect(transport.pushCalls, 0);
    expect(await outbox.count(), 1);
  });

  test('file vide : rien à synchroniser', () async {
    final engine = SyncEngine(database, transport: FakeTransport());
    final report = await engine.syncNow(online: true);
    expect(report.outcome, SyncOutcome.nothingToSync);
  });

  test('succès : publications marquées synchronisées, file vidée', () async {
    await repository.createTextPost('a');
    await repository.createTextPost('b');
    final engine = SyncEngine(database, transport: FakeTransport());

    final report = await engine.syncNow(online: true);

    expect(report.outcome, SyncOutcome.completed);
    expect(report.pushed, 2);
    expect(report.remaining, 0);
    expect(
      (await repository.getPosts()).every((p) => p.syncStatus == 'synced'),
      isTrue,
    );
    expect(await outbox.count(), 0);
  });

  test(
    'refus du serveur : éléments conservés avec compteur d’essais',
    () async {
      await repository.createTextPost('a');
      final engine = SyncEngine(database, transport: FakeTransport(ack: false));

      final report = await engine.syncNow(online: true);

      expect(report.outcome, SyncOutcome.failed);
      expect(report.failed, 1);
      final item = (await outbox.pending()).single;
      expect(item.attempts, 1);
      expect(item.lastError, 'refusé');
      expect((await repository.getPosts()).single.syncStatus, 'pending');
    },
  );

  test('erreur de transport : tout est conservé', () async {
    await repository.createTextPost('a');
    final engine = SyncEngine(
      database,
      transport: FakeTransport(throwError: true),
    );

    final report = await engine.syncNow(online: true);

    expect(report.outcome, SyncOutcome.failed);
    expect(report.message, contains('injoignable'));
    expect(await outbox.count(), 1);
    expect((await outbox.pending()).single.attempts, 1);
  });

  test('pendingPosts et markAsSynced (API historique)', () async {
    final id = await repository.createTextPost('a');
    final engine = SyncEngine(database);

    expect(await engine.pendingPosts(), hasLength(1));
    await engine.markAsSynced(id);
    expect(await engine.pendingPosts(), isEmpty);
  });

  test('NotConfiguredSyncTransport refuse push', () async {
    const transport = NotConfiguredSyncTransport();
    expect(transport.isConfigured, isFalse);
    expect(() => transport.push(const []), throwsStateError);
  });
}
