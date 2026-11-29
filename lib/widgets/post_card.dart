import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../models/post.dart';

class PostCard extends StatefulWidget {
  const PostCard({
    super.key,
    required this.post,
  });

  final Post post;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  VideoPlayerController? _videoController;
  bool _videoError = false;

  @override
  void initState() {
    super.initState();

    if (widget.post.mediaType == 'video' && widget.post.hasMedia) {
      _initializeVideo();
    }
  }

  Future<void> _initializeVideo() async {
    try {
      final controller = VideoPlayerController.file(
        File(widget.post.mediaPath!),
      );

      await controller.initialize();
      await controller.setLooping(true);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() => _videoController = controller);
    } catch (_) {
      if (mounted) setState(() => _videoError = true);
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Widget _buildMedia() {
    if (!widget.post.hasMedia) return const SizedBox.shrink();

    if (widget.post.mediaType == 'image') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(widget.post.mediaPath!),
          width: double.infinity,
          height: 280,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const SizedBox(
            height: 160,
            child: Center(child: Text('Image indisponible')),
          ),
        ),
      );
    }

    if (_videoError) {
      return const SizedBox(
        height: 160,
        child: Center(child: Text('Vidéo indisponible')),
      );
    }

    final controller = _videoController;

    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: controller.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(controller),
            IconButton.filled(
              onPressed: () {
                setState(() {
                  controller.value.isPlaying
                      ? controller.pause()
                      : controller.play();
                });
              },
              icon: Icon(
                controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                size: 32,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(child: Icon(Icons.person)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _formatDate(post.createdAt),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.more_horiz),
              ],
            ),
            if (post.text.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(post.text, style: Theme.of(context).textTheme.bodyLarge),
            ],
            if (post.hasMedia) ...[
              const SizedBox(height: 14),
              _buildMedia(),
            ],
            const SizedBox(height: 14),
            const Divider(),
            const Row(
              children: [
                Icon(Icons.favorite_border, size: 19),
                SizedBox(width: 6),
                Text("J'aime"),
                SizedBox(width: 24),
                Icon(Icons.mode_comment_outlined, size: 19),
                SizedBox(width: 6),
                Text('Commenter'),
                SizedBox(width: 24),
                Icon(Icons.share_outlined, size: 19),
                SizedBox(width: 6),
                Text('Partager'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
