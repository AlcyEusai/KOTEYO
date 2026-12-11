import 'live_enums.dart';

/// Préférences média d'un participant KOTEYO LIVE.
///
/// Ces options décrivent les intentions de l'utilisateur.
/// Elles ne garantissent pas encore que le matériel ou les permissions
/// permettent leur activation.
class LiveMediaOptions {
  const LiveMediaOptions({
    this.microphoneEnabled = false,
    this.cameraEnabled = false,
    this.screenShareEnabled = false,
    this.noiseSuppressionEnabled = true,
    this.echoCancellationEnabled = true,
    this.autoGainControlEnabled = true,
    this.cameraFacing = LiveCameraFacing.front,
  });

  final bool microphoneEnabled;
  final bool cameraEnabled;
  final bool screenShareEnabled;

  final bool noiseSuppressionEnabled;
  final bool echoCancellationEnabled;
  final bool autoGainControlEnabled;

  final LiveCameraFacing cameraFacing;

  LiveMediaOptions copyWith({
    bool? microphoneEnabled,
    bool? cameraEnabled,
    bool? screenShareEnabled,
    bool? noiseSuppressionEnabled,
    bool? echoCancellationEnabled,
    bool? autoGainControlEnabled,
    LiveCameraFacing? cameraFacing,
  }) {
    return LiveMediaOptions(
      microphoneEnabled: microphoneEnabled ?? this.microphoneEnabled,
      cameraEnabled: cameraEnabled ?? this.cameraEnabled,
      screenShareEnabled: screenShareEnabled ?? this.screenShareEnabled,
      noiseSuppressionEnabled:
          noiseSuppressionEnabled ?? this.noiseSuppressionEnabled,
      echoCancellationEnabled:
          echoCancellationEnabled ?? this.echoCancellationEnabled,
      autoGainControlEnabled:
          autoGainControlEnabled ?? this.autoGainControlEnabled,
      cameraFacing: cameraFacing ?? this.cameraFacing,
    );
  }
}
