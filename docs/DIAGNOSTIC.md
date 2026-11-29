# Diagnostic initial (archive `KOTEYO_SOURCE.zip`)

## Stack
Flutter, SQLite (`sqflite` + `sqflite_common_ffi` sur bureau). Dépendances déclarées mais
**non utilisées** : `connectivity_plus`, `shared_preferences`, `crypto` (conservées : prévues
pour le mode hors ligne et les paramètres).

## Base de données (version 2)
Tables `profiles` et `posts` (`media_type`, `media_path`, `sync_status`). Migration v1→v2 en place.
Les nouvelles tables arriveront par une migration **additive** v2→v3 (LOT 3) qui préserve les données.

## Fonctionnalités opérationnelles à préserver
Profil local, publication texte/photo/vidéo, copie du média dans le dossier de l'app, fil,
recherche locale, lecture vidéo, états vides, bandeau hors ligne, mise en page desktop/mobile.

## Squelettes vides (0 octet)
`screens/` (home, video_feed, search, chat, profile, settings), `data/` (like, comment, follow),
`models/` (comment, message, notification), `services/` (network, video), `widgets/comment_sheet.dart`.

## Problèmes connus (traités dans les lots indiqués)
| # | Problème | Lot |
|---|---|---|
| 1 | Un `VideoPlayerController` par carte, sans pool ni pause au défilement ; `KoteyoVideoPlayer` en doublon inutilisé | 4 |
| 2 | Fichier média copié avant l'insertion en base : orphelin si l'insertion échoue | 3 |
| 3 | Affichage `@@handle` si le handle contient déjà `@` | 4 |
| 4 | `main.dart` monolithique (~28 Ko) | 2 |
| 5 | Données et boutons sociaux décoratifs (likes, commentaires, partage) | 3-4 |
| 6 | Thème clair vert au lieu du thème sombre violet/turquoise de la maquette | 1 |

## Corrigé au LOT 0
Aucun dépôt Git, DLL du moteur Windows (~300 Mo) dans l'archive, BOM UTF-8 et fins de ligne
mixtes, `setup.ps1` référençant l'ancien nom « offlinecore_social », clé iOS photothèque
absente (crash d'`image_picker`), noms de marque en minuscules sur les plateformes.
