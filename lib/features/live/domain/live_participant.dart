import 'live_enums.dart';

/// Représente un participant d'une session KOTEYO LIVE.
class LiveParticipant {
  factory LiveParticipant({
    required String id,
    required String displayName,
    required LiveParticipantRole role,
    required DateTime joinedAt,
    bool isLocal = false,
    bool isSpeaking = false,
    bool isMicrophoneEnabled = false,
    bool isCameraEnabled = false,
    bool isScreenSharing = false,
  }) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Identifiant obligatoire.');
    }

    if (displayName.trim().isEmpty) {
      throw ArgumentError.value(
        displayName,
        'displayName',
        'Nom du participant obligatoire.',
      );
    }

    return LiveParticipant._(
      id: id.trim(),
      displayName: displayName.trim(),
      role: role,
      joinedAt: joinedAt,
      isLocal: isLocal,
      isSpeaking: isSpeaking,
      isMicrophoneEnabled: isMicrophoneEnabled,
      isCameraEnabled: isCameraEnabled,
      isScreenSharing: isScreenSharing,
    );
  }

  const LiveParticipant._({
    required this.id,
    required this.displayName,
    required this.role,
    required this.joinedAt,
    required this.isLocal,
    required this.isSpeaking,
    required this.isMicrophoneEnabled,
    required this.isCameraEnabled,
    required this.isScreenSharing,
  });

  final String id;
  final String displayName;
  final LiveParticipantRole role;
  final DateTime joinedAt;

  final bool isLocal;
  final bool isSpeaking;
  final bool isMicrophoneEnabled;
  final bool isCameraEnabled;
  final bool isScreenSharing;

  LiveParticipant copyWith({
    String? displayName,
    LiveParticipantRole? role,
    bool? isLocal,
    bool? isSpeaking,
    bool? isMicrophoneEnabled,
    bool? isCameraEnabled,
    bool? isScreenSharing,
  }) {
    return LiveParticipant(
      id: id,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      joinedAt: joinedAt,
      isLocal: isLocal ?? this.isLocal,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      isMicrophoneEnabled: isMicrophoneEnabled ?? this.isMicrophoneEnabled,
      isCameraEnabled: isCameraEnabled ?? this.isCameraEnabled,
      isScreenSharing: isScreenSharing ?? this.isScreenSharing,
    );
  }
}
