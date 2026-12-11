import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/data/app_database.dart';
import 'package:koteyo/data/social_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_database.dart';

void main() {
  setUpAll(initTestDatabaseFactory);

  test('migration v2 -> v5 conserve toutes les données existantes', () async {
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

  test('migration v3 -> v5 conserve les abonnements et leurs index', () async {
    final dir = createTempDir();
    addTearDown(() => deleteTempDir(dir));

    final path = '${dir.path}/legacy_v3.db';

    final v3 = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 3,
        onCreate: (db, version) async {
          await AppDatabase.createSchemaV2(db);
          await AppDatabase.migrateV2ToV3(db);
        },
      ),
    );

    await v3.insert('follows', {
      'follower_id': 'user-a',
      'followee_id': 'user-b',
      'created_at': 1000,
    });
    await v3.close();

    final migrated = await AppDatabase.openAt(path);
    addTearDown(migrated.close);

    expect(await migrated.getVersion(), 6);

    final follows = await migrated.query('follows');
    expect(follows, hasLength(1));
    expect(follows.single['follower_id'], 'user-a');
    expect(follows.single['followee_id'], 'user-b');
    expect(follows.single['created_at'], 1000);

    final index = await migrated.rawQuery(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'index' AND name = 'idx_follows_followee'",
    );
    expect(index, hasLength(1));

    final plan = await migrated.rawQuery(
      'EXPLAIN QUERY PLAN '
      'SELECT COUNT(*) FROM follows WHERE followee_id = ?',
      ['user-b'],
    );
    expect(
      plan.map((row) => row['detail'].toString()).join(' '),
      contains('idx_follows_followee'),
    );

    final fresh = await AppDatabase.openAt('${dir.path}/fresh.db');
    addTearDown(fresh.close);

    final freshIndex = await fresh.rawQuery(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'index' AND name = 'idx_follows_followee'",
    );
    expect(freshIndex, hasLength(1));
  });

  test(
    'migration v4 -> v6 conserve les données et crée les index optimisés',
    () async {
      final dir = createTempDir();
      addTearDown(() => deleteTempDir(dir));

      final path = '${dir.path}/legacy_v4.db';

      final v4 = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 4,
          onCreate: (db, version) async {
            await AppDatabase.createSchemaV2(db);
            await AppDatabase.migrateV2ToV3(db);
            await AppDatabase.migrateV3ToV4(db);
          },
        ),
      );

      await v4.insert('conversations', {
        'id': 'conversation-v4',
        'title': 'Conversation conservée',
        'is_group': 0,
        'created_at': 1000,
        'updated_at': 2000,
      });

      await v4.insert('messages', {
        'id': 'message-v4',
        'conversation_id': 'conversation-v4',
        'sender_id': 'user-a',
        'text': 'Message non lu conservé',
        'created_at': 1500,
        'sync_status': 'synced',
        'is_read': 0,
      });

      await v4.insert('communities', {
        'id': 'community-v4',
        'name': 'Communauté conservée',
        'description': 'Description conservée',
        'created_at': 1200,
        'is_joined': 1,
      });

      await v4.close();

      final migrated = await AppDatabase.openAt(path);
      addTearDown(migrated.close);

      expect(await migrated.getVersion(), 6);

      final messages = await migrated.query('messages');
      expect(messages, hasLength(1));
      expect(messages.single['text'], 'Message non lu conservé');
      expect(messages.single['is_read'], 0);

      final communities = await migrated.query('communities');
      expect(communities, hasLength(1));
      expect(communities.single['name'], 'Communauté conservée');

      final indexNames = (await migrated.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index'",
      )).map((row) => row['name']).toSet();

      expect(indexNames, contains('idx_follows_followee'));
      expect(indexNames, contains('idx_messages_unread'));
      expect(indexNames, contains('idx_communities_name'));
      expect(indexNames, contains('idx_messages_unread_conversation'));
      expect(indexNames, contains('idx_conversations_updated'));

      final unreadPlan = await migrated.rawQuery(
        'EXPLAIN QUERY PLAN '
        'SELECT COUNT(*) FROM messages WHERE is_read = 0',
      );
      expect(
        unreadPlan.map((row) => row['detail'].toString()).join(' '),
        contains('idx_messages_unread'),
      );

      final communitiesPlan = await migrated.rawQuery(
        'EXPLAIN QUERY PLAN '
        'SELECT * FROM communities ORDER BY name COLLATE NOCASE ASC',
      );
      expect(
        communitiesPlan.map((row) => row['detail'].toString()).join(' '),
        contains('idx_communities_name'),
      );

      final conversationUnreadPlan = await migrated.rawQuery(
        'EXPLAIN QUERY PLAN '
        'SELECT COUNT(*) FROM messages '
        'WHERE conversation_id = ? AND is_read = 0',
        ['conversation-v4'],
      );
      expect(
        conversationUnreadPlan.map((row) => row['detail'].toString()).join(' '),
        contains('idx_messages_unread_conversation'),
      );

      final conversationSortPlan = await migrated.rawQuery(
        'EXPLAIN QUERY PLAN '
        'SELECT * FROM conversations ORDER BY updated_at DESC',
      );
      expect(
        conversationSortPlan.map((row) => row['detail'].toString()).join(' '),
        contains('idx_conversations_updated'),
      );
      final fresh = await AppDatabase.openAt('${dir.path}/fresh.db');
      addTearDown(fresh.close);

      final freshIndexes = (await fresh.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'index'",
      )).map((row) => row['name']).toSet();

      expect(freshIndexes, contains('idx_follows_followee'));
      expect(freshIndexes, contains('idx_messages_unread'));
      expect(freshIndexes, contains('idx_communities_name'));
      expect(freshIndexes, contains('idx_messages_unread_conversation'));
      expect(freshIndexes, contains('idx_conversations_updated'));
    },
  );
  test('migration v5 -> v6 ajoute les index de conversations', () async {
    final dir = createTempDir();
    addTearDown(() => deleteTempDir(dir));
    final path = '${dir.path}/legacy_v5.db';

    final v5 = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 5,
        onCreate: (db, version) async {
          await AppDatabase.createSchemaV2(db);
          await AppDatabase.migrateV2ToV3(db);
          await AppDatabase.migrateV3ToV4(db);
          await AppDatabase.migrateV4ToV5(db);
        },
      ),
    );

    await v5.insert('conversations', {
      'id': 'conversation-v5',
      'title': 'Conversation v5',
      'is_group': 0,
      'created_at': 1000,
      'updated_at': 2000,
    });

    await v5.insert('messages', {
      'id': 'message-v5',
      'conversation_id': 'conversation-v5',
      'sender_id': 'user-a',
      'text': 'Message non lu',
      'created_at': 1500,
      'sync_status': 'synced',
      'is_read': 0,
    });

    await v5.close();

    final migrated = await AppDatabase.openAt(path);
    addTearDown(migrated.close);

    expect(await migrated.getVersion(), 6);

    final messages = await migrated.query('messages');
    expect(messages, hasLength(1));
    expect(messages.single['text'], 'Message non lu');

    final indexes = (await migrated.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index'",
    )).map((row) => row['name']).toSet();

    expect(indexes, contains('idx_messages_unread'));
    expect(indexes, contains('idx_messages_unread_conversation'));
    expect(indexes, contains('idx_conversations_updated'));

    final unreadPlan = await migrated.rawQuery(
      'EXPLAIN QUERY PLAN '
      'SELECT COUNT(*) FROM messages '
      'WHERE conversation_id = ? AND is_read = 0',
      ['conversation-v5'],
    );
    expect(
      unreadPlan.map((row) => row['detail'].toString()).join(' '),
      contains('idx_messages_unread_conversation'),
    );

    final sortPlan = await migrated.rawQuery(
      'EXPLAIN QUERY PLAN '
      'SELECT * FROM conversations ORDER BY updated_at DESC',
    );
    expect(
      sortPlan.map((row) => row['detail'].toString()).join(' '),
      contains('idx_conversations_updated'),
    );
  });

  test(
    'migration v1 -> v6 ajoute les colonnes média puis le schéma courant',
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

  test('foreign_key_check ne détecte aucune violation', () async {
    final database = await openMemoryDatabase();
    addTearDown(database.close);

    final violations = await database.db.rawQuery('PRAGMA foreign_key_check');

    expect(violations, isEmpty);
  });
  group('cascades SQLite', () {
    test('supprimer un post supprime ses likes', () async {
      final database = await openMemoryDatabase();
      addTearDown(database.close);

      await database.db.insert('posts', {
        'id': 'cascade-like',
        'author_id': 'u1',
        'author_name': 'User',
        'text': 'Post test',
        'created_at': 1,
      });
      await database.db.insert('post_likes', {
        'post_id': 'cascade-like',
        'user_id': 'u2',
        'created_at': 2,
      });

      expect(
        await database.db.delete(
          'posts',
          where: 'id = ?',
          whereArgs: ['cascade-like'],
        ),
        1,
      );
      expect(await database.db.query('post_likes'), isEmpty);
    });

    test('supprimer un post supprime ses favoris', () async {
      final database = await openMemoryDatabase();
      addTearDown(database.close);

      await database.db.insert('posts', {
        'id': 'cascade-favorite',
        'author_id': 'u1',
        'author_name': 'User',
        'text': 'Post test',
        'created_at': 1,
      });
      await database.db.insert('post_favorites', {
        'post_id': 'cascade-favorite',
        'user_id': 'u2',
        'created_at': 2,
      });

      expect(
        await database.db.delete(
          'posts',
          where: 'id = ?',
          whereArgs: ['cascade-favorite'],
        ),
        1,
      );
      expect(await database.db.query('post_favorites'), isEmpty);
    });

    test('supprimer un post supprime ses commentaires', () async {
      final database = await openMemoryDatabase();
      addTearDown(database.close);

      await database.db.insert('posts', {
        'id': 'cascade-comment',
        'author_id': 'u1',
        'author_name': 'User',
        'text': 'Post test',
        'created_at': 1,
      });
      await database.db.insert('comments', {
        'id': 'comment-1',
        'post_id': 'cascade-comment',
        'author_id': 'u2',
        'author_name': 'Other',
        'text': 'Commentaire test',
        'created_at': 2,
      });

      expect(
        await database.db.delete(
          'posts',
          where: 'id = ?',
          whereArgs: ['cascade-comment'],
        ),
        1,
      );
      expect(await database.db.query('comments'), isEmpty);
    });

    test('supprimer une conversation supprime ses messages', () async {
      final database = await openMemoryDatabase();
      addTearDown(database.close);

      await database.db.insert('conversations', {
        'id': 'conversation-cascade',
        'title': 'Test',
        'is_group': 0,
        'created_at': 1,
        'updated_at': 1,
      });
      await database.db.insert('messages', {
        'id': 'message-cascade',
        'conversation_id': 'conversation-cascade',
        'sender_id': 'u1',
        'text': 'Message test',
        'created_at': 2,
      });

      expect(
        await database.db.delete(
          'conversations',
          where: 'id = ?',
          whereArgs: ['conversation-cascade'],
        ),
        1,
      );
      expect(await database.db.query('messages'), isEmpty);
    });

    test('supprimer une communauté supprime ses membres', () async {
      final database = await openMemoryDatabase();
      addTearDown(database.close);

      await database.db.insert('communities', {
        'id': 'community-cascade',
        'name': 'Test',
        'created_at': 1,
      });
      await database.db.insert('community_members', {
        'community_id': 'community-cascade',
        'user_id': 'u1',
        'joined_at': 2,
      });

      expect(
        await database.db.delete(
          'communities',
          where: 'id = ?',
          whereArgs: ['community-cascade'],
        ),
        1,
      );
      expect(await database.db.query('community_members'), isEmpty);
    });
  });
}
