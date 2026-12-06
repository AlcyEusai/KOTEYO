import 'package:sqflite/sqflite.dart';

import '../models/app_settings.dart';
import 'app_database.dart';

class SettingsRepository {
  SettingsRepository(this.database);

  final AppDatabase database;

  Future<Map<String, String>> loadAll() async {
    final rows = await database.db.query('settings');
    return {
      for (final row in rows) row['name'] as String: row['value'] as String,
    };
  }

  Future<AppSettings> load() async => AppSettings.fromMap(await loadAll());

  Future<void> setBool(String name, bool value) async {
    await database.db.insert(
      'settings',
      {'name': name, 'value': value ? '1' : '0'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<bool> hasKey(String name) async {
    final rows = await database.db.query(
      'settings',
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}
