import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/core/theme/koteyo_theme.dart';
import 'package:koteyo/widgets/video_player_widget.dart';
import 'package:video_player/video_player.dart';

/// Faux contrôleur : aucune plateforme n'est sollicitée.
class FakeVideoController extends VideoPlayerController {
  FakeVideoController({
    this.failInit = false,
    this.initializeGate,
    this.failDispose = false,
    this.failPlay = false,
    this.failPause = false,
    this.failVolume = false,
  }) : super.file(File('fake_video.mp4'));

  final bool failInit;
  final Completer<void>? initializeGate;
  final bool failDispose;
  final bool failPlay;
  final bool failPause;
  bool failVolume;

  int playCalls = 0;
  int pauseCalls = 0;
  double? volume;
  bool looping = false;
  bool disposed = false;

  @override
  Future<void> initialize() async {
    if (initializeGate != null) {
      await initializeGate!.future;
    }

    if (failInit) {
      throw Exception('initialisation impossible');
    }

    value = value.copyWith(
      isInitialized: true,
      size: const Size(1920, 1080),
      duration: const Duration(seconds: 12),
    );
  }

  @override
  Future<void> setLooping(bool looping) async => this.looping = looping;

  @override
  Future<void> setVolume(double volume) async {
    if (failVolume) {
      throw StateError('simulated volume failure');
    }
    this.volume = volume;
  }

  @override
  Future<void> play() async {
    playCalls++;
    if (failPlay) {
      throw StateError('simulated play failure');
    }
    value = value.copyWith(isPlaying: true);
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    if (failPause) {
      throw StateError('simulated pause failure');
    }
    value = value.copyWith(isPlaying: false);
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await super.dispose();

    if (failDispose) {
      throw StateError('simulated disposal failure');
    }
  }
}

