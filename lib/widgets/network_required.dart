import 'package:flutter/material.dart';

/// Explique qu'une fonction attend un service en ligne qui n'existe pas encore.
Future<void> showNetworkRequiredDialog(
  BuildContext context, {
  required String message,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Nécessite un service en ligne'),
      content: Text(
        '$message\n\nCette fonction n’est pas disponible dans cette version de '
        'KOTEYO. Vos données restent sur cet appareil et fonctionnent sans Internet.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Compris'),
        ),
      ],
    ),
  );
}
