import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/network_status.dart';
import '../models/app_settings.dart';
import '../models/comment.dart';
import '../models/community.dart';
import '../models/message.dart';
import '../models/post.dart';
import '../models/profile.dart';
import '../services/sync_engine.dart';
import 'app_services.dart';

class StorageStats {
  const StorageStats({required this.mediaBytes, required this.postCount});

  final int mediaBytes;
  final int postCount;
}

/// État global de l'application : profil, publications, paramètres, réseau.
class AppController extends ChangeNotifier {
  AppController(this.services);

  final AppServices services;

  Profile? profile;
  List<Post> posts = const [];
  AppSettings settings = const AppSettings();
  List<Conversation> conversations = const [];
  List<Community> communities = const [];
  Set<String> followingIds = const {};
  int followerCount = 0;
  int followingCount = 0;
  int pendingSyncCount = 0;
  int unreadMessages = 0;

  bool online = false;
  bool loading = true;
  bool syncing = false;
  SyncReport? lastSyncReport;

  StreamSubscription<bool>? _networkSubscription;
  bool _disposed = false;

  bool get syncConfigured => services.sync.isConfigured;

  NetworkStatusView get networkStatus => describeNetworkStatus(
    online: online,
    syncConfigured: syncConfigured,
    pendingCount: pendingSyncCount,
  );

  List<Post> get myPosts {
    final id = profile?.id;
    return posts.where((post) => post.authorId == id).toList();
  }

  /// Publications des profils suivis (vide tant qu'aucun réseau n'existe).
  List<Post> get followingPosts =>
      posts.where((post) => followingIds.contains(post.authorId)).toList();

  Future<void> load() async {
    await services.social.ensureLocalProfile();
    settings = await services.settings.load();
    await _reloadAll();

    // Les utilisateurs qui ont déjà du contenu n'ont pas à repasser par
    // l'écran de bienvenue.
    if (!settings.onboardingDone && posts.isNotEmpty) {
      await services.settings.setBool(AppSettings.keyOnboardingDone, true);
      settings = await services.settings.load();
    }

    online = await services.network.isOnline();
    _networkSubscription = services.network.onlineChanges.listen(
      _onNetworkChanged,
    );

    loading = false;
    _notify();
  }

  Future<void> _reloadAll() async {
    profile = await services.social.getLocalProfile();
    posts = await services.social.getPosts();
    conversations = await services.messages.conversations();
    communities = await services.communities.communities();
    unreadMessages = await services.messages.unreadTotal();
    pendingSyncCount = await services.outbox.count();

    final me = profile;
    if (me != null) {
      followingIds = await services.follows.followingIds(me.id);
      followerCount = await services.follows.followerCount(me.id);
      followingCount = await services.follows.followingCount(me.id);
    }
  }

  Future<void> refresh() async {
    await _reloadAll();
    _notify();
  }

  void _onNetworkChanged(bool value) {
    online = value;
    _notify();
    if (value) {
      unawaited(syncNow());
    }
  }

  // --- Publications ---------------------------------------------------------

  /// Publie un texte ou un média. Si l'enregistrement échoue après la copie du
  /// média, la copie est supprimée (pas de fichier orphelin).
  Future<void> publish({
    required String text,
    required String visibility,
    String? mediaSourcePath,
    String? mediaType,
  }) async {
    String? savedPath;

    try {
      if (mediaSourcePath == null) {
        await services.social.createTextPost(text, visibility: visibility);
      } else {
        savedPath = await services.media.saveMedia(mediaSourcePath);
        await services.social.createMediaPost(
          text: text,
          mediaPath: savedPath,
          mediaType: mediaType ?? 'image',
          visibility: visibility,
        );
      }
    } catch (_) {
      if (savedPath != null) {
        await services.media.deleteMany([savedPath]);
      }
      rethrow;
    }

    posts = await services.social.getPosts();
    pendingSyncCount = await services.outbox.count();
    _notify();
  }

  Future<void> deletePost(Post post) async {
    final mediaPath = await services.social.deletePost(post.id);

    if (mediaPath != null) {
      await services.media.deleteMany([mediaPath]);
    }

    posts = posts.where((item) => item.id != post.id).toList();
    pendingSyncCount = await services.outbox.count();
    _notify();
  }

