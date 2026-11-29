import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class KoteyoVideoPlayer extends StatefulWidget {
  final String videoPath;

  const KoteyoVideoPlayer({
    super.key,
    required this.videoPath,
  });

  @override
  State<KoteyoVideoPlayer> createState() =>
      _KoteyoVideoPlayerState();
}

class _KoteyoVideoPlayerState
    extends State<KoteyoVideoPlayer> {
  late VideoPlayerController controller;

  @override
  void initState() {
    super.initState();

    controller = VideoPlayerController.file(
      File(widget.videoPath),
    )..initialize().then((_) {
        if (mounted) {
          setState(() {});
          controller.setLooping(true);
          controller.play();
        }
      });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          controller.value.isPlaying
              ? controller.pause()
              : controller.play();
        });
      },
      child: controller.value.isInitialized
          ? AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: VideoPlayer(controller),
            )
          : const Center(
              child: CircularProgressIndicator(),
            ),
    );
  }
}