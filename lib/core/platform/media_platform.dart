// Point d'entrée unique pour tout ce qui dépend de dart:io (fichiers locaux).
// Sur Windows/Android/iOS/macOS/Linux : media_platform_io.dart.
// Sur le Web : media_platform_web.dart (voir docs/WEB.md pour les limites).
export 'media_platform_web.dart' if (dart.library.io) 'media_platform_io.dart';
