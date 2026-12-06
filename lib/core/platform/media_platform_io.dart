import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:video_player/video_player.dart';

const _uuid = Uuid();

Future<Directory> _mediaDirectory() async {
  final base = await getApplicationSupportDirectory();
  return Directory(p.join(base.path, 'media'));
}

/// Affiche une image stockée localement.
Widget buildLocalImage(
  String path, {
  BoxFit fit = BoxFit.cover,
  double? width,
  double? height,
  WidgetBuilder? fallback,
}) {
  return Image.file(
    File(path),
    fit: fit,
    width: width,
    height: height,
    errorBuilder: (context, error, stackTrace) =>
        fallback?.call(context) ?? const SizedBox.shrink(),
  );
}

VideoPlayerController createLocalVideoController(String path) =>
    VideoPlayerController.file(File(path));

Future<bool> localMediaExists(String path) => File(path).exists();

/// Copie le média choisi dans le dossier de l'application et retourne le
/// chemin de la copie.
Future<String> persistMediaFile(String sourcePath) async {
  final source = File(sourcePath);

  if (!await source.exists()) {
    throw FileSystemException('Fichier multimédia introuvable', sourcePath);
  }

  final directory = await _mediaDirectory();
  if (!await directory.exists()) {
    await directory.create(recursive: true);
  }

  final filename = '${_uuid.v4()}${p.extension(sourcePath)}';
  final copy = await source.copy(p.join(directory.path, filename));
  return copy.path;
}

Future<void> deleteMediaFile(String path) async {
  final file = File(path);
  if (await file.exists()) {
    await file.delete();
  }
}

/// Taille totale des médias stockés par l'application, en octets.
Future<int> mediaStorageBytes() async {
  final directory = await _mediaDirectory();
  if (!await directory.exists()) return 0;

  var total = 0;
  await for (final entity in directory.list(recursive: true)) {
    if (entity is File) {
      total += await entity.length();
    }
  }
  return total;
}

Future<void> deleteAllMediaFiles() async {
  final directory = await _mediaDirectory();
  if (await directory.exists()) {
    await directory.delete(recursive: true);
  }
}
