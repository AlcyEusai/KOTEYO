import 'dart:io';

import 'package:koteyo/data/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

bool _factoryInitialized = false;

/// Initialise la fabrique SQLite FFI une seule fois par processus de test.
void initTestDatabaseFactory() {
  if (_factoryInitialized) return;

  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  _factoryInitialized = true;
}

/// Base en mémoire au schéma courant (v3).
Future<AppDatabase> openMemoryDatabase() async {
  initTestDatabaseFactory();
  final db = await AppDatabase.openAt(inMemoryDatabasePath);
  return AppDatabase.withDatabase(db);
}

/// Crée un dossier temporaire ; à supprimer avec [deleteTempDir].
Directory createTempDir() =>
    Directory.systemTemp.createTempSync('koteyo_test_');

void deleteTempDir(Directory dir) {
  if (dir.existsSync()) dir.deleteSync(recursive: true);
}

/// Empreinte du schéma : table -> colonnes triées « nom:type:notnull ».
Future<Map<String, List<String>>> schemaSignature(Database db) async {
  final tables = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table' "
    "AND name NOT LIKE 'sqlite_%' ORDER BY name",
  );

  final result = <String, List<String>>{};
  for (final row in tables) {
    final name = row['name'] as String;
    final columns = await db.rawQuery('PRAGMA table_info($name)');
    result[name] =
        columns.map((c) => '${c['name']}:${c['type']}:${c['notnull']}').toList()
          ..sort();
  }
  return result;
}
