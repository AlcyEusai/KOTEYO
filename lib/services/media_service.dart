import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class MediaService {
  static const _uuid = Uuid();

  Future<String> saveMedia(String sourcePath) async {
    final source = File(sourcePath);

    if (!await source.exists()) {
      throw FileSystemException('Fichier multimédia introuvable', sourcePath);
    }

    final directory = await getApplicationSupportDirectory();

    final mediaDirectory = Directory(p.join(directory.path, 'media'));

    if (!await mediaDirectory.exists()) {
      await mediaDirectory.create(recursive: true);
    }

    final extension = p.extension(sourcePath);
    final filename = '${_uuid.v4()}$extension';

    final destination = p.join(mediaDirectory.path, filename);

    final file = await source.copy(destination);

    return file.path;
  }

  Future<void> deleteMedia(String mediaPath) async {
    final file = File(mediaPath);

    if (await file.exists()) {
      await file.delete();
    }
  }
}
