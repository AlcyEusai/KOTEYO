import 'live_enums.dart';

/// Politique locale de permissions KOTEYO LIVE.
///
/// Cette classe guide l'interface et ne remplace jamais
/// les contrôles d'autorisation du backend.
class LivePermissions {
  const LivePermissions({required this.role, required this.sessionType});

  final LiveParticipantRole role;
  final LiveSessionType sessionType;

  bool get _isHost => role == LiveParticipantRole.host;

  bool get _isCoHost => role == LiveParticipantRole.coHost;

  bool get _canModerate => _isHost || _isCoHost;

  bool get _isBroadcastOrStudio =>
      sessionType == LiveSessionType.communityBroadcast ||
      sessionType == LiveSessionType.studio;

  bool get canControlSession => _isHost;

  bool get canModerateParticipants => _canModerate;

  bool get canAssignCoHost => _isHost;

  bool get canPromoteViewerToSpeaker => _canModerate && _isBroadcastOrStudio;

  bool get canRequestToSpeak =>
      role == LiveParticipantRole.viewer && _isBroadcastOrStudio;

  bool get canEnableMicrophone => role != LiveParticipantRole.viewer;

  bool get canEnableCamera => role != LiveParticipantRole.viewer;

  bool get canShareScreen =>
      _canModerate && sessionType == LiveSessionType.studio;

  bool get canEndSession => _isHost;

  bool _hasDistinctParticipantIds({
    required String actorParticipantId,
    required String targetParticipantId,
  }) {
    final actorId = actorParticipantId.trim();
    final targetId = targetParticipantId.trim();

    return actorId.isNotEmpty && targetId.isNotEmpty && actorId != targetId;
  }

  /// Le host peut retirer tout participant sauf lui-même.
  /// Le co-host peut retirer speaker et viewer, mais pas host/co-host.
  bool canRemoveParticipant({
    required String actorParticipantId,
    required String targetParticipantId,
    required LiveParticipantRole targetRole,
  }) {
    if (!_hasDistinctParticipantIds(
      actorParticipantId: actorParticipantId,
      targetParticipantId: targetParticipantId,
    )) {
      return false;
    }

    if (!_canModerate || targetRole == LiveParticipantRole.host) {
      return false;
    }

    if (_isCoHost && targetRole == LiveParticipantRole.coHost) {
      return false;
    }

    return true;
  }

  /// Vérifie si le rôle d'un participant peut être modifié.
  ///
  /// Le backend reste l'autorité finale pour cette opération.
  bool canChangeParticipantRole({
    required String actorParticipantId,
    required String targetParticipantId,
    required LiveParticipantRole targetRole,
    required LiveParticipantRole newRole,
  }) {
    if (!_hasDistinctParticipantIds(
          actorParticipantId: actorParticipantId,
          targetParticipantId: targetParticipantId,
        ) ||
        !_canModerate) {
      return false;
    }

    if (targetRole == LiveParticipantRole.host ||
        newRole == LiveParticipantRole.host ||
        targetRole == newRole) {
      return false;
    }

    if (newRole == LiveParticipantRole.coHost) {
      return _isHost &&
          (targetRole == LiveParticipantRole.viewer ||
              targetRole == LiveParticipantRole.speaker);
    }

    if (targetRole == LiveParticipantRole.coHost) {
      return _isHost &&
          (newRole == LiveParticipantRole.speaker ||
              newRole == LiveParticipantRole.viewer);
    }

    if (!_isBroadcastOrStudio) {
      return false;
    }

    if (targetRole == LiveParticipantRole.viewer &&
        newRole == LiveParticipantRole.speaker) {
      return true;
    }

    if (targetRole == LiveParticipantRole.speaker &&
        newRole == LiveParticipantRole.viewer) {
      return true;
    }

    return false;
  }

  /// Le mute est distinct du retrait.
  /// Un viewer n'a pas de source audio active à couper.
  bool canMuteParticipant({
    required String actorParticipantId,
    required String targetParticipantId,
    required LiveParticipantRole targetRole,
  }) {
    if (!_hasDistinctParticipantIds(
      actorParticipantId: actorParticipantId,
      targetParticipantId: targetParticipantId,
    )) {
      return false;
    }

    if (!_canModerate ||
        targetRole == LiveParticipantRole.host ||
        targetRole == LiveParticipantRole.viewer) {
      return false;
    }

    if (_isCoHost && targetRole == LiveParticipantRole.coHost) {
      return false;
    }

    return true;
  }
}
