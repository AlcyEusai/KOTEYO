import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../data/social_repository.dart';
import '../services/media_service.dart';

class PublishScreen extends StatefulWidget {
  const PublishScreen({
    super.key,
    required this.repository,
  });

  final SocialRepository repository;

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _textController = TextEditingController();
  final _picker = ImagePicker();
  final _mediaService = MediaService();

  XFile? _selectedMedia;
  String? _mediaType;
  VideoPlayerController? _videoController;

  bool _publishing = false;

  Future<void> _pickMedia(String type) async {
    try {
      final XFile? file = type == 'image'
          ? await _picker.pickImage(
              source: ImageSource.gallery,
              imageQuality: 90,
            )
          : await _picker.pickVideo(
              source: ImageSource.gallery,
            );

      if (file == null || !mounted) return;

      await _videoController?.dispose();
      _videoController = null;

      if (type == 'video') {
        final controller = VideoPlayerController.file(File(file.path));
        await controller.initialize();
        await controller.setLooping(true);

        if (!mounted) {
          await controller.dispose();
          return;
        }

        setState(() {
          _selectedMedia = file;
          _mediaType = type;
          _videoController = controller;
        });
      } else {
        setState(() {
          _selectedMedia = file;
          _mediaType = type;
        });
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible de sélectionner le média : $error')),
      );
    }
  }

  Future<void> _publish() async {
    final text = _textController.text.trim();

    if (text.isEmpty && _selectedMedia == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajoute un texte, une photo ou une vidéo.')),
      );
      return;
    }

    setState(() => _publishing = true);

    try {
      if (_selectedMedia == null) {
        await widget.repository.createTextPost(text);
      } else {
        final savedPath = await _mediaService.saveMedia(
          _selectedMedia!.path,
        );

        await widget.repository.createMediaPost(
          text: text,
          mediaPath: savedPath,
          mediaType: _mediaType!,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Publication enregistrée sur cet appareil.')),
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la publication : $error')),
      );
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  Widget _mediaPreview() {
    if (_selectedMedia == null) return const SizedBox.shrink();

    if (_mediaType == 'image') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.file(
          File(_selectedMedia!.path),
          height: 260,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    }

    final controller = _videoController;

    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _removeMedia() {
    _videoController?.dispose();
    setState(() {
      _videoController = null;
      _selectedMedia = null;
      _mediaType = null;
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle publication'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _textController,
            maxLines: 5,
            maxLength: 2000,
            decoration: const InputDecoration(
              hintText: 'Que veux-tu partager ?',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _publishing ? null : () => _pickMedia('image'),
                  icon: const Icon(Icons.photo_outlined),
                  label: const Text('Photo'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _publishing ? null : () => _pickMedia('video'),
                  icon: const Icon(Icons.videocam_outlined),
                  label: const Text('Vidéo'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_selectedMedia != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    _mediaType == 'image' ? 'Aperçu de la photo' : 'Aperçu de la vidéo',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: _publishing ? null : _removeMedia,
                  tooltip: 'Retirer le média',
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            _mediaPreview(),
            const SizedBox(height: 20),
          ],
          FilledButton.icon(
            onPressed: _publishing ? null : _publish,
            icon: _publishing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
            label: Text(_publishing ? 'Publication...' : 'Publier'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Ta publication est enregistrée localement. '
            'La synchronisation avec d’autres appareils sera ajoutée ultérieurement.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
