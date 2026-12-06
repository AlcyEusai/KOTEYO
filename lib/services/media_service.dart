import '../core/platform/media_platform.dart';

/// Stockage des médias de l'application (copie locale, suppression, taille).
/// Les détails dépendant de la plateforme sont dans `core/platform`.
class MediaService {
  const MediaService();

  /// Copie le média choisi dans le stockage de l'application.
  Future<String> saveMedia(String sourcePath) => persistMediaFile(sourcePath);

  Future<void> deleteMedia(String mediaPath) => deleteMediaFile(mediaPath);

  /// Supprime plusieurs médias. Retourne le nombre d'échecs.
  Future<int> deleteMany(Iterable<String> mediaPaths) async {
    var failures = 0;

    for (final path in mediaPaths) {
      try {
        await deleteMediaFile(path);
      } catch (_) {
        failures++;
      }
    }

    return failures;
  }

  Future<int> storageBytes() => mediaStorageBytes();
}
