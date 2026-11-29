# KOTEYO

> Connect. Share. Anywhere.

Réseau social multimédia **local-first** (vidéos, photos, textes) conçu pour fonctionner
avec ou sans Internet. Application Flutter ciblant Windows, Android et iOS (architecture
compatible Web prévue).

La maquette officielle est la référence visuelle : [`docs/design/maquette-koteyo.png`](docs/design/maquette-koteyo.png).

## État réel du projet

Le projet est en cours de refonte (voir [`docs/ROADMAP.md`](docs/ROADMAP.md)).
Cette section ne liste que ce qui est **implémenté**. Rien n'est annoncé comme
opérationnel s'il n'a pas été implémenté et testé.

| Fonctionnalité | État |
|---|---|
| Profil local (créé au premier lancement, SQLite) | Implémenté |
| Publications texte, photo, vidéo (stockage local) | Implémenté |
| Fil d'actualité, recherche locale dans les publications | Implémenté (interface à refondre selon la maquette) |
| Statut de synchronisation `pending` / `synced` sur les publications | Champ présent ; **aucune synchronisation réseau** |
| Likes, commentaires, favoris, paramètres | Non implémenté (boutons décoratifs) |
| Fil vidéo vertical, messages, communautés, abonnements | Non implémenté |
| Synchronisation réseau | Non implémentée (aucun backend) |

## Prérequis

- Flutter compatible avec `pubspec.yaml` (SDK Dart `^3.13.3`).
- Windows : Visual Studio avec la charge « Développement Desktop en C++ ».
- Android : Android Studio / SDK. iOS : macOS et Xcode.

## Démarrage

```powershell
.\scripts\setup.ps1          # flutter pub get (+ plateformes manquantes uniquement)
flutter run -d windows       # ou : flutter devices, puis flutter run -d <id>
```

## Vérification qualité

```powershell
.\scripts\check.ps1          # Windows
./scripts/check.sh           # macOS / Linux
```

Exécute `flutter pub get`, `flutter analyze` et `flutter test`, et écrit
`check-report.log` (non versionné) à joindre à chaque revue de lot.

## Organisation du code

```
lib/
  main.dart        point d'entrée, thème, navigation (à découper : LOT 2)
  data/            SQLite (app_database.dart, social_repository.dart)
  models/          Post, Profile
  services/        media_service.dart, sync_engine.dart
  screens/         publish_screen.dart (les autres fichiers sont des squelettes vides)
  widgets/         post_card.dart, video_player_widget.dart
test/              tests unitaires des modèles
docs/              diagnostic, feuille de route, maquette
scripts/           setup et vérification
```

## Git

- `main` : état initial importé de l'archive, sans modification de contenu.
- `feature/koteyo-redesign` : branche de travail, un ou plusieurs commits par lot.
- Seuls les artefacts générés sont ignorés (dossiers `ephemeral`, chemins locaux, secrets
  de signature). Les DLL ne sont **pas** ignorées globalement.

## Identifiants à définir avant toute publication

`com.example.koteyo` (Android `applicationId`/`namespace`, iOS bundle id) et le nom
d'éditeur Windows (`com.example`) sont des valeurs par défaut de Flutter à remplacer.
