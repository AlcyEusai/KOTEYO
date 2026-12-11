import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/features/live/domain/live_enums.dart';
import 'package:koteyo/features/live/domain/live_media_options.dart';
import 'package:koteyo/features/live/domain/live_participant.dart';
import 'package:koteyo/features/live/domain/live_session.dart';

void main() {
  final joinedAt = DateTime.utc(2026, 12, 9, 16);

  final participant = LiveParticipant(
    id: 'participant-1',
    displayName: 'Utilisateur test',
    role: LiveParticipantRole.host,
    joinedAt: joinedAt,
    isLocal: true,
  );

  LiveSession createSession({
    String id = 'session-test',
    LiveSessionStatus status = LiveSessionStatus.connected,
    String? title,
    DateTime? endedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<LiveParticipant>? participants,
    String? localParticipantId,
  }) {
    return LiveSession(
      id: id,
      type: LiveSessionType.privateCall,
      status: status,
      localParticipantId: localParticipantId ?? participant.id,
      createdAt: createdAt ?? joinedAt,
      updatedAt: updatedAt ?? joinedAt,
      title: title,
      endedAt: endedAt,
      participants: participants ?? [participant],
    );
  }

  group('LiveParticipant', () {
    test('copie les valeurs sans modifier le participant initial', () {
      final updated = participant.copyWith(isMicrophoneEnabled: true);

      expect(updated.isMicrophoneEnabled, isTrue);
      expect(participant.isMicrophoneEnabled, isFalse);
      expect(updated.id, participant.id);
    });

    test('refuse un identifiant vide ou composé d espaces', () {
      for (final id in ['', '   ']) {
        expect(
          () => LiveParticipant(
            id: id,
            displayName: 'Utilisateur',
            role: LiveParticipantRole.viewer,
            joinedAt: joinedAt,
          ),
          throwsArgumentError,
        );
      }
    });

    test('refuse un nom vide ou composé d espaces', () {
      for (final name in ['', '   ']) {
        expect(
          () => LiveParticipant(
            id: 'participant-x',
            displayName: name,
            role: LiveParticipantRole.viewer,
            joinedAt: joinedAt,
          ),
          throwsArgumentError,
        );
      }
    });

    test('normalise les espaces autour de l identifiant et du nom', () {
      final value = LiveParticipant(
        id: ' participant-x ',
        displayName: ' Utilisateur ',
        role: LiveParticipantRole.viewer,
        joinedAt: joinedAt,
      );

      expect(value.id, 'participant-x');
      expect(value.displayName, 'Utilisateur');
    });
  });

  group('LiveMediaOptions', () {
    test('utilise des valeurs par défaut prudentes', () {
      const options = LiveMediaOptions();

      expect(options.microphoneEnabled, isFalse);
      expect(options.cameraEnabled, isFalse);
      expect(options.screenShareEnabled, isFalse);
      expect(options.noiseSuppressionEnabled, isTrue);
      expect(options.echoCancellationEnabled, isTrue);
    });

    test('permet de modifier les options sans effet de bord', () {
      const initial = LiveMediaOptions();
      final updated = initial.copyWith(
        cameraEnabled: true,
        cameraFacing: LiveCameraFacing.back,
      );

      expect(updated.cameraEnabled, isTrue);
      expect(updated.cameraFacing, LiveCameraFacing.back);
      expect(initial.cameraEnabled, isFalse);
    });
  });

  group('LiveSession', () {
    test('construit une session et identifie le participant local', () {
      final session = createSession();

      expect(session.localParticipant, same(participant));
      expect(session.participantCount, 1);
      expect(session.isActive, isTrue);
    });

    test('refuse un identifiant de session vide', () {
      expect(() => createSession(id: ' '), throwsArgumentError);
    });

    test('refuse un identifiant local vide', () {
      expect(
        () => createSession(localParticipantId: '  '),
        throwsArgumentError,
      );
    });

    test('refuse les identifiants de participants en double', () {
      expect(
        () => createSession(participants: [participant, participant]),
        throwsArgumentError,
      );
    });

    test('exige la présence du participant local', () {
      final other = LiveParticipant(
        id: 'participant-2',
        displayName: 'Autre utilisateur',
        role: LiveParticipantRole.viewer,
        joinedAt: joinedAt,
      );

      expect(() => createSession(participants: [other]), throwsArgumentError);
    });

    test('refuse une date de mise à jour antérieure à la création', () {
      expect(
        () => createSession(
          createdAt: joinedAt,
          updatedAt: joinedAt.subtract(const Duration(seconds: 1)),
        ),
        throwsArgumentError,
      );
    });

    test('refuse une date de fin hors de la période de session', () {
      expect(
        () => createSession(
          endedAt: joinedAt.add(const Duration(seconds: 2)),
          updatedAt: joinedAt.add(const Duration(seconds: 1)),
        ),
        throwsArgumentError,
      );
    });

    test('refuse un titre composé uniquement d espaces', () {
      expect(() => createSession(title: '   '), throwsArgumentError);
    });

    test('protège la liste des participants contre les modifications', () {
      final session = createSession();

      expect(
        () => session.participants.add(participant),
        throwsUnsupportedError,
      );
    });

    test('copyWith conserve les informations immuables', () {
      final session = createSession(status: LiveSessionStatus.connecting);

      final updated = session.copyWith(status: LiveSessionStatus.connected);

      expect(updated.status, LiveSessionStatus.connected);
      expect(updated.id, session.id);
      expect(updated.createdAt, session.createdAt);
      expect(session.status, LiveSessionStatus.connecting);
    });

    test('copyWith peut effacer un titre facultatif', () {
      final session = createSession(title: 'Appel privé');

      final updated = session.copyWith(clearTitle: true);

      expect(updated.title, isNull);
      expect(session.title, 'Appel privé');
    });

    test('copyWith peut effacer la date de fin', () {
      final end = joinedAt.add(const Duration(minutes: 2));
      final session = createSession(
        status: LiveSessionStatus.ended,
        endedAt: end,
        updatedAt: end,
      );

      final updated = session.copyWith(
        status: LiveSessionStatus.connected,
        clearEndedAt: true,
      );

      expect(updated.endedAt, isNull);
      expect(updated.status, LiveSessionStatus.connected);
      expect(session.endedAt, end);
    });

    test('copyWith refuse les instructions de suppression contradictoires', () {
      final session = createSession(title: 'Appel');

      expect(
        () => session.copyWith(title: 'Nouveau titre', clearTitle: true),
        throwsArgumentError,
      );

      expect(
        () => session.copyWith(endedAt: joinedAt, clearEndedAt: true),
        throwsArgumentError,
      );
    });
  });

  group('LiveSession — invariants renforcés', () {
    test('refuse une session terminée sans date de fin', () {
      expect(
        () => createSession(status: LiveSessionStatus.ended),
        throwsArgumentError,
      );
    });

    test('refuse une date de fin sur une session non terminée', () {
      expect(
        () => createSession(
          status: LiveSessionStatus.connected,
          endedAt: joinedAt,
          updatedAt: joinedAt,
        ),
        throwsArgumentError,
      );
    });

    test('accepte une session terminée avec une date cohérente', () {
      final end = joinedAt.add(const Duration(minutes: 1));

      final session = createSession(
        status: LiveSessionStatus.ended,
        endedAt: end,
        updatedAt: end,
      );

      expect(session.status, LiveSessionStatus.ended);
      expect(session.endedAt, end);
    });

    test('refuse un participant local absent du marqueur isLocal', () {
      final nonLocal = LiveParticipant(
        id: participant.id,
        displayName: participant.displayName,
        role: participant.role,
        joinedAt: participant.joinedAt,
        isLocal: false,
      );

      expect(
        () => createSession(participants: [nonLocal]),
        throwsArgumentError,
      );
    });

    test('refuse plusieurs participants marqués comme locaux', () {
      final secondLocal = LiveParticipant(
        id: 'participant-2',
        displayName: 'Second participant',
        role: LiveParticipantRole.viewer,
        joinedAt: joinedAt,
        isLocal: true,
      );

      expect(
        () => createSession(participants: [participant, secondLocal]),
        throwsArgumentError,
      );
    });

    test('refuse un marqueur local associé au mauvais identifiant', () {
      final wrongLocal = LiveParticipant(
        id: 'participant-2',
        displayName: 'Autre utilisateur',
        role: LiveParticipantRole.viewer,
        joinedAt: joinedAt,
        isLocal: true,
      );

      final nonLocal = LiveParticipant(
        id: participant.id,
        displayName: participant.displayName,
        role: participant.role,
        joinedAt: participant.joinedAt,
        isLocal: false,
      );

      expect(
        () => createSession(participants: [nonLocal, wrongLocal]),
        throwsArgumentError,
      );
    });
  });
}
