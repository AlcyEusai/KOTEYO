import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

import '../core/platform/media_platform.dart';

/// Création des contrôleurs vidéo selon la plateforme (fichier local ou, sur le
/// Web, URL de blob).
class VideoService {
  const VideoService();

  VideoPlayerController createController(String path) =>
      createLocalVideoController(path);
}

/// Garantit qu'une seule vidéo est lue à la fois dans les listes : quand un
/// lecteur démarre, les autres se mettent en pause.
class VideoPlaybackCoordinator {
  VideoPlaybackCoordinator._();

  static final VideoPlaybackCoordinator instance = VideoPlaybackCoordinator._();

  final ValueNotifier<Object?> current = ValueNotifier<Object?>(null);

  void claim(Object owner) => current.value = owner;

  void release(Object owner) {
    if (identical(current.value, owner)) current.value = null;
  }
}
