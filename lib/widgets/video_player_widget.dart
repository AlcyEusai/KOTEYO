import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../core/theme/koteyo_tokens.dart';
import '../services/video_service.dart';

/// Lecteur vidéo de KOTEYO.
///
/// Le widget possède son contrôleur et le libère dès qu'il quitte l'écran :
/// dans un fil, seules les vidéos affichées (ou voisines) consomment de la
/// mémoire.
///
/// - [cover] : remplit tout l'espace (fil vertical) ; sinon respecte le ratio.
/// - [lazy] : n'initialise la vidéo qu'au premier appui (listes de cartes).
/// - [active] : seule la vidéo active joue ; les autres sont en pause.
class KoteyoVideoPlayer extends StatefulWidget {
  const KoteyoVideoPlayer({
    super.key,
    required this.videoPath,
    this.active = true,
    this.autoplay = true,
    this.muted = false,
    this.cover = false,
    this.lazy = false,
    this.borderRadius,
  });

  final String videoPath;
  final bool active;
  final bool autoplay;
  final bool muted;
  final bool cover;
  final bool lazy;
  final BorderRadius? borderRadius;

  @override
  State<KoteyoVideoPlayer> createState() => _KoteyoVideoPlayerState();
}

class _KoteyoVideoPlayerState extends State<KoteyoVideoPlayer> {
  final Object _owner = Object();

  VideoPlayerController? _controller;
  bool _initializing = false;
  bool _error = false;
  bool _userStarted = false;
  bool _userPaused = false;

  bool get _shouldLoad => !widget.lazy || _userStarted;

  bool get _wantsPlay =>
      widget.active && !_userPaused && (widget.autoplay || _userStarted);

  @override
  void initState() {
    super.initState();
    VideoPlaybackCoordinator.instance.current.addListener(
      _onCoordinatorChanged,
    );
    if (_shouldLoad) {
      _initialize();
    }
  }

  void _onCoordinatorChanged() {
    final current = VideoPlaybackCoordinator.instance.current.value;
    if (!identical(current, _owner)) {
      _controller?.pause();
    }
  }

  Future<void> _initialize() async {
    if (_initializing || _controller != null) return;
    _initializing = true;

    final controller = const VideoService().createController(widget.videoPath);

    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(widget.muted ? 0 : 1);
    } catch (_) {
      _initializing = false;
      await controller.dispose();
      if (mounted) setState(() => _error = true);
      return;
    }

    _initializing = false;

    if (!mounted) {
      await controller.dispose();
      return;
    }

    setState(() => _controller = controller);
    _applyPlayState();
  }

  void _applyPlayState() {
    final controller = _controller;
    if (controller == null) return;

    if (_wantsPlay) {
      VideoPlaybackCoordinator.instance.claim(_owner);
      controller.play();
    } else {
      controller.pause();
    }
  }

  void _onTap() {
    final controller = _controller;

    if (controller == null) {
      if (_error) return;
      setState(() {
        _userStarted = true;
        _userPaused = false;
      });
      _initialize();
      return;
    }

    if (controller.value.isPlaying) {
      _userPaused = true;
      controller.pause();
    } else {
      _userPaused = false;
      _userStarted = true;
      VideoPlaybackCoordinator.instance.claim(_owner);
      controller.play();
    }
  }

  @override
  void didUpdateWidget(covariant KoteyoVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.videoPath != widget.videoPath) {
      final previous = _controller;
      _controller = null;
      _error = false;
      previous?.dispose();
      if (_shouldLoad) _initialize();
      return;
    }

    if (oldWidget.muted != widget.muted) {
      _controller?.setVolume(widget.muted ? 0 : 1);
    }

    if (oldWidget.active != widget.active) {
      if (widget.active && _controller == null && _shouldLoad) {
        _initialize();
      }
      _applyPlayState();
    }
  }

  @override
  void dispose() {
    VideoPlaybackCoordinator.instance.current.removeListener(
      _onCoordinatorChanged,
    );
    VideoPlaybackCoordinator.instance.release(_owner);
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  Widget _frame(Widget child) {
    final radius = widget.borderRadius;
    if (radius == null) return child;
    return ClipRRect(borderRadius: radius, child: child);
  }

  Widget _message(String text) {
    return Container(
      color: KoteyoColors.surfaceInput,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: KoteyoColors.textSecondary),
      ),
    );
  }

  Widget _playBadge() {
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0x99000000),
      ),
      child: const Icon(
        Icons.play_arrow_rounded,
        color: Colors.white,
        size: 40,
      ),
    );
  }

  Widget _placeholder() {
    final Widget content;

    if (_error) {
      content = _message('Vidéo indisponible');
    } else if (widget.lazy && !_userStarted) {
      content = Semantics(
        button: true,
        label: 'Lire la vidéo',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _onTap,
          child: Container(
            color: KoteyoColors.surfaceInput,
            alignment: Alignment.center,
            child: _playBadge(),
          ),
        ),
      );
    } else {
      content = Container(
        color: KoteyoColors.surfaceInput,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(),
      );
    }

    if (widget.cover) {
      return SizedBox.expand(child: content);
    }

    return _frame(AspectRatio(aspectRatio: 16 / 9, child: content));
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    if (controller == null) {
      return _placeholder();
    }

    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        final size = value.size;
        final video = VideoPlayer(controller);

        final Widget surface;
        if (widget.cover) {
          surface = (size.width > 0 && size.height > 0)
              ? SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: size.width,
                      height: size.height,
                      child: video,
                    ),
                  ),
                )
              : SizedBox.expand(child: video);
        } else {
          surface = AspectRatio(aspectRatio: value.aspectRatio, child: video);
        }

        return _frame(
          Semantics(
            button: true,
            label: value.isPlaying
                ? 'Mettre la vidéo en pause'
                : 'Lire la vidéo',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _onTap,
              child: Stack(
                alignment: Alignment.center,
                fit: widget.cover ? StackFit.expand : StackFit.loose,
                children: [surface, if (!value.isPlaying) _playBadge()],
              ),
            ),
          ),
        );
      },
    );
  }
}
