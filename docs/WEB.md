# Web : état et plan

**État : architecture préparée, non activée, non testée.**

Le code qui dépend de la plateforme est isolé dans `lib/core/platform/` avec des imports
conditionnels (`dart.library.io`) :

| Besoin | Mobile / bureau | Web (aujourd'hui) |
|---|---|---|
| Base de données | `database_platform_io.dart` (sqflite, FFI sur Windows/Linux) | `database_platform_web.dart` lève `UnsupportedError` : l'application affiche un écran d'erreur explicite au démarrage |
| Médias | `media_platform_io.dart` (copie dans le dossier de l'application) | `media_platform_web.dart` : URL de blob valables le temps de la session (non durables) |
| Affichage image/vidéo | `Image.file`, `VideoPlayerController.file` | `Image.network`, `VideoPlayerController.networkUrl` |

## Solution de stockage prévue
- **SQLite** : `sqflite_common_ffi_web` (SQLite WASM persisté dans IndexedDB). Étapes :
  1. ajouter la dépendance ;
  2. générer les fichiers de support avec la commande indiquée par le paquet (`sqlite3.wasm`,
     worker) dans `web/` ;
  3. dans `database_platform_web.dart`, affecter `databaseFactory` à la fabrique Web et
     retourner un nom de base.
  Le schéma, les migrations et les dépôts ne changent pas.
- **Médias** : stockage IndexedDB (blobs) à implémenter dans `media_platform_web.dart`.

## À vérifier avant de déclarer le Web supporté
`flutter build web`, lancement dans un navigateur, persistance après rechargement,
sélection de fichiers (`image_picker`), lecture vidéo.
