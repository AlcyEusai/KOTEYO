/// Préférences de l'application, stockées dans la table `settings`.
class AppSettings {
  const AppSettings({
    this.onboardingDone = false,
    this.defaultLocalOnly = false,
    this.autoplayVideos = true,
    this.muteVideos = false,
    this.notifyLikes = true,
    this.notifyComments = true,
    this.notifyMessages = true,
    this.notifyFollowers = true,
  });

  final bool onboardingDone;
  final bool defaultLocalOnly;
  final bool autoplayVideos;
  final bool muteVideos;
  final bool notifyLikes;
  final bool notifyComments;
  final bool notifyMessages;
  final bool notifyFollowers;

  static const keyOnboardingDone = 'onboarding_done';
  static const keyDefaultLocalOnly = 'default_local_only';
  static const keyAutoplayVideos = 'autoplay_videos';
  static const keyMuteVideos = 'mute_videos';
  static const keyNotifyLikes = 'notify_likes';
  static const keyNotifyComments = 'notify_comments';
  static const keyNotifyMessages = 'notify_messages';
  static const keyNotifyFollowers = 'notify_followers';

  factory AppSettings.fromMap(Map<String, String> map) {
    bool read(String key, bool fallback) {
      final value = map[key];
      if (value == null) return fallback;
      return value == '1';
    }

    return AppSettings(
      onboardingDone: read(keyOnboardingDone, false),
      defaultLocalOnly: read(keyDefaultLocalOnly, false),
      autoplayVideos: read(keyAutoplayVideos, true),
      muteVideos: read(keyMuteVideos, false),
      notifyLikes: read(keyNotifyLikes, true),
      notifyComments: read(keyNotifyComments, true),
      notifyMessages: read(keyNotifyMessages, true),
      notifyFollowers: read(keyNotifyFollowers, true),
    );
  }
}
