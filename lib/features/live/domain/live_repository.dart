import 'live_enums.dart';
import 'live_media_options.dart';
import 'live_session.dart';

/// Contrat métier d'accès aux sessions KOTEYO LIVE.
///
/// L'implémentation réseau et LiveKit sera ajoutée dans la couche data.
/// Aucun jeton LiveKit ne doit être généré ou conservé dans ce repository
/// côté client.
abstract interface class LiveRepository {
  /// Demande au backend de créer une session.
  Future<LiveSession> createSession({
    required LiveSessionType type,
    required String title,
    required LiveMediaOptions mediaOptions,
  });

  /// Rejoint une session au moyen d'une invitation autorisée.
  Future<LiveSession> joinSession({
    required String invitationId,
    required LiveMediaOptions mediaOptions,
  });

  /// Observe les changements d'une session.
  Stream<LiveSession> watchSession(String sessionId);

  /// Quitte une session.
  Future<void> leaveSession(String sessionId);
}
