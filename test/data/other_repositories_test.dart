import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/data/app_database.dart';
import 'package:koteyo/data/community_repository.dart';
import 'package:koteyo/data/follow_repository.dart';
import 'package:koteyo/data/message_repository.dart';
import 'package:koteyo/data/settings_repository.dart';
import 'package:koteyo/models/app_settings.dart';

import '../helpers/test_database.dart';

void main() {
  late AppDatabase database;

  setUp(() async {
    database = await openMemoryDatabase();
  });

  tearDown(() => database.close());

  group('FollowRepository', () {
    test('suivre, ne plus suivre, compter', () async {
      final follows = FollowRepository(database);

      await follows.follow(followerId: 'me', followeeId: 'a');
      await follows.follow(followerId: 'me', followeeId: 'a'); // idempotent
      await follows.follow(followerId: 'me', followeeId: 'b');
      await follows.follow(followerId: 'c', followeeId: 'me');

      expect(await follows.followingIds('me'), {'a', 'b'});
      expect(await follows.followingCount('me'), 2);
      expect(await follows.followerCount('me'), 1);
      expect(
        await follows.isFollowing(followerId: 'me', followeeId: 'a'),
        isTrue,
      );

      await follows.unfollow(followerId: 'me', followeeId: 'a');
      expect(
        await follows.isFollowing(followerId: 'me', followeeId: 'a'),
        isFalse,
      );
    });

    test('impossible de se suivre soi-même', () async {
      expect(
        () =>
            FollowRepository(database).follow(followerId: 'x', followeeId: 'x'),
        throwsArgumentError,
      );
    });
  });

  group('SettingsRepository', () {
    test('valeurs par défaut puis modification', () async {
      final repository = SettingsRepository(database);

      var settings = await repository.load();
      expect(settings.onboardingDone, isFalse);
      expect(settings.autoplayVideos, isTrue);
      expect(settings.defaultLocalOnly, isFalse);

      await repository.setBool(AppSettings.keyDefaultLocalOnly, true);
      await repository.setBool(AppSettings.keyAutoplayVideos, false);
      await repository.setBool(AppSettings.keyOnboardingDone, true);
      await repository.setBool(
        AppSettings.keyAutoplayVideos,
        false,
      ); // remplace

      settings = await repository.load();
      expect(settings.defaultLocalOnly, isTrue);
      expect(settings.autoplayVideos, isFalse);
      expect(settings.onboardingDone, isTrue);
      expect(await repository.hasKey(AppSettings.keyMuteVideos), isFalse);
    });
  });

  group('MessageRepository', () {
    test('conversations, messages, non-lus', () async {
      final repository = MessageRepository(database);

      final conversation = await repository.createConversation(
        title: 'Famille',
      );
      expect(
        () => repository.createConversation(title: ' '),
        throwsArgumentError,
      );

      await repository.addMessage(
        conversationId: conversation.id,
        senderId: 'me',
        text: 'Bonjour',
      );
      await repository.addMessage(
        conversationId: conversation.id,
        senderId: 'autre',
        text: 'Salut !',
        isRead: false,
      );

      final list = await repository.conversations();
      expect(list.single.title, 'Famille');
      expect(list.single.lastMessage, 'Salut !');
      expect(list.single.unreadCount, 1);
      expect(await repository.unreadTotal(), 1);

      final messages = await repository.messages(conversation.id);
      expect(messages.map((m) => m.text), ['Bonjour', 'Salut !']);
      expect(messages.every((m) => m.syncStatus == 'pending'), isTrue);

      await repository.markConversationRead(conversation.id);
      expect(await repository.unreadTotal(), 0);

      expect(
        () => repository.addMessage(
          conversationId: conversation.id,
          senderId: 'me',
          text: '  ',
        ),
        throwsArgumentError,
      );
    });
  });

  group('CommunityRepository', () {
    test('créer, lister, quitter', () async {
      final repository = CommunityRepository(database);

      final community = await repository.create(
        name: 'Photographie',
        creatorId: 'me',
        description: 'Partage de photos',
      );
      expect(community.memberCount, 1);

      var all = await repository.communities();
      expect(all.single.name, 'Photographie');
      expect(all.single.memberCount, 1);
      expect(all.single.isJoined, isTrue);
      expect(await repository.communities(joinedOnly: true), hasLength(1));

      await repository.leave(communityId: community.id, userId: 'me');

      all = await repository.communities();
      expect(all.single.memberCount, 0);
      expect(await repository.communities(joinedOnly: true), isEmpty);

      expect(
        () => repository.create(name: ' ', creatorId: 'me'),
        throwsArgumentError,
      );
    });
  });
}
