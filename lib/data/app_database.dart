import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AppDatabase {
  static const _databaseName = 'koteyo.db';
  static const _databaseVersion = 2;

  Database? _database;

  Future<void> initialize() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final directory = await getApplicationSupportDirectory();
    await Directory(directory.path).create(recursive: true);

    final path = p.join(directory.path, _databaseName);

    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE profiles (
            id TEXT PRIMARY KEY,
            display_name TEXT NOT NULL,
            handle TEXT NOT NULL UNIQUE,
            created_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE posts (
            id TEXT PRIMARY KEY,
            author_id TEXT NOT NULL,
            author_name TEXT NOT NULL,
            text TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            sync_status TEXT NOT NULL DEFAULT 'pending',
            media_type TEXT NOT NULL DEFAULT 'text',
            media_path TEXT
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_posts_created_at ON posts(created_at DESC)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            ALTER TABLE posts
            ADD COLUMN media_type TEXT NOT NULL DEFAULT 'text'
          ''');

          await db.execute('''
            ALTER TABLE posts
            ADD COLUMN media_path TEXT
          ''');
        }
      },
    );
  }

  Database get db {
    final value = _database;
    if (value == null) {
      throw StateError('Database not initialized');
    }
    return value;
  }
}
