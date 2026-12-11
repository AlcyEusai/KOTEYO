import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/features/live/domain/live_enums.dart';
import 'package:koteyo/features/live/domain/live_permissions.dart';

void main() {
  group('LivePermissions — contrôle de session', () {
    test('seul le host contrôle et clôture la session', () {
      for (final type in LiveSessionType.values) {
        final host = LivePermissions(
          role: LiveParticipantRole.host,
          sessionType: type,
        );
        final coHost = LivePermissions(
          role: LiveParticipantRole.coHost,
          sessionType: type,
        );
        final speaker = LivePermissions(
          role: LiveParticipantRole.speaker,
          sessionType: type,
        );

        expect(host.canControlSession, isTrue);
        expect(host.canEndSession, isTrue);
        expect(coHost.canControlSession, isFalse);
        expect(coHost.canEndSession, isFalse);
        expect(speaker.canControlSession, isFalse);
        expect(speaker.canEndSession, isFalse);
      }
    });

    test('seul le host attribue le rôle co-host', () {
      expect(
        const LivePermissions(
          role: LiveParticipantRole.host,
          sessionType: LiveSessionType.studio,
        ).canAssignCoHost,
        isTrue,
      );

      expect(
        const LivePermissions(
          role: LiveParticipantRole.coHost,
          sessionType: LiveSessionType.studio,
        ).canAssignCoHost,
        isFalse,
      );
    });
  });

  group('LivePermissions — médias personnels', () {
    test('host, co-host et speaker peuvent activer leurs médias', () {
      for (final role in [
        LiveParticipantRole.host,
        LiveParticipantRole.coHost,
        LiveParticipantRole.speaker,
      ]) {
        final permissions = LivePermissions(
          role: role,
          sessionType: LiveSessionType.groupCall,
        );

        expect(permissions.canEnableMicrophone, isTrue);
        expect(permissions.canEnableCamera, isTrue);
      }
    });

    test('viewer ne peut jamais activer micro ou caméra', () {
      for (final type in LiveSessionType.values) {
        final viewer = LivePermissions(
          role: LiveParticipantRole.viewer,
          sessionType: type,
        );

        expect(viewer.canEnableMicrophone, isFalse);
        expect(viewer.canEnableCamera, isFalse);
      }
    });
  });

  group('LivePermissions — diffusion communautaire', () {
    test(
      'viewer peut demander la parole uniquement en community broadcast',
      () {
        final viewer = LivePermissions(
          role: LiveParticipantRole.viewer,
          sessionType: LiveSessionType.communityBroadcast,
        );

        expect(viewer.canRequestToSpeak, isTrue);
      },
    );

    test(
      'viewer ne peut pas demander la parole dans les appels privés et groupes',
      () {
        for (final type in [
          LiveSessionType.privateCall,
          LiveSessionType.groupCall,
        ]) {
          final viewer = LivePermissions(
            role: LiveParticipantRole.viewer,
            sessionType: type,
          );

          expect(viewer.canRequestToSpeak, isFalse);
        }
      },
    );

    test(
      'host et co-host peuvent promouvoir un viewer en diffusion ou Studio',
      () {
        for (final role in [
          LiveParticipantRole.host,
          LiveParticipantRole.coHost,
        ]) {
          for (final type in [
            LiveSessionType.communityBroadcast,
            LiveSessionType.studio,
          ]) {
            final permissions = LivePermissions(role: role, sessionType: type);

            expect(permissions.canPromoteViewerToSpeaker, isTrue);
          }
        }
      },
    );

    test('les autres rôles et modes ne permettent pas cette promotion', () {
      for (final role in [
        LiveParticipantRole.speaker,
        LiveParticipantRole.viewer,
      ]) {
        for (final type in LiveSessionType.values) {
          final permissions = LivePermissions(role: role, sessionType: type);

          expect(permissions.canPromoteViewerToSpeaker, isFalse);
        }
      }

      for (final type in [
        LiveSessionType.privateCall,
        LiveSessionType.groupCall,
      ]) {
        final host = LivePermissions(
          role: LiveParticipantRole.host,
          sessionType: type,
        );

        expect(host.canPromoteViewerToSpeaker, isFalse);
      }
    });
  });

  group('LivePermissions — partage d’écran', () {
    test('seuls host et co-host partagent leur écran en Studio', () {
      for (final role in [
        LiveParticipantRole.host,
        LiveParticipantRole.coHost,
      ]) {
        expect(
          LivePermissions(
            role: role,
            sessionType: LiveSessionType.studio,
          ).canShareScreen,
          isTrue,
        );
      }
    });

    test('le partage d’écran est interdit hors Studio et aux autres rôles', () {
      for (final type in [
        LiveSessionType.privateCall,
        LiveSessionType.groupCall,
        LiveSessionType.communityBroadcast,
      ]) {
        expect(
          LivePermissions(
            role: LiveParticipantRole.host,
            sessionType: type,
          ).canShareScreen,
          isFalse,
        );
      }

      for (final role in [
        LiveParticipantRole.speaker,
        LiveParticipantRole.viewer,
      ]) {
        expect(
          LivePermissions(
            role: role,
            sessionType: LiveSessionType.studio,
          ).canShareScreen,
          isFalse,
        );
      }
    });
  });

  group('LivePermissions — modération', () {
    test('host peut retirer un co-host, speaker ou viewer', () {
      const host = LivePermissions(
        role: LiveParticipantRole.host,
        sessionType: LiveSessionType.communityBroadcast,
      );

      expect(
        host.canRemoveParticipant(
          actorParticipantId: 'moderator-1',
          targetParticipantId: 'participant-2',
          targetRole: LiveParticipantRole.coHost,
        ),
        isTrue,
      );
      expect(
        host.canRemoveParticipant(
          actorParticipantId: 'moderator-1',
          targetParticipantId: 'participant-2',
          targetRole: LiveParticipantRole.speaker,
        ),
        isTrue,
      );
      expect(
        host.canRemoveParticipant(
          actorParticipantId: 'moderator-1',
          targetParticipantId: 'participant-2',
          targetRole: LiveParticipantRole.viewer,
        ),
        isTrue,
      );
    });

    test('personne ne peut retirer le host', () {
      for (final role in LiveParticipantRole.values) {
        final permissions = LivePermissions(
          role: role,
          sessionType: LiveSessionType.communityBroadcast,
        );

        expect(
          permissions.canRemoveParticipant(
            actorParticipantId: 'moderator-1',
            targetParticipantId: 'participant-2',
            targetRole: LiveParticipantRole.host,
          ),
          isFalse,
        );
      }
    });

    test('co-host ne peut pas retirer un autre co-host', () {
      const coHost = LivePermissions(
        role: LiveParticipantRole.coHost,
        sessionType: LiveSessionType.communityBroadcast,
      );

      expect(
        coHost.canRemoveParticipant(
          actorParticipantId: 'moderator-1',
          targetParticipantId: 'participant-2',
          targetRole: LiveParticipantRole.coHost,
        ),
        isFalse,
      );
      expect(
        coHost.canRemoveParticipant(
          actorParticipantId: 'moderator-1',
          targetParticipantId: 'participant-2',
          targetRole: LiveParticipantRole.speaker,
        ),
        isTrue,
      );
      expect(
        coHost.canRemoveParticipant(
          actorParticipantId: 'moderator-1',
          targetParticipantId: 'participant-2',
          targetRole: LiveParticipantRole.viewer,
        ),
        isTrue,
      );
    });

    test('speaker et viewer ne peuvent pas modérer les participants', () {
      for (final role in [
        LiveParticipantRole.speaker,
        LiveParticipantRole.viewer,
      ]) {
        final permissions = LivePermissions(
          role: role,
          sessionType: LiveSessionType.communityBroadcast,
        );

        expect(permissions.canModerateParticipants, isFalse);
        expect(
          permissions.canRemoveParticipant(
            actorParticipantId: 'moderator-1',
            targetParticipantId: 'participant-2',
            targetRole: LiveParticipantRole.viewer,
          ),
          isFalse,
        );
        expect(
          permissions.canMuteParticipant(
            actorParticipantId: 'moderator-1',
            targetParticipantId: 'participant-2',
            targetRole: LiveParticipantRole.speaker,
          ),
          isFalse,
        );
      }
    });
  });

  group('LivePermissions — demandes de parole en Studio', () {
    test('viewer peut demander la parole en Studio', () {
      const viewer = LivePermissions(
        role: LiveParticipantRole.viewer,
        sessionType: LiveSessionType.studio,
      );

      expect(viewer.canRequestToSpeak, isTrue);
      expect(viewer.canEnableMicrophone, isFalse);
      expect(viewer.canEnableCamera, isFalse);
    });

    test('speaker et host ne font pas de demande de parole', () {
      for (final role in [
        LiveParticipantRole.host,
        LiveParticipantRole.coHost,
        LiveParticipantRole.speaker,
      ]) {
        final permissions = LivePermissions(
          role: role,
          sessionType: LiveSessionType.studio,
        );

        expect(permissions.canRequestToSpeak, isFalse);
      }
    });
  });

  group('LivePermissions — distinction mute et retrait', () {
    test('host peut muter co-host et speaker sans les retirer', () {
      const host = LivePermissions(
        role: LiveParticipantRole.host,
        sessionType: LiveSessionType.studio,
      );

      for (final target in [
        LiveParticipantRole.coHost,
        LiveParticipantRole.speaker,
      ]) {
        expect(
          host.canMuteParticipant(
            actorParticipantId: 'moderator-1',
            targetParticipantId: 'participant-2',
            targetRole: target,
          ),
          isTrue,
        );
        expect(
          host.canRemoveParticipant(
            actorParticipantId: 'moderator-1',
            targetParticipantId: 'participant-2',
            targetRole: target,
          ),
          isTrue,
        );
      }
    });

    test('co-host peut muter un speaker mais pas un autre co-host', () {
      const coHost = LivePermissions(
        role: LiveParticipantRole.coHost,
        sessionType: LiveSessionType.studio,
      );

      expect(
        coHost.canMuteParticipant(
          actorParticipantId: 'moderator-1',
          targetParticipantId: 'participant-2',
          targetRole: LiveParticipantRole.speaker,
        ),
        isTrue,
      );
      expect(
        coHost.canMuteParticipant(
          actorParticipantId: 'moderator-1',
          targetParticipantId: 'participant-2',
          targetRole: LiveParticipantRole.coHost,
        ),
        isFalse,
      );
      expect(
        coHost.canMuteParticipant(
          actorParticipantId: 'moderator-1',
          targetParticipantId: 'participant-2',
          targetRole: LiveParticipantRole.host,
        ),
        isFalse,
      );
    });

    test('un viewer ne peut pas être muté comme source audio', () {
      const host = LivePermissions(
        role: LiveParticipantRole.host,
        sessionType: LiveSessionType.communityBroadcast,
      );

      expect(
        host.canMuteParticipant(
          actorParticipantId: 'moderator-1',
          targetParticipantId: 'participant-2',
          targetRole: LiveParticipantRole.viewer,
        ),
        isFalse,
      );
      expect(
        host.canRemoveParticipant(
          actorParticipantId: 'moderator-1',
          targetParticipantId: 'participant-2',
          targetRole: LiveParticipantRole.viewer,
        ),
        isTrue,
      );
    });

    test('speaker et viewer ne peuvent ni muter ni retirer', () {
      for (final role in [
        LiveParticipantRole.speaker,
        LiveParticipantRole.viewer,
      ]) {
        final permissions = LivePermissions(
          role: role,
          sessionType: LiveSessionType.studio,
        );

        expect(
          permissions.canMuteParticipant(
            actorParticipantId: 'moderator-1',
            targetParticipantId: 'participant-2',
            targetRole: LiveParticipantRole.speaker,
          ),
          isFalse,
        );
        expect(
          permissions.canRemoveParticipant(
            actorParticipantId: 'moderator-1',
            targetParticipantId: 'participant-2',
            targetRole: LiveParticipantRole.viewer,
          ),
          isFalse,
        );
      }
    });
  });

  group('LivePermissions — transitions de rôles', () {
    test('host peut nommer viewer et speaker comme co-host', () {
      const host = LivePermissions(
        role: LiveParticipantRole.host,
        sessionType: LiveSessionType.privateCall,
      );

      for (final source in [
        LiveParticipantRole.viewer,
        LiveParticipantRole.speaker,
      ]) {
        expect(
          host.canChangeParticipantRole(
            actorParticipantId: 'moderator-test',
            targetParticipantId: 'participant-test',
            targetRole: source,
            newRole: LiveParticipantRole.coHost,
          ),
          isTrue,
        );
      }
    });

    test('co-host ne peut pas nommer un autre co-host', () {
      const coHost = LivePermissions(
        role: LiveParticipantRole.coHost,
        sessionType: LiveSessionType.studio,
      );

      expect(
        coHost.canChangeParticipantRole(
          actorParticipantId: 'moderator-test',
          targetParticipantId: 'participant-test',
          targetRole: LiveParticipantRole.viewer,
          newRole: LiveParticipantRole.coHost,
        ),
        isFalse,
      );
    });

    test('host et co-host peuvent promouvoir viewer en speaker en Studio', () {
      for (final role in [
        LiveParticipantRole.host,
        LiveParticipantRole.coHost,
      ]) {
        final permissions = LivePermissions(
          role: role,
          sessionType: LiveSessionType.studio,
        );

        expect(
          permissions.canChangeParticipantRole(
            actorParticipantId: 'moderator-test',
            targetParticipantId: 'participant-test',
            targetRole: LiveParticipantRole.viewer,
            newRole: LiveParticipantRole.speaker,
          ),
          isTrue,
        );
      }
    });

    test(
      'host et co-host peuvent rétrograder speaker en viewer en diffusion',
      () {
        for (final role in [
          LiveParticipantRole.host,
          LiveParticipantRole.coHost,
        ]) {
          final permissions = LivePermissions(
            role: role,
            sessionType: LiveSessionType.communityBroadcast,
          );

          expect(
            permissions.canChangeParticipantRole(
              actorParticipantId: 'moderator-test',
              targetParticipantId: 'participant-test',
              targetRole: LiveParticipantRole.speaker,
              newRole: LiveParticipantRole.viewer,
            ),
            isTrue,
          );
        }
      },
    );

    test('seul le host peut rétrograder un co-host', () {
      const host = LivePermissions(
        role: LiveParticipantRole.host,
        sessionType: LiveSessionType.studio,
      );
      const coHost = LivePermissions(
        role: LiveParticipantRole.coHost,
        sessionType: LiveSessionType.studio,
      );

      for (final destination in [
        LiveParticipantRole.speaker,
        LiveParticipantRole.viewer,
      ]) {
        expect(
          host.canChangeParticipantRole(
            actorParticipantId: 'moderator-test',
            targetParticipantId: 'participant-test',
            targetRole: LiveParticipantRole.coHost,
            newRole: destination,
          ),
          isTrue,
        );

        expect(
          coHost.canChangeParticipantRole(
            actorParticipantId: 'moderator-test',
            targetParticipantId: 'participant-test',
            targetRole: LiveParticipantRole.coHost,
            newRole: destination,
          ),
          isFalse,
        );
      }
    });

    test('aucun modérateur ne peut modifier le rôle du host', () {
      for (final role in [
        LiveParticipantRole.host,
        LiveParticipantRole.coHost,
      ]) {
        final permissions = LivePermissions(
          role: role,
          sessionType: LiveSessionType.studio,
        );

        expect(
          permissions.canChangeParticipantRole(
            actorParticipantId: 'moderator-test',
            targetParticipantId: 'participant-test',
            targetRole: LiveParticipantRole.host,
            newRole: LiveParticipantRole.viewer,
          ),
          isFalse,
        );
      }
    });

    test('un participant ne peut pas modifier son propre rôle', () {
      const host = LivePermissions(
        role: LiveParticipantRole.host,
        sessionType: LiveSessionType.studio,
      );

      expect(
        host.canChangeParticipantRole(
          targetRole: LiveParticipantRole.viewer,
          newRole: LiveParticipantRole.speaker,
          actorParticipantId: 'participant',
          targetParticipantId: 'participant',
        ),
        isFalse,
      );
    });

    test('les changements viewer speaker sont interdits dans les appels', () {
      for (final type in [
        LiveSessionType.privateCall,
        LiveSessionType.groupCall,
      ]) {
        const roles = [LiveParticipantRole.host, LiveParticipantRole.coHost];

        for (final role in roles) {
          final permissions = LivePermissions(role: role, sessionType: type);

          expect(
            permissions.canChangeParticipantRole(
              actorParticipantId: 'moderator-test',
              targetParticipantId: 'participant-test',
              targetRole: LiveParticipantRole.viewer,
              newRole: LiveParticipantRole.speaker,
            ),
            isFalse,
          );

          expect(
            permissions.canChangeParticipantRole(
              actorParticipantId: 'moderator-test',
              targetParticipantId: 'participant-test',
              targetRole: LiveParticipantRole.speaker,
              newRole: LiveParticipantRole.viewer,
            ),
            isFalse,
          );
        }
      }
    });

    test('les rôles speaker et viewer ne peuvent pas modérer', () {
      for (final role in [
        LiveParticipantRole.speaker,
        LiveParticipantRole.viewer,
      ]) {
        final permissions = LivePermissions(
          role: role,
          sessionType: LiveSessionType.studio,
        );

        expect(
          permissions.canChangeParticipantRole(
            actorParticipantId: 'moderator-test',
            targetParticipantId: 'participant-test',
            targetRole: LiveParticipantRole.viewer,
            newRole: LiveParticipantRole.speaker,
          ),
          isFalse,
        );
      }
    });

    test('aucune transition ne peut attribuer le rôle host', () {
      const host = LivePermissions(
        role: LiveParticipantRole.host,
        sessionType: LiveSessionType.studio,
      );

      expect(
        host.canChangeParticipantRole(
          actorParticipantId: 'moderator-test',
          targetParticipantId: 'participant-test',
          targetRole: LiveParticipantRole.viewer,
          newRole: LiveParticipantRole.host,
        ),
        isFalse,
      );
    });
  });

  group('LivePermissions — validation des identifiants', () {
    const host = LivePermissions(
      role: LiveParticipantRole.host,
      sessionType: LiveSessionType.studio,
    );

    test('identifiants distincts autorisent une transition valide', () {
      expect(
        host.canChangeParticipantRole(
          actorParticipantId: 'host-01',
          targetParticipantId: 'viewer-02',
          targetRole: LiveParticipantRole.viewer,
          newRole: LiveParticipantRole.speaker,
        ),
        isTrue,
      );
    });

    test('identifiants identiques interdisent la modification de son rôle', () {
      expect(
        host.canChangeParticipantRole(
          actorParticipantId: 'participant-01',
          targetParticipantId: ' participant-01 ',
          targetRole: LiveParticipantRole.viewer,
          newRole: LiveParticipantRole.speaker,
        ),
        isFalse,
      );
    });

    test("les identifiants vides ou espaces sont refuses", () {
      for (final ids in [
        ('', 'viewer-02'),
        ('host-01', ''),
        ('   ', 'viewer-02'),
        ('host-01', '   '),
      ]) {
        expect(
          host.canChangeParticipantRole(
            actorParticipantId: ids.$1,
            targetParticipantId: ids.$2,
            targetRole: LiveParticipantRole.viewer,
            newRole: LiveParticipantRole.speaker,
          ),
          isFalse,
        );
      }
    });
  });

  group('LivePermissions — identité des actions de modération', () {
    const host = LivePermissions(
      role: LiveParticipantRole.host,
      sessionType: LiveSessionType.communityBroadcast,
    );

    test('refuse le retrait de soi-même', () {
      expect(
        host.canRemoveParticipant(
          actorParticipantId: 'participant-1',
          targetParticipantId: 'participant-1',
          targetRole: LiveParticipantRole.speaker,
        ),
        isFalse,
      );
    });

    test('refuse le mute de soi-même', () {
      expect(
        host.canMuteParticipant(
          actorParticipantId: 'participant-1',
          targetParticipantId: 'participant-1',
          targetRole: LiveParticipantRole.speaker,
        ),
        isFalse,
      );
    });

    test('refuse les identifiants vides ou composés d espaces', () {
      for (final ids in [
        ('', 'participant-2'),
        ('participant-1', ''),
        ('   ', 'participant-2'),
        ('participant-1', '   '),
      ]) {
        expect(
          host.canRemoveParticipant(
            actorParticipantId: ids.$1,
            targetParticipantId: ids.$2,
            targetRole: LiveParticipantRole.viewer,
          ),
          isFalse,
        );

        expect(
          host.canMuteParticipant(
            actorParticipantId: ids.$1,
            targetParticipantId: ids.$2,
            targetRole: LiveParticipantRole.speaker,
          ),
          isFalse,
        );
      }
    });

    test('autorise un host à modérer un autre participant', () {
      expect(
        host.canRemoveParticipant(
          actorParticipantId: 'host-1',
          targetParticipantId: 'speaker-2',
          targetRole: LiveParticipantRole.speaker,
        ),
        isTrue,
      );

      expect(
        host.canMuteParticipant(
          actorParticipantId: 'host-1',
          targetParticipantId: 'speaker-2',
          targetRole: LiveParticipantRole.speaker,
        ),
        isTrue,
      );
    });
  });
}