  Future<void> toggleLike(Post post) async {
    final me = profile;
    if (me == null) return;

    final liked = await services.likes.toggleLike(
      postId: post.id,
      userId: me.id,
    );

    _patchPost(
      post.id,
      (item) => item.copyWith(
        likedByMe: liked,
        likeCount: item.likeCount + (liked ? 1 : -1),
      ),
    );
  }

  Future<void> toggleFavorite(Post post) async {
    final me = profile;
    if (me == null) return;

    final favorited = await services.likes.toggleFavorite(
      postId: post.id,
      userId: me.id,
    );

    _patchPost(post.id, (item) => item.copyWith(favoritedByMe: favorited));
  }

  Future<List<Comment>> loadComments(Post post) =>
      services.comments.listForPost(post.id);

  Future<Comment> addComment(Post post, String text) async {
    final me = profile;
    if (me == null) {
      throw StateError('Profil local introuvable.');
    }

    final comment = await services.comments.add(
      postId: post.id,
      authorId: me.id,
      authorName: me.displayName,
      text: text,
    );

    _patchPost(
      post.id,
      (item) => item.copyWith(commentCount: item.commentCount + 1),
    );

    return comment;
  }

  Future<void> deleteComment(Post post, Comment comment) async {
    final me = profile;
    if (me == null) return;

    final deleted = await services.comments.delete(
      commentId: comment.id,
      authorId: me.id,
    );

    if (deleted) {
      _patchPost(
        post.id,
        (item) => item.copyWith(
          commentCount: item.commentCount > 0 ? item.commentCount - 1 : 0,
        ),
      );
    }
  }

  void _patchPost(String id, Post Function(Post) transform) {
    posts = [for (final item in posts) item.id == id ? transform(item) : item];
    _notify();
  }

  // --- Profil ---------------------------------------------------------------

  Future<void> saveProfile({
    required String displayName,
    required String handle,
    required String bio,
    String? newAvatarSourcePath,
    bool removeAvatar = false,
  }) async {
    final previousAvatar = profile?.avatarPath;
    String? savedAvatar;

    try {
      if (newAvatarSourcePath != null) {
        savedAvatar = await services.media.saveMedia(newAvatarSourcePath);
      }

      await services.social.updateProfile(
        displayName: displayName,
        handle: handle,
        bio: bio,
        avatarPath: savedAvatar,
        clearAvatar: removeAvatar && savedAvatar == null,
      );
    } catch (_) {
      if (savedAvatar != null) {
        await services.media.deleteMany([savedAvatar]);
      }
      rethrow;
    }

    if ((savedAvatar != null || removeAvatar) &&
        previousAvatar != null &&
        previousAvatar.isNotEmpty) {
      await services.media.deleteMany([previousAvatar]);
    }

    profile = await services.social.getLocalProfile();
    posts = await services.social.getPosts();
    _notify();
  }

  // --- Paramètres -----------------------------------------------------------

  Future<void> setSetting(String key, bool value) async {
    await services.settings.setBool(key, value);
    settings = await services.settings.load();
    _notify();
  }

  Future<void> completeOnboarding() =>
      setSetting(AppSettings.keyOnboardingDone, true);

  // --- Données locales ------------------------------------------------------

  Future<StorageStats> storageStats() async {
    return StorageStats(
      mediaBytes: await services.media.storageBytes(),
      postCount: posts.length,
    );
  }

  /// Supprime toutes les publications et interactions locales (le profil et
  /// les paramètres sont conservés).
  Future<void> deleteAllContent() async {
    final paths = await services.social.deleteAllContent();
    await services.media.deleteMany(paths);
    await _reloadAll();
    _notify();
  }

  // --- Synchronisation ------------------------------------------------------

  /// Tente de synchroniser la file d'attente. Sans transport configuré, rien
  /// n'est envoyé et le rapport l'indique clairement.
  Future<SyncReport> syncNow() async {
    syncing = true;
    _notify();

    try {
      final report = await services.sync.syncNow(online: online);
      lastSyncReport = report;
      pendingSyncCount = await services.outbox.count();
      posts = await services.social.getPosts();
      return report;
    } finally {
      syncing = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _networkSubscription?.cancel();
    super.dispose();
  }
}
