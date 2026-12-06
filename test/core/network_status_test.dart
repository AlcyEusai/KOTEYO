import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/core/network_status.dart';

void main() {
  test('hors ligne : message local', () {
    final status = describeNetworkStatus(
      online: false,
      syncConfigured: false,
      pendingCount: 3,
    );
    expect(status.mode, NetworkMode.offline);
    expect(status.title, 'Mode hors ligne actif');
  });

  test('réseau sans transport : ne prétend jamais synchroniser', () {
    final status = describeNetworkStatus(
      online: true,
      syncConfigured: false,
      pendingCount: 2,
    );
    expect(status.mode, NetworkMode.onlineNoSync);
    expect(status.message, contains('Aucun serveur'));
    expect(status.title.toLowerCase(), isNot(contains('synchronis')));
  });

  test('transport configuré : décrit les éléments en attente', () {
    final pending = describeNetworkStatus(
      online: true,
      syncConfigured: true,
      pendingCount: 4,
    );
    expect(pending.mode, NetworkMode.onlineSync);
    expect(pending.message, contains('4'));

    final done = describeNetworkStatus(
      online: true,
      syncConfigured: true,
      pendingCount: 0,
    );
    expect(done.title, 'À jour');
  });
}
