/// Types de sessions disponibles dans KOTEYO LIVE.
enum LiveSessionType { privateCall, groupCall, communityBroadcast, studio }

/// États du cycle de vie d'une session LIVE.
enum LiveSessionStatus {
  idle,
  requesting,
  waiting,
  connecting,
  connected,
  reconnecting,
  ended,
  failed,
}

/// Rôles possibles dans une session LIVE.
enum LiveParticipantRole { host, coHost, speaker, viewer }

/// Orientation de la caméra.
enum LiveCameraFacing { front, back }
