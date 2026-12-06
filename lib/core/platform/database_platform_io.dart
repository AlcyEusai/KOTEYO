import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Initialise la fabrique SQLite adaptée à la plateforme et retourne le chemin
/// du fichier de base de données.
Future<String> prepareDatabasePath(String fileName) async {
  // Windows et Linux n'ont pas de SQLite natif côté plugin : on passe par FFI.
  // Android, iOS et macOS utilisent le plugin sqflite natif.
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final directory = await getApplicationSupportDirectory();
  await Directory(directory.path).create(recursive: true);

  return p.join(directory.path, fileName);
}
