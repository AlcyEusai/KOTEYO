import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/data/app_database.dart';
import 'package:koteyo/data/social_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_database.dart';

void main() {
  setUpAll(initTestDatabaseFactory);

  test('migration v2 -> v3 conserve toutes les données existantes', () async {
    final dir = createTempDir();
    addTearDown(() => deleteTempDir(dir));
    final path = '${dir.path}/koteyo.db';

    // 1) Base telle que livrée en version 2, avec des données.
    final v2 = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, version) => AppDatabase.createSchemaV2(db),
      ),
    );
    await v2.insert('profiles', {
      'id': 'user-1',
      'display_name': 'Eusai',
      'handle': 'local_abcd1234',
      'created_at': 1000,
    });
    await v2.insert('posts', {
      'id': 'p-pending',
      'author_id': 'user-1',
      'author_name': 'Eusai',
      'text': 'Texte en attente',
      'created_at': 2000,
      'sync_status': 'pending',
      'media_type': 'text',
    });
    await v2.insert('posts', {
      'id': 'p-synced',
      'author_id': 'user-1',
      'author_name': 'Eusai',
      'text': 'Déjà synchronisé',
      'created_at': 3000,
      'sync_status': 'synced',
      'media_type': 'image',
      'media_path': '/media/photo.jpg',
    });
    await v2.close();

    // 2) Ouverture avec le code actuel : migration automatique.
    final db = await AppDatabase.openAt(path);
    addTearDown(db.close);
    final database = AppDatabase.withDatabase(db);

    final profiles = await db.query('profiles');
    expect(profiles, hasLength(1));
    expect(profiles.first['display_name'], 'Eusai');
    expect(profiles.first['handle'], 'local_abcd1234');
    expect(profiles.first['bio'], '');
    expect(profiles.first['avatar_path'], isNull);

    final posts = await db.query('posts', orderBy: 'created_at ASC');
    expect(posts, hasLength(2));
    expect(posts[0]['text'], 'Texte en attente');
    expect(posts[0]['sync_status'], 'pending');
    expect(posts[0]['visibility'], 'everyone');
    expect(posts[1]['media_path'], '/media/photo.jpg');
    expect(posts[1]['sync_status'], 'synced');

    // Seule la publication « pending » entre dans la file de synchronisation.
    final outbox = await db.query('outbox');
    expect(outbox, hasLength(1));
    expect(outbox.first['entity_id'], 'p-pending');
    expect(outbox.first['operation'], 'create');

    // Le dépôt fonctionne sur la base migrée.
    final repository = SocialRepository(database);
    final loaded = await repository.getPosts();
    expect(loaded.map((p) => p.id), ['p-synced', 'p-pending']);
    expect(loaded.first.likeCount, 0);
    expect(loaded.first.likedByMe, isFalse);

    expect(await db.getVersion(), AppDatabase.databaseVersion);
  });

  test(
    'migration v1 -> v3 ajoute les colonnes média puis le schéma v3',
    () async {
      final dir = createTempDir();
      addTearDown(() => deleteTempDir(dir));
      final path = '${dir.path}/koteyo.db';

      final v1 = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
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
              sync_status TEXT NOT NULL DEFAULT 'pending'
            )
          ''');
          },
        ),
      );
      await v1.insert('posts', {
        'id': 'old',
        'author_id': 'u',
        'author_name': 'U',
        'text': 'Ancienne publication',
        'created_at': 10,
      });
      await v1.close();

      final db = await AppDatabase.openAt(path);
      addTearDown(db.close);

      final rows = await db.query('posts');
      expect(rows.single['text'], 'Ancienne publication');
      expect(rows.single['media_type'], 'text');
      expect(rows.single['visibility'], 'everyone');
    },
  );

  test(
    'une base neuve et une base migrée ont exactement le même schéma',
    () async {
      final dir = createTempDir();
      addTearDown(() => deleteTempDir(dir));

      final fresh = await AppDatabase.openAt('${dir.path}/fresh.db');
      addTearDown(fresh.close);

      final legacy = await databaseFactory.openDatabase(
        '${dir.path}/legacy.db',
        options: OpenDatabaseOptions(
          version: 2,
          onCreate: (db, version) => AppDatabase.createSchemaV2(db),
        ),
      );
      await legacy.close();
      final migrated = await AppDatabase.openAt('${dir.path}/legacy.db');
      addTearDown(migrated.close);

      expect(await schemaSignature(migrated), await schemaSignature(fresh));
    },
  );

  test('les clés étrangères sont actives (like sur publication inexistante refusé)', () async {
    final database = await openMemoryDatabase();
    addTearDown(database.close);

    expect(
      () => database.db.insert('post_likes', {
        'post_id': 'inexistant',
        'user_id': 'u',
        'created_at': 1,
      }),
      throwsA(isA<DatabaseException>()),
    );
  });
}
