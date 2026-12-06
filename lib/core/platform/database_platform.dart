// Prépare la base SQLite selon la plateforme.
// Bureau : sqflite_common_ffi. Mobile : sqflite natif. Web : non branché (docs/WEB.md).
export 'database_platform_web.dart'
    if (dart.library.io) 'database_platform_io.dart';
