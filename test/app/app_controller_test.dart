import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/app/app_controller.dart';
import 'package:koteyo/app/app_services.dart';
import 'package:koteyo/data/app_database.dart';
import 'package:koteyo/models/app_settings.dart';
import 'package:koteyo/services/media_service.dart';
import 'package:koteyo/services/network_service.dart';
import 'package:koteyo/services/sync_engine.dart';

import '../helpers/test_database.dart';

class FakeNetworkService extends NetworkService {
  FakeNetworkService({this.online = false});

  bool online;
  final StreamController<bool> changes = StreamController<bool>.broadcast();

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onlineChanges => changes.stream;
}

class FakeMediaService extends MediaService {
  FakeMediaService();

  final List<String> saved = [];
  final List<String> deleted = [];

  @override
  Future<String> saveMedia(String sourcePath) async {
    final path = '/stored/${saved.length}_${sourcePath.split('/').last}';
    saved.add(path);
    return path;
  }

  @override
  Future<void> deleteMedia(String mediaPath) async => deleted.add(mediaPath);

  @override
  Future<int> deleteMany(Iterable<String> mediaPaths) async {
    deleted.addAll(mediaPaths);
    return 0;
  }

  @override
  Future<int> storageBytes() async => 2048;
}

Future<void> _waitUntilIdle(AppController controller) async {
  await Future<void>.delayed(Duration.zero);
  for (var i = 0; i < 200 && controller.syncing; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  late AppDatabase database;
  late FakeNetworkService network;
  late FakeMediaService media;
  late AppServices services;
  late AppController controller;

  setUp(() async {
    database = await openMemoryDatabase();
    network = FakeNetworkService();
    media = FakeMediaService();
    services = AppServices.create(database, network: network, media: media);
    controller = AppController(services);
  });

  tearDown(() async {
    controller.dispose();
    await network.changes.close();
    await database.close();
  });

  test(
    'load : crée le profil local, onboarding à faire sur une base neuve',
    () async {
      await controller.load();

      expect(controller.loading, isFalse);
      expect(controller.profile, isNotNull);
      expect(controller.settings.onboardingDone, isFalse);
      expect(controller.posts, isEmpty);
      expect(controller.online, isFalse);
    },
  );

  test(
    'load : un utilisateur qui a déjà du contenu saute l’onboarding',
    () async {
      await services.social.ensureLocalProfile();
      await services.social.createTextPost('Ancienne publication');

      await controller.load();

      expect(controller.settings.onboardingDone, isTrue);
      expect(controller.posts, hasLength(1));
    },
  );

  test('completeOnboarding persiste le choix', () async {
    await controller.load();
    await controller.completeOnboarding();

    expect(controller.settings.onboardingDone, isTrue);
    expect((await services.settings.load()).onboardingDone, isTrue);
  });

  test('publish texte : publication visible et en file d’attente', () async {
    await controller.load();

    await controller.publish(text: 'Bonjour #koteyo', visibility: 'everyone');

    expect(controller.posts, hasLength(1));
    expect(controller.posts.single.syncStatus, 'pending');
    expect(controller.pendingSyncCount, 1);
  });

  test('publish « local uniquement » : jamais en file', () async {
    await controller.load();

    await controller.publish(text: 'Privé', visibility: 'local_only');

    expect(controller.posts.single.syncStatus, 'local_only');
    expect(controller.pendingSyncCount, 0);
  });

  test(
    'publish média : copie le fichier et enregistre le chemin copié',
    () async {
      await controller.load();

      await controller.publish(
        text: 'Photo',
        visibility: 'everyone',
        mediaSourcePath: '/gallery/photo.jpg',
        mediaType: 'image',
      );

      expect(media.saved, hasLength(1));
      expect(controller.posts.single.mediaPath, media.saved.single);
      expect(media.deleted, isEmpty);
    },
  );

  test(
    'publish média en échec : la copie est supprimée (pas d’orphelin)',
    () async {
      await controller.load();

      await expectLater(
        controller.publish(
          text: 'x',
          visibility: 'everyone',
          mediaSourcePath: '/gallery/clip.gif',
          mediaType: 'gif', // refusé par le dépôt
        ),
        throwsArgumentError,
      );

      expect(media.saved, hasLength(1));
      expect(media.deleted, media.saved);
      expect(controller.posts, isEmpty);
    },
  );

  test('toggleLike / toggleFavorite mettent l’état à jour', () async {
    await controller.load();
    await controller.publish(text: 'À aimer', visibility: 'everyone');
    final post = controller.posts.single;

    await controller.toggleLike(post);
    await controller.toggleFavorite(post);

    expect(controller.posts.single.likedByMe, isTrue);
    expect(controller.posts.single.likeCount, 1);
    expect(controller.posts.single.favoritedByMe, isTrue);
    expect(controller.myPosts, hasLength(1));

    await controller.toggleLike(controller.posts.single);
    expect(controller.posts.single.likeCount, 0);
    expect(controller.posts.single.likedByMe, isFalse);
  });

  test('commentaires : ajout puis suppression', () async {
    await controller.load();
    await controller.publish(text: 'Discussion', visibility: 'everyone');
    final post = controller.posts.single;

    final comment = await controller.addComment(post, 'Super !');
    expect(controller.posts.single.commentCount, 1);
    expect((await controller.loadComments(post)).single.text, 'Super !');

    await controller.deleteComment(controller.posts.single, comment);
    expect(controller.posts.single.commentCount, 0);

    await expectLater(controller.addComment(post, '  '), throwsArgumentError);
  });

  test('deletePost : supprime la publication et son média', () async {
    await controller.load();
    await controller.publish(
      text: 'À supprimer',
      visibility: 'everyone',
      mediaSourcePath: '/gallery/v.mp4',
      mediaType: 'video',
    );
    final post = controller.posts.single;

    await controller.deletePost(post);

    expect(controller.posts, isEmpty);
    expect(media.deleted, [post.mediaPath]);
    expect(controller.pendingSyncCount, 0);
  });

  test('saveProfile : met à jour le profil et remplace l’avatar', () async {
    await controller.load();
    await controller.publish(text: 'Bonjour', visibility: 'everyone');

    await controller.saveProfile(
      displayName: 'Alex',
      handle: '@alex',
      bio: 'Explorer',
      newAvatarSourcePath: '/gallery/a.jpg',
    );

    expect(controller.profile!.displayName, 'Alex');
    expect(controller.profile!.handle, 'alex');
    expect(controller.profile!.avatarPath, media.saved.single);
    expect(controller.posts.single.authorName, 'Alex');

    await controller.saveProfile(
      displayName: 'Alex',
      handle: 'alex',
      bio: '',
      newAvatarSourcePath: '/gallery/b.jpg',
    );
    // L'ancien avatar est supprimé du disque.
    expect(media.deleted, [media.saved.first]);

    await controller.saveProfile(
      displayName: 'Alex',
      handle: 'alex',
      bio: '',
      removeAvatar: true,
    );
    expect(controller.profile!.avatarPath, isNull);
    expect(media.deleted, hasLength(2));
  });

  test(
    'saveProfile : pseudo invalide refusé, l’avatar copié est nettoyé',
    () async {
      await controller.load();

      await expectLater(
        controller.saveProfile(
          displayName: 'Alex',
          handle: 'a b',
          bio: '',
          newAvatarSourcePath: '/gallery/a.jpg',
        ),
        throwsArgumentError,
      );

      // L'avatar copié avant l'échec est nettoyé.
      expect(media.deleted, media.saved);
    },
  );

  test('setSetting persiste les préférences', () async {
    await controller.load();

    await controller.setSetting(AppSettings.keyMuteVideos, true);

    expect(controller.settings.muteVideos, isTrue);
    expect((await services.settings.load()).muteVideos, isTrue);
  });

  test(
    'syncNow sans serveur : rien n’est envoyé ni marqué synchronisé',
    () async {
      await controller.load();
      await controller.publish(text: 'En attente', visibility: 'everyone');

      final report = await controller.syncNow();

      expect(controller.syncConfigured, isFalse);
      expect(report.outcome, SyncOutcome.notConfigured);
      expect(controller.pendingSyncCount, 1);
      expect(controller.posts.single.syncStatus, 'pending');
      expect(controller.syncing, isFalse);
      expect(controller.lastSyncReport, isNotNull);
    },
  );

  test('l’état réseau suit les changements de connectivité', () async {
    await controller.load();
    expect(controller.online, isFalse);
    expect(controller.networkStatus.title, 'Mode hors ligne actif');

    network.changes.add(true);
    await _waitUntilIdle(controller);
    expect(controller.online, isTrue);
    expect(controller.networkStatus.title, 'Réseau détecté');

    network.changes.add(false);
    await _waitUntilIdle(controller);
    expect(controller.online, isFalse);
  });

  test('storageStats et deleteAllContent', () async {
    await controller.load();
    await controller.publish(
      text: 'a',
      visibility: 'everyone',
      mediaSourcePath: '/gallery/a.jpg',
      mediaType: 'image',
    );
    await controller.publish(text: 'b', visibility: 'everyone');

    final stats = await controller.storageStats();
    expect(stats.postCount, 2);
    expect(stats.mediaBytes, 2048);

    await controller.deleteAllContent();

    expect(controller.posts, isEmpty);
    expect(controller.pendingSyncCount, 0);
    expect(controller.profile, isNotNull);
    expect(media.deleted, [media.saved.single]);
  });

  test('followingPosts est vide tant qu’aucun abonnement n’existe', () async {
    await controller.load();
    await controller.publish(text: 'x', visibility: 'everyone');

    expect(controller.followingPosts, isEmpty);
    expect(controller.followerCount, 0);
    expect(controller.followingCount, 0);
  });
}
