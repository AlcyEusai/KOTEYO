import 'package:flutter/material.dart';

import '../core/network_status.dart';
import '../core/theme/koteyo_tokens.dart';

/// Carte « Mode hors ligne actif » de la maquette, alimentée par l'état réel.
class NetworkStatusCard extends StatelessWidget {
  const NetworkStatusCard({super.key, required this.status, this.onTap});

  final NetworkStatusView status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(KoteyoRadius.control);

    return Semantics(
      container: true,
      label: '${status.title}. ${status.message}',
      child: Container(
        decoration: BoxDecoration(
          color: KoteyoColors.surfaceViolet,
          borderRadius: radius,
          border: Border.all(color: KoteyoColors.violetBorder),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: KoteyoColors.pillActive,
                    ),
                    child: Icon(status.icon, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          status.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          status.message,
                          style: const TextStyle(
                            color: KoteyoColors.textOnViolet,
                            fontSize: 11.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Version compacte (pied de la barre latérale).
class NetworkStatusMini extends StatelessWidget {
  const NetworkStatusMini({super.key, required this.status});

  final NetworkStatusView status;

  @override
  Widget build(BuildContext context) {
    final color = status.mode == NetworkMode.offline
        ? KoteyoColors.violetLight
        : KoteyoColors.success;

    return Semantics(
      label: status.title,
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              status.title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: KoteyoColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
