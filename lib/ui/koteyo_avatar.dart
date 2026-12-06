import 'package:flutter/material.dart';

import '../core/platform/media_platform.dart';
import '../core/theme/koteyo_tokens.dart';

/// Avatar rond : photo locale si elle existe, sinon initiale sur dégradé.
class KoteyoAvatar extends StatelessWidget {
  const KoteyoAvatar({
    super.key,
    required this.name,
    this.imagePath,
    this.size = 40,
    this.ring = false,
  });

  final String name;
  final String? imagePath;
  final double size;

  /// Anneau en dégradé autour de l'avatar.
  final bool ring;

  Widget _initial() {
    final trimmed = name.trim();
    final letter = trimmed.isEmpty
        ? '?'
        : String.fromCharCode(trimmed.runes.first).toUpperCase();

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(gradient: KoteyoGradients.brand),
      child: Text(
        letter,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.42,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = imagePath;

    final inner = ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: (path != null && path.isNotEmpty)
            ? buildLocalImage(
                path,
                fit: BoxFit.cover,
                width: size,
                height: size,
                fallback: (context) => _initial(),
              )
            : _initial(),
      ),
    );

    final avatar = ring
        ? Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: KoteyoGradients.ring,
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: KoteyoColors.background,
              ),
              child: inner,
            ),
          )
        : inner;

    return Semantics(label: 'Avatar de $name', image: true, child: avatar);
  }
}
