import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/core/app_info.dart';
import 'package:koteyo/core/sync_messages.dart';
import 'package:koteyo/services/sync_engine.dart';

void main() {
  test('appVersion est synchronisée avec pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: $appVersion'));
  });

  group('describeSyncReport', () {
    test('sans serveur : message clair, rien d’envoyé', () {
      final text = describeSyncReport(
        const SyncReport(outcome: SyncOutcome.notConfigured, remaining: 2),
      );
      expect(text, contains('Aucun serveur'));
      expect(text, contains('rien n’a été envoyé'));
    });

    test('autres issues', () {
      expect(
        describeSyncReport(const SyncReport(outcome: SyncOutcome.offline)),
        contains('hors ligne'),
      );
      expect(
        describeSyncReport(
          const SyncReport(outcome: SyncOutcome.nothingToSync),
        ),
        'Rien à synchroniser.',
      );
      expect(
        describeSyncReport(
          const SyncReport(outcome: SyncOutcome.completed, pushed: 3),
        ),
        contains('3'),
      );
      expect(
        describeSyncReport(
          const SyncReport(outcome: SyncOutcome.partial, pushed: 1, failed: 2),
        ),
        allOf(contains('1'), contains('2')),
      );
      expect(
        describeSyncReport(
          const SyncReport(outcome: SyncOutcome.failed, message: 'timeout'),
        ),
        contains('timeout'),
      );
    });
  });
}
