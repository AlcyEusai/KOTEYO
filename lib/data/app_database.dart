import 'package:sqflite/sqflite.dart';

import '../core/platform/database_platform.dart';

/// Base SQLite locale de KOTEYO.
///
/// Historique du schéma :
/// - v1 : `profiles`, `posts`
/// - v2 : `posts.media_type`, `posts.media_path`
/// - v3 : likes, favoris, commentaires, abonnements, messages, communautés,
///   paramètres, file d'attente de synchronisation (`outbox`), profil enrichi.
///
/// Les migrations sont additives : aucune donnée existante n'est supprimée.
class AppDatabase {
  AppDatabase();

  /// Utile aux tests : encapsule une base déjà ouverte.
  AppDatabase.withDatabase(Database database) : _database = database;

  static const databaseName = 'koteyo.db';
  static const databaseVersion = 6;

  Database? _database;

  Future<void> initialize() async {
    final path = await prepareDatabasePath(databaseName);
    _database = await openAt(path);
  }

  /// Ouvre (et migre si nécessaire) la base située à [path].
  static Future<Database> openAt(String path) {
    return openDatabase(
      path,
      version: databaseVersion,
      onConfigure: configure,
      onCreate: createSchema,
      onUpgrade: upgradeSchema,
    );
  }

  static Future<void> configure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Nouvelle installation : construit le schéma v2 puis applique les migrations
  /// successives jusqu'au schéma v6, identique à celui d'une base migrée.
  /// Nouvelle installation : construit le schéma v2 puis applique les migrations
  /// successives jusqu'au schéma v6, identique à celui d'une base migrée.
  static Future<void> createSchema(Database db, int version) async {
    await createSchemaV2(db);
    await migrateV2ToV3(db);
    await migrateV3ToV4(db);
    await migrateV4ToV5(db);
    await migrateV5ToV6(db);
  }

  static Future<void> upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await migrateV1ToV2(db);
    }
    if (oldVersion < 3) {
      await migrateV2ToV3(db);
    }
    if (oldVersion < 4) {
      await migrateV3ToV4(db);
    }
    if (oldVersion < 5) {
      await migrateV4ToV5(db);
    }
    if (oldVersion < 6) {
      await migrateV5ToV6(db);
    }
  }

  /// Schéma tel que livré en version 2 (conservé pour les migrations et les tests).
  static Future<void> createSchemaV2(Database db) async {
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
  }

  static Future<void> migrateV1ToV2(Database db) async {
    await db.execute('''
      ALTER TABLE posts
      ADD COLUMN media_type TEXT NOT NULL DEFAULT 'text'
    ''');

    await db.execute('''
      ALTER TABLE posts
      ADD COLUMN media_path TEXT
    ''');
  }

  static Future<void> migrateV2ToV3(Database db) async {
    await db.execute('''
      ALTER TABLE posts
      ADD COLUMN visibility TEXT NOT NULL DEFAULT 'everyone'
    ''');

    await db.execute('''
      ALTER TABLE profiles
      ADD COLUMN bio TEXT NOT NULL DEFAULT ''
    ''');

    await db.execute('''
      ALTER TABLE profiles
      ADD COLUMN avatar_path TEXT
    ''');

    await db.execute('''
      CREATE TABLE post_likes (
        post_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        PRIMARY KEY (post_id, user_id),
        FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE post_favorites (
        post_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        PRIMARY KEY (post_id, user_id),
        FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE comments (
        id TEXT PRIMARY KEY,
        post_id TEXT NOT NULL,
        author_id TEXT NOT NULL,
        author_name TEXT NOT NULL,
        text TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        FOREIGN KEY (post_id) REFERENCES posts(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_comments_post ON comments(post_id, created_at)',
    );

    await db.execute('''
      CREATE TABLE follows (
        follower_id TEXT NOT NULL,
        followee_id TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        PRIMARY KEY (follower_id, followee_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE conversations (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        is_group INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        sender_id TEXT NOT NULL,
        text TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        is_read INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_messages_conversation ON messages(conversation_id, created_at)',
    );

    await db.execute('''
      CREATE TABLE communities (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL,
        is_joined INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE community_members (
        community_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        joined_at INTEGER NOT NULL,
        PRIMARY KEY (community_id, user_id),
        FOREIGN KEY (community_id) REFERENCES communities(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        name TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE outbox (
        id TEXT PRIMARY KEY,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        operation TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        attempts INTEGER NOT NULL DEFAULT 0,
        last_error TEXT
      )
    ''');

    await db.execute('CREATE INDEX idx_outbox_created ON outbox(created_at)');

    // Les publications déjà marquées « pending » restent en attente : on les
    // place dans la file de synchronisation différée.
    await db.execute('''
      INSERT INTO outbox (id, entity_type, entity_id, operation, created_at)
      SELECT 'post:' || id || ':create', 'post', id, 'create', created_at
      FROM posts
      WHERE sync_status = 'pending'
    ''');
  }

  static Future<void> migrateV3ToV4(Database db) async {
    await db.execute(
      'CREATE INDEX idx_follows_followee ON follows(followee_id)',
    );
  }

  static Future<void> migrateV4ToV5(Database db) async {
    await db.execute('''
      CREATE INDEX idx_messages_unread
      ON messages(is_read)
      WHERE is_read = 0
    ''');

    await db.execute(
      'CREATE INDEX idx_communities_name '
      'ON communities(name COLLATE NOCASE)',
    );
  }

  static Future<void> migrateV5ToV6(Database db) async {
    await db.execute('''
      CREATE INDEX idx_messages_unread_conversation
      ON messages(conversation_id)
      WHERE is_read = 0
    ''');

    await db.execute(
      'CREATE INDEX idx_conversations_updated '
      'ON conversations(updated_at DESC)',
    );
  }

  Database get db {
    final value = _database;
    if (value == null) {
      throw StateError('Database not initialized');
    }
    return value;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
