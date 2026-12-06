# KOTEYO

> Connect. Share. Anywhere.

Réseau social multimédia **local-first** (vidéos, photos, textes) conçu pour fonctionner
avec ou sans Internet. Application Flutter ciblant Windows, Android et iOS (architecture
compatible Web prévue).

La maquette officielle est la référence visuelle : [`docs/design/maquette-koteyo.png`](docs/design/maquette-koteyo.png).

## État réel du projet

Cette section ne liste que ce qui est **implémenté dans le code**. Rien n'est annoncé
comme opérationnel s'il n'a pas été implémenté et testé.
`flutter analyze` / `flutter test` doivent être exécutés sur votre machine
(`scripts/check.*`) : ils n'ont pas pu l'être dans l'environnement de développement
de ce lot (voir `docs/ROADMAP.md`).

| Fonctionnalité | État |
|---|---|
| Profil local (nom, pseudo, bio, avatar), modification | Implémenté (stockage SQLite) |
| Publications texte, photo, vidéo ; hashtags ; « Local uniquement » | Implémenté |
| Fil vidéo vertical (mobile) et fil de cartes (bureau) | Implémenté |
| Likes, favoris, commentaires (locaux), copie du texte, suppression | Implémenté |
| Recherche locale, tendances calculées sur les hashtags locaux | Implémenté |
| Paramètres : confidentialité, lecture vidéo, stockage, réseau, à propos | Implémenté |
| Mode hors ligne | Natif : tout fonctionne sans réseau ; l'état réseau est affiché |
| Synchronisation différée | **File d'attente locale (`outbox`) + moteur testé avec un faux transport. Aucun serveur : rien n'est envoyé.** |
| Messages, groupes, communautés, abonnements | **Tables, dépôts et écrans prêts ; non fonctionnels sans service en ligne** (états explicites dans l'interface) |
| Notifications | Préférences enregistrées uniquement ; aucune notification émise |
| Web | Architecture préparée ; stockage non branché (`docs/WEB.md`) |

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
  main.dart        point d'entrée (initialisation uniquement)
  app/             AppServices, AppController (état), AppScope, KoteyoApp
  core/            thème et jetons (maquette), utilitaires, couche plateforme (dart:io isolé)
  data/            SQLite v3 + repositories (social, likes, commentaires, abonnements,
                   paramètres, messages, communautés, outbox)
  models/          Post, Profile, Comment, Conversation/Message, Community, OutboxItem, AppSettings
  services/        médias, réseau, lecture vidéo, moteur de synchronisation (SyncTransport)
  ui/              système de composants KOTEYO réutilisables
  screens/         onboarding, shell, accueil, fil vertical, créer, découvrir, messages,
                   communautés, profil, paramètres
  widgets/         lecteur vidéo, carte de publication, commentaires
test/              tests unitaires, base SQLite en mémoire, widgets, responsive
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
