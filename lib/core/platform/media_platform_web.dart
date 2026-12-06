import 'package:flutter/widgets.dart';
import 'package:video_player/video_player.dart';

// Version Web : aucun accès au système de fichiers. Les médias choisis par
// l'utilisateur sont des URL de blob valables le temps de la session.
// Un stockage durable (IndexedDB) reste à brancher : voir docs/WEB.md.

Widget buildLocalImage(
  String path, {
  BoxFit fit = BoxFit.cover,
  double? width,
  double? height,
  WidgetBuilder? fallback,
}) {
  return Image.network(
    path,
    fit: fit,
    width: width,
    height: height,
    errorBuilder: (context, error, stackTrace) =>
        fallback?.call(context) ?? const SizedBox.shrink(),
  );
}

VideoPlayerController createLocalVideoController(String path) =>
    VideoPlayerController.networkUrl(Uri.parse(path));

Future<bool> localMediaExists(String path) async => true;

Future<String> persistMediaFile(String sourcePath) async => sourcePath;

Future<void> deleteMediaFile(String path) async {}

Future<int> mediaStorageBytes() async => 0;

Future<void> deleteAllMediaFiles() async {}
