import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class MediaService {
  static const uuid = Uuid();

  Future<String> saveMedia(String sourcePath) async {
    final directory =
        await getApplicationSupportDirectory();

    final mediaDirectory =
        Directory(p.join(directory.path, 'media'));

    if (!await mediaDirectory.exists()) {
      await mediaDirectory.create(recursive: true);
    }

    final extension = p.extension(sourcePath);
    final filename = '${uuid.v4()}$extension';

    final destination =
        p.join(mediaDirectory.path, filename);

    final file = await File(sourcePath).copy(destination);

    return file.path;
  }
}