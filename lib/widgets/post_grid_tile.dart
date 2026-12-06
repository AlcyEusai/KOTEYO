import 'package:flutter/material.dart';

import '../core/platform/media_platform.dart';
import '../core/theme/koteyo_tokens.dart';
import '../models/post.dart';

/// Vignette carrée d'une publication (grilles du profil et de « Découvrir »).
class PostGridTile extends StatelessWidget {
  const PostGridTile({super.key, required this.post, required this.onTap});

  final Post post;
  final VoidCallback onTap;

  Widget _content() {
    final path = post.mediaPath;

    if (post.isImage && path != null) {
      return buildLocalImage(
        path,
        fit: BoxFit.cover,
        fallback: (context) => _textTile(),
      );
    }

    if (post.isVideo) {
      return Container(
        decoration: const BoxDecoration(gradient: KoteyoGradients.brand),
        alignment: Alignment.center,
        child: const Icon(
          Icons.play_circle_outline,
          color: Colors.white,
          size: 38,
        ),
      );
    }

    return _textTile();
  }

  Widget _textTile() {
    return Container(
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      decoration: const BoxDecoration(gradient: KoteyoGradients.plus),
      child: Text(
        post.text,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = post.text.isEmpty ? 'Publication' : post.text;

    return Semantics(
      button: true,
      label: 'Ouvrir la publication : $label',
      child: Material(
        color: KoteyoColors.surfaceInput,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _content(),
              if (post.isVideo && !post.isImage)
                const Positioned(
                  right: 6,
                  top: 6,
                  child: Icon(Icons.videocam, size: 16, color: Colors.white70),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