Widget host(Widget child) => MaterialApp(
  theme: buildKoteyoTheme(),
  home: Scaffold(
    body: Center(child: SizedBox(width: 320, height: 480, child: child)),
  ),
);

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('démarre la lecture, en boucle, avec le son', (tester) async {
    final fake = FakeVideoController();
    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(videoPath: 'a.mp4', controllerFactory: (_) => fake),
      ),
    );
    await settle(tester);

    expect(fake.looping, isTrue);
    expect(fake.volume, 1);
    expect(fake.playCalls, 1);
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
  });

  testWidgets('muted coupe le son', (tester) async {
    final fake = FakeVideoController();
    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(
          videoPath: 'a.mp4',
          muted: true,
          controllerFactory: (_) => fake,
        ),
      ),
    );
    await settle(tester);

    expect(fake.volume, 0);
  });

  testWidgets(
    'une vidéo inactive ne joue pas, puis joue quand elle devient active',
    (tester) async {
      final fake = FakeVideoController();

      Widget player({required bool active}) => host(
        KoteyoVideoPlayer(
          videoPath: 'a.mp4',
          active: active,
          controllerFactory: (_) => fake,
        ),
      );

      await tester.pumpWidget(player(active: false));
      await settle(tester);
      expect(fake.playCalls, 0);

      await tester.pumpWidget(player(active: true));
      await settle(tester);
      expect(fake.playCalls, 1);

      await tester.pumpWidget(player(active: false));
      await settle(tester);
      expect(fake.value.isPlaying, isFalse);
    },
  );

  testWidgets('sans lecture automatique, la vidéo reste en pause', (
    tester,
  ) async {
    final fake = FakeVideoController();
    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(
          videoPath: 'a.mp4',
          autoplay: false,
          controllerFactory: (_) => fake,
        ),
      ),
    );
    await settle(tester);

    expect(fake.playCalls, 0);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });

  testWidgets('un appui met en pause puis relance la lecture', (tester) async {
    final fake = FakeVideoController();
    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(videoPath: 'a.mp4', controllerFactory: (_) => fake),
      ),
    );
    await settle(tester);
    expect(fake.value.isPlaying, isTrue);

    await tester.tap(find.byType(KoteyoVideoPlayer));
    await tester.pump();
    expect(fake.value.isPlaying, isFalse);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    await tester.tap(find.byType(KoteyoVideoPlayer));
    await tester.pump();
    expect(fake.value.isPlaying, isTrue);
  });

  testWidgets('mode paresseux : rien n’est créé avant le premier appui', (
    tester,
  ) async {
    var created = 0;
    final fake = FakeVideoController();

    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(
          videoPath: 'a.mp4',
          lazy: true,
          autoplay: false,
          controllerFactory: (_) {
            created++;
            return fake;
          },
        ),
      ),
    );
    await settle(tester);

    expect(created, 0);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await settle(tester);

    expect(created, 1);
    expect(fake.playCalls, 1);
  });

  testWidgets('échec d’initialisation : message et contrôleur libéré', (
    tester,
  ) async {
    final fake = FakeVideoController(failInit: true);
    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(videoPath: 'a.mp4', controllerFactory: (_) => fake),
      ),
    );
    await settle(tester);

    expect(find.text('Vidéo indisponible'), findsOneWidget);
    expect(fake.disposed, isTrue);
    expect(fake.playCalls, 0);
  });

  testWidgets('le contrôleur est libéré quand le widget quitte l’écran', (
    tester,
  ) async {
    final fake = FakeVideoController();
    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(videoPath: 'a.mp4', controllerFactory: (_) => fake),
      ),
    );
    await settle(tester);
    expect(fake.disposed, isFalse);

    await tester.pumpWidget(host(const SizedBox.shrink()));
    await settle(tester);

    expect(fake.disposed, isTrue);
  });

  testWidgets('une seule vidéo joue à la fois', (tester) async {
    final first = FakeVideoController();
    final second = FakeVideoController();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildKoteyoTheme(),
        home: Scaffold(
          body: Column(
            children: [
              SizedBox(
                width: 200,
                height: 150,
                child: KoteyoVideoPlayer(
                  videoPath: 'a.mp4',
                  controllerFactory: (_) => first,
                ),
              ),
              SizedBox(
                width: 200,
                height: 150,
                child: KoteyoVideoPlayer(
                  videoPath: 'b.mp4',
                  controllerFactory: (_) => second,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await settle(tester);

    expect(first.value.isPlaying, isFalse);
    expect(second.value.isPlaying, isTrue);
  });
  testWidgets('an old initialization cannot replace a new video', (
    tester,
  ) async {
    final oldGate = Completer<void>();
    final oldController = FakeVideoController(initializeGate: oldGate);
    final newController = FakeVideoController();

    Widget player(String path) => host(
      KoteyoVideoPlayer(
        videoPath: path,
        controllerFactory: (requestedPath) {
          return requestedPath == 'old.mp4' ? oldController : newController;
        },
      ),
    );

    await tester.pumpWidget(player('old.mp4'));
    await tester.pump();

    await tester.pumpWidget(player('new.mp4'));
    await settle(tester);

    expect(newController.playCalls, 1);
    expect(oldController.disposed, isFalse);

    oldGate.complete();
    await settle(tester);

    expect(oldController.disposed, isTrue);
    expect(newController.disposed, isFalse);
    expect(newController.value.isPlaying, isTrue);
  });

  testWidgets('pending initialization is disposed after widget removal', (
    tester,
  ) async {
    final gate = Completer<void>();
    final fake = FakeVideoController(initializeGate: gate);

    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(
          videoPath: 'pending.mp4',
          controllerFactory: (_) => fake,
        ),
      ),
    );

    await tester.pump();

    await tester.pumpWidget(host(const SizedBox.shrink()));

    gate.complete();
    await settle(tester);

    expect(fake.disposed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('synchronous factory failure displays unavailable message', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(
          videoPath: 'broken.mp4',
          controllerFactory: (_) {
            throw StateError('factory failure');
          },
        ),
      ),
    );

    await settle(tester);

    expect(find.text('Vidéo indisponible'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disposal failure does not crash the widget', (tester) async {
    final fake = FakeVideoController(failDispose: true);

    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(
          videoPath: 'dispose.mp4',
          controllerFactory: (_) => fake,
        ),
      ),
    );

    await settle(tester);

    await tester.pumpWidget(host(const SizedBox.shrink()));
    await settle(tester);

    expect(fake.disposed, isTrue);
    expect(tester.takeException(), isNull);
  });
  testWidgets('un echec de lecture libere le controleur', (tester) async {
    final fake = FakeVideoController(failPlay: true);

    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(
          videoPath: 'play_failure.mp4',
          controllerFactory: (_) => fake,
        ),
      ),
    );
    await settle(tester);

    expect(find.text('Vidéo indisponible'), findsOneWidget);
    expect(fake.disposed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('un echec de pause libere le controleur', (tester) async {
    final fake = FakeVideoController(failPause: true);

    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(
          videoPath: 'pause_failure.mp4',
          active: false,
          controllerFactory: (_) => fake,
        ),
      ),
    );
    await settle(tester);

    expect(find.text('Vidéo indisponible'), findsOneWidget);
    expect(fake.disposed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('un echec de changement de volume libere le controleur', (
    tester,
  ) async {
    final fake = FakeVideoController();

    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(
          videoPath: 'volume_failure.mp4',
          controllerFactory: (_) => fake,
        ),
      ),
    );
    await settle(tester);

    expect(fake.disposed, isFalse);

    fake.failVolume = true;

    await tester.pumpWidget(
      host(
        KoteyoVideoPlayer(
          videoPath: 'volume_failure.mp4',
          muted: true,
          controllerFactory: (_) => fake,
        ),
      ),
    );
    await settle(tester);

    expect(find.text('Vidéo indisponible'), findsOneWidget);
    expect(fake.disposed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
