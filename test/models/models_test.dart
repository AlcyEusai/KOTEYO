import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/models/app_settings.dart';
import 'package:koteyo/models/post.dart';
import 'package:koteyo/models/profile.dart';

void main() {
  test('Post.fromMap lit les colonnes v3 et reste compatible v2', () {
    final v3 = Post.fromMap({
      'id': 'p',
      'author_id': 'u',
      'author_name': 'U',
      'text': 't',
      'created_at': 1795950000000,
      'visibility': 'local_only',
      'sync_status': 'local_only',
      'like_count': 4,
      'comment_count': 2,
      'liked_by_me': 1,
      'favorited_by_me': 0,
    });
    expect(v3.isLocalOnly, isTrue);
    expect(v3.likeCount, 4);
    expect(v3.commentCount, 2);
    expect(v3.likedByMe, isTrue);
    expect(v3.favoritedByMe, isFalse);

    final v2 = Post.fromMap({
      'id': 'p',
      'author_id': 'u',
      'author_name': 'U',
      'text': 't',
      'created_at': 1795950000000,
    });
    expect(v2.visibility, 'everyone');
    expect(v2.likeCount, 0);
    expect(v2.likedByMe, isFalse);
  });

  test('Post.copyWith ne change que les compteurs', () {
    final post = Post(
      id: 'p',
      authorId: 'u',
      authorName: 'U',
      text: 't',
      createdAt: DateTime(2026),
    ).copyWith(likeCount: 3, likedByMe: true);

    expect(post.likeCount, 3);
    expect(post.likedByMe, isTrue);
    expect(post.text, 't');
  });

  test('Profile.displayHandle n’ajoute jamais deux @', () {
    Profile build(String handle) => Profile(
          id: 'u',
          displayName: 'U',
          handle: handle,
          createdAt: DateTime(2026),
        );

    expect(build('eusai').displayHandle, '@eusai');
    expect(build('@eusai').displayHandle, '@eusai');
    expect(build('@@eusai').displayHandle, '@eusai');
  });

  test('AppSettings.fromMap : défauts et valeurs stockées', () {
    const defaults = AppSettings();
    expect(defaults.autoplayVideos, isTrue);
    expect(defaults.onboardingDone, isFalse);

    final parsed = AppSettings.fromMap({
      AppSettings.keyMuteVideos: '1',
      AppSettings.keyAutoplayVideos: '0',
    });
    expect(parsed.muteVideos, isTrue);
    expect(parsed.autoplayVideos, isFalse);
  });
}
