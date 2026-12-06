import '../data/app_database.dart';
import '../data/comment_repository.dart';
import '../data/community_repository.dart';
import '../data/follow_repository.dart';
import '../data/like_repository.dart';
import '../data/message_repository.dart';
import '../data/outbox_repository.dart';
import '../data/settings_repository.dart';
import '../data/social_repository.dart';
import '../services/media_service.dart';
import '../services/network_service.dart';
import '../services/sync_engine.dart';

/// Conteneur des dépendances de l'application (injectables dans les tests).
class AppServices {
  AppServices._({
    required this.database,
    required this.social,
    required this.likes,
    required this.comments,
    required this.follows,
    required this.settings,
    required this.messages,
    required this.communities,
    required this.outbox,
    required this.sync,
    required this.network,
    required this.media,
  });

  factory AppServices.create(
    AppDatabase database, {
    SyncTransport? transport,
    NetworkService? network,
    MediaService? media,
  }) {
    final outbox = OutboxRepository(database);

    return AppServices._(
      database: database,
      social: SocialRepository(database),
      likes: LikeRepository(database),
      comments: CommentRepository(database),
      follows: FollowRepository(database),
      settings: SettingsRepository(database),
      messages: MessageRepository(database),
      communities: CommunityRepository(database),
      outbox: outbox,
      sync: SyncEngine(database, outbox: outbox, transport: transport),
      network: network ?? NetworkService(),
      media: media ?? const MediaService(),
    );
  }

  final AppDatabase database;
  final SocialRepository social;
  final LikeRepository likes;
  final CommentRepository comments;
  final FollowRepository follows;
  final SettingsRepository settings;
  final MessageRepository messages;
  final CommunityRepository communities;
  final OutboxRepository outbox;
  final SyncEngine sync;
  final NetworkService network;
  final MediaService media;
}
