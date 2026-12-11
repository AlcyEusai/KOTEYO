import 'live_enums.dart';
import 'live_media_options.dart';
import 'live_participant.dart';

/// Modèle indépendant de LiveKit, du réseau et de Flutter.
class LiveSession {
  factory LiveSession({
    required String id,
    required LiveSessionType type,
    required LiveSessionStatus status,
    required String localParticipantId,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? title,
    DateTime? endedAt,
    List<LiveParticipant> participants = const [],
    LiveMediaOptions mediaOptions = const LiveMediaOptions(),
  }) {
    final normalizedId = id.trim();
    final normalizedLocalId = localParticipantId.trim();

    if (normalizedId.isEmpty) {
      throw ArgumentError.value(id, 'id', 'Identifiant obligatoire.');
    }

    if (normalizedLocalId.isEmpty) {
      throw ArgumentError.value(
        localParticipantId,
        'localParticipantId',
        'Identifiant du participant local obligatoire.',
      );
    }

    if (updatedAt.isBefore(createdAt)) {
      throw ArgumentError.value(
        updatedAt,
        'updatedAt',
        'La date de mise à jour ne peut précéder la création.',
      );
    }

    if ((status == LiveSessionStatus.ended) != (endedAt != null)) {
      throw ArgumentError(
        'Une session terminée doit avoir endedAt, et une session non terminée ne doit pas en avoir.',
      );
    }

    if (endedAt != null &&
        (endedAt.isBefore(createdAt) || endedAt.isAfter(updatedAt))) {
      throw ArgumentError.value(
        endedAt,
        'endedAt',
        'La date de fin doit être comprise entre création et mise à jour.',
      );
    }

    if (title != null && title.trim().isEmpty) {
      throw ArgumentError.value(
        title,
        'title',
        'Un titre renseigné ne peut pas être vide.',
      );
    }

    final participantIds = participants.map((p) => p.id).toSet();

    if (participantIds.length != participants.length) {
      throw ArgumentError(
        'Les identifiants des participants doivent être uniques.',
      );
    }

    final localParticipants = participants
        .where((participant) => participant.isLocal)
        .toList();

    if (localParticipants.length != 1 ||
        localParticipants.single.id != normalizedLocalId) {
      throw ArgumentError(
        'La session doit contenir exactement un participant local correspondant à localParticipantId.',
      );
    }

    if (!participantIds.contains(normalizedLocalId)) {
      throw ArgumentError('Le participant local doit appartenir à la session.');
    }

    return LiveSession._(
      id: normalizedId,
      type: type,
      status: status,
      localParticipantId: normalizedLocalId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      title: title?.trim(),
      endedAt: endedAt,
      participants: List.unmodifiable(participants),
      mediaOptions: mediaOptions,
    );
  }

  const LiveSession._({
    required this.id,
    required this.type,
    required this.status,
    required this.localParticipantId,
    required this.createdAt,
    required this.updatedAt,
    required this.participants,
    required this.mediaOptions,
    this.title,
    this.endedAt,
  });

  final String id;
  final LiveSessionType type;
  final LiveSessionStatus status;
  final String localParticipantId;

  final String? title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? endedAt;

  final List<LiveParticipant> participants;
  final LiveMediaOptions mediaOptions;

  LiveParticipant? get localParticipant {
    for (final participant in participants) {
      if (participant.id == localParticipantId) {
        return participant;
      }
    }
    return null;
  }

  int get participantCount => participants.length;

  bool get isActive => status == LiveSessionStatus.connected;

  LiveSession copyWith({
    LiveSessionType? type,
    LiveSessionStatus? status,
    String? title,
    bool clearTitle = false,
    DateTime? updatedAt,
    DateTime? endedAt,
    bool clearEndedAt = false,
    List<LiveParticipant>? participants,
    LiveMediaOptions? mediaOptions,
  }) {
    if (clearTitle && title != null) {
      throw ArgumentError('Ne pas fournir title et clearTitle simultanément.');
    }

    if (clearEndedAt && endedAt != null) {
      throw ArgumentError(
        'Ne pas fournir endedAt et clearEndedAt simultanément.',
      );
    }

    return LiveSession(
      id: id,
      type: type ?? this.type,
      status: status ?? this.status,
      localParticipantId: localParticipantId,
      title: clearTitle ? null : (title ?? this.title),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      endedAt: clearEndedAt ? null : (endedAt ?? this.endedAt),
      participants: participants ?? this.participants,
      mediaOptions: mediaOptions ?? this.mediaOptions,
    );
  }
}
