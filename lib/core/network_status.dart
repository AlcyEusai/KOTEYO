import 'package:flutter/material.dart';

enum NetworkMode { offline, onlineNoSync, onlineSync }

/// Description affichable de l'état réseau, sans jamais prétendre qu'une
/// synchronisation existe si aucun transport n'est configuré.
class NetworkStatusView {
  const NetworkStatusView({
    required this.mode,
    required this.title,
    required this.message,
    required this.icon,
  });

  final NetworkMode mode;
  final String title;
  final String message;
  final IconData icon;
}

NetworkStatusView describeNetworkStatus({
  required bool online,
  required bool syncConfigured,
  required int pendingCount,
}) {
  if (!online) {
    return const NetworkStatusView(
      mode: NetworkMode.offline,
      title: 'Mode hors ligne actif',
      message: 'Toutes vos données sont disponibles localement.',
      icon: Icons.cloud_off_outlined,
    );
  }

  if (!syncConfigured) {
    return const NetworkStatusView(
      mode: NetworkMode.onlineNoSync,
      title: 'Réseau détecté',
      message:
          'Aucun serveur de synchronisation n’est configuré : '
          'vos données restent sur cet appareil.',
      icon: Icons.cloud_outlined,
    );
  }

  return NetworkStatusView(
    mode: NetworkMode.onlineSync,
    title: pendingCount > 0 ? 'Synchronisation en attente' : 'À jour',
    message: pendingCount > 0
        ? '$pendingCount élément(s) à envoyer.'
        : 'Aucun élément en attente.',
    icon: Icons.cloud_done_outlined,
  );
}
