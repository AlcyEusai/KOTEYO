/// Le stockage SQLite sur le Web n'est pas encore branché.
/// Solution prévue : `sqflite_common_ffi_web` (SQLite WASM + IndexedDB).
/// Étapes détaillées dans docs/WEB.md.
Future<String> prepareDatabasePath(String fileName) async {
  throw UnsupportedError(
    'Le stockage local Web n’est pas encore configuré (voir docs/WEB.md). '
    'Utilisez Windows, Android ou iOS.',
  );
}
