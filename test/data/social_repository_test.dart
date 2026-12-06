import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/data/app_database.dart';
import 'package:koteyo/data/comment_repository.dart';
import 'package:koteyo/data/like_repository.dart';
import 'package:koteyo/data/outbox_repository.dart';
import 'package:koteyo/data/social_repository.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase database;
  late SocialRepository repository;
  late LikeRepository likes;
  late CommentRepository comments;
  late OutboxRepository outbox;

  setUp(() async {
    database = await openMemoryDatabase();
    repository = SocialRepository(database);
    likes = LikeRepository(database);
    comments = CommentRepository(database);
    outbox = OutboxRepository(database);
    await repository.ensureLocalProfile();
  });

  tearDown(() => database.close());

  group('profil', () {
    test('ensureLocalProfile est idempotent', () async {
      await repository.ensureLocalProfile();
      await repository.ensureLocalProfile();

      final rows = await database.db.query('profiles');
      expect(rows, hasLength(1));
      expect(rows.first['display_name'], 'Utilisateur KOTEYO');
    });

    test('updateProfile modifie nom, pseudo, bio et propage le nom', () async {
      await repository.createTextPost('Bonjour');
      final profile = await repository.getLocalProfile();

      await comments.add(
        postId: (await repository.getPosts()).single.id,
        authorId: profile!.id,
        authorName: profile.displayName,
        text: 'Salut',
      );

      final updated = await repository.updateProfile(
        displayName: '  Alex  ',
        handle: '@Alex_K',
        bio: 'Explorer',
      );

      expect(updated.displayName, 'Alex');
      expect(updated.handle, 'alex_k');
      expect(updated.displayHandle, '@alex_k');
      expect(updated.bio, 'Explorer');

      final posts = await repository.getPosts();
      expect(posts.single.authorName, 'Alex');

      final list = await comments.listForPost(posts.single.id);
      expect(list.single.authorName, 'Alex');
    });

    test('updateProfile refuse les valeurs invalides', () async {
      expect(
        () => repository.updateProfile(displayName: ' '),
        throwsArgumentError,
      );
      expect(
        () => repository.updateProfile(handle: 'a b'),
        throwsArgumentError,
      );
      expect(
        () => repository.updateProfile(bio: 'x' * 161),
        throwsArgumentError,
      );
    });

    test('updateProfile refuse un pseudo déjà pris', () async {
      await database.db.insert('profiles', {
        'id': 'autre',
        'display_name': 'Autre',
        'handle': 'pris',
        'created_at': 1,
      });

      expect(
        () => repository.updateProfile(handle: 'pris'),
        throwsArgumentError,
      );
    });

    test('avatar : définir puis effacer', () async {
      var profile = await repository.updateProfile(avatarPath: '/media/a.jpg');
      expect(profile.avatarPath, '/media/a.jpg');

      profile = await repository.updateProfile(clearAvatar: true);
      expect(profile.avatarPath, isNull);
    });
  });

  group('publications', () {
    test(
      'texte : créée, en attente de synchronisation, dans la file',
      () async {
        final id = await repository.createTextPost('  Bienvenue  ');

        final post = (await repository.getPosts()).single;
        expect(post.id, id);
        expect(post.text, 'Bienvenue');
        expect(post.mediaType, 'text');
        expect(post.syncStatus, 'pending');
        expect(post.visibility, 'everyone');

        final queued = await outbox.pending();
        expect(queued.single.entityId, id);
        expect(queued.single.operation, 'create');
      },
    );

    test('« local uniquement » n’entre jamais dans la file', () async {
      final id = await repository.createTextPost(
        'Privé',
        visibility: SocialRepository.visibilityLocalOnly,
      );

      final post = (await repository.getPosts()).single;
      expect(post.id, id);
      expect(post.syncStatus, 'local_only');
      expect(post.isLocalOnly, isTrue);
      expect(await outbox.count(), 0);
    });

    test('média : image et vidéo', () async {
      await repository.createMediaPost(
        text: 'Photo',
        mediaPath: '/media/a.jpg',
        mediaType: 'image',
      );
      await repository.createMediaPost(
        text: '',
        mediaPath: '/media/b.mp4',
        mediaType: 'video',
      );

      final posts = await repository.getPosts();
      expect(posts.where((p) => p.isImage), hasLength(1));
      expect(posts.where((p) => p.isVideo), hasLength(1));
    });

    test('validations', () async {
      expect(() => repository.createTextPost('   '), throwsArgumentError);
      expect(() => repository.createTextPost('x' * 2001), throwsArgumentError);
      expect(
        () => repository.createTextPost('ok', visibility: 'amis'),
        throwsArgumentError,
      );
      expect(
        () => repository.createMediaPost(
          text: 'x',
          mediaPath: '/a.gif',
          mediaType: 'gif',
        ),
        throwsArgumentError,
      );
      expect(
        () => repository.createMediaPost(
          text: 'x',
          mediaPath: ' ',
          mediaType: 'image',
        ),
        throwsArgumentError,
      );
    });

    test('ordre : les plus récentes d’abord', () async {
      await repository.createTextPost('première');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await repository.createTextPost('seconde');

      final posts = await repository.getPosts();
      expect(posts.map((p) => p.text), ['seconde', 'première']);
    });
  });

  group('interactions', () {
    test('likes et favoris : compteurs et états', () async {
      final id = await repository.createTextPost('À aimer');
      final profile = (await repository.getLocalProfile())!;

      expect(await likes.toggleLike(postId: id, userId: profile.id), isTrue);
      expect(
        await likes.toggleFavorite(postId: id, userId: profile.id),
        isTrue,
      );

      var post = (await repository.getPosts()).single;
      expect(post.likeCount, 1);
      expect(post.likedByMe, isTrue);
      expect(post.favoritedByMe, isTrue);

      expect(await likes.toggleLike(postId: id, userId: profile.id), isFalse);

      post = (await repository.getPosts()).single;
      expect(post.likeCount, 0);
      expect(post.likedByMe, isFalse);
      expect(post.favoritedByMe, isTrue);
    });

    test(
      'commentaires : ajout, compteur, suppression par l’auteur seulement',
      () async {
        final id = await repository.createTextPost('Discussion');
        final profile = (await repository.getLocalProfile())!;

        final comment = await comments.add(
          postId: id,
          authorId: profile.id,
          authorName: profile.displayName,
          text: '  Super !  ',
        );
        expect(comment.text, 'Super !');

        var post = (await repository.getPosts()).single;
        expect(post.commentCount, 1);

        expect(
          await comments.delete(commentId: comment.id, authorId: 'intrus'),
          isFalse,
        );
        expect(
          await comments.delete(commentId: comment.id, authorId: profile.id),
          isTrue,
        );

        post = (await repository.getPosts()).single;
        expect(post.commentCount, 0);
      },
    );

    test('commentaire vide ou trop long refusé', () async {
      final id = await repository.createTextPost('x');
      expect(
        () =>
            comments.add(postId: id, authorId: 'u', authorName: 'U', text: ' '),
        throwsArgumentError,
      );
      expect(
        () => comments.add(
          postId: id,
          authorId: 'u',
          authorName: 'U',
          text: 'y' * 501,
        ),
        throwsArgumentError,
      );
    });
  });

  group('suppression', () {
    test('deletePost retire la publication et ses dépendances', () async {
      final id = await repository.createMediaPost(
        text: 'À supprimer',
        mediaPath: '/media/x.jpg',
        mediaType: 'image',
      );
      final profile = (await repository.getLocalProfile())!;
      await likes.toggleLike(postId: id, userId: profile.id);
      await likes.toggleFavorite(postId: id, userId: profile.id);
      await comments.add(
        postId: id,
        authorId: profile.id,
        authorName: profile.displayName,
        text: 'commentaire',
      );

      final mediaPath = await repository.deletePost(id);

      expect(mediaPath, '/media/x.jpg');
      expect(await repository.getPosts(), isEmpty);
      expect(await database.db.query('post_likes'), isEmpty);
      expect(await database.db.query('post_favorites'), isEmpty);
      expect(await database.db.query('comments'), isEmpty);
      expect(await outbox.count(), 0);
    });

    test('deletePost d’une publication déjà synchronisée met une suppression en file', () async {
      final id = await repository.createTextPost('Synchronisée');
      await database.db.update(
        'posts',
        {'sync_status': 'synced'},
        where: 'id = ?',
        whereArgs: [id],
      );
      await outbox.clear();

      await repository.deletePost(id);

      final queued = await outbox.pending();
      expect(queued.single.operation, 'delete');
      expect(queued.single.entityId, id);
    });

    test('deletePost d’un identifiant inconnu ne fait rien', () async {
      expect(await repository.deletePost('inconnu'), isNull);
    });

    test(
      'deleteAllContent vide le contenu mais garde profil et paramètres',
      () async {
        await repository.createMediaPost(
          text: 'a',
          mediaPath: '/media/a.jpg',
          mediaType: 'image',
        );
        await repository.createTextPost('b');
        await database.db.insert('settings', {'name': 'k', 'value': '1'});

        final paths = await repository.deleteAllContent();

        expect(paths, ['/media/a.jpg']);
        expect(await repository.getPosts(), isEmpty);
        expect(await outbox.count(), 0);
        expect(await repository.getLocalProfile(), isNotNull);
        expect(await database.db.query('settings'), hasLength(1));
      },
    );
  });
}
