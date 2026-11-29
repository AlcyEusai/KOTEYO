# Feuille de route (validée)

## Décisions
1. Architecture **local-first**, sans backend externe pour le moment.
2. SQLite conservé ; aucune fonctionnalité existante supprimée.
3. Fidélité stricte à la maquette (thème sombre, violet électrique, turquoise, dégradés).
4. Windows, Android, iOS progressivement ; architecture compatible Web avec stockage adapté.
5. Implémenter réellement en local : profils, publications, vidéos, photos, likes,
   commentaires, favoris, paramètres.
6. Préparer (sans les activer) : messages, abonnements, communautés, synchronisation.
7. **Aucune fonction réseau n'est présentée comme opérationnelle tant qu'elle n'est pas
   implémentée et testée.**
8. Migration SQLite v2→v3 sans perte de données.
9. Git : commits distincts et vérifiables ; seuls les artefacts générés sont ignorés.

## Lots
| Lot | Contenu | État |
|---|---|---|
| 0 | Git, nettoyage, documentation, configuration | Réalisé (à valider) |
| 1 | Design system : tokens issus de la maquette, thème sombre, composants réutilisables | À valider |
| 2 | Découpage de `main.dart`, routage, état | À venir |
| 3 | Migration SQLite v3, repositories (likes, commentaires, favoris, paramètres…) | À venir |
| 4 | Écrans un par un, comparés à la maquette | À venir |
| 5 | Hors ligne, file d'attente locale (outbox), interface `SyncTransport` non connectée | À venir |
| 6 | Tests, accessibilité, rapport final | À venir |

## Critère de sortie de chaque lot
`flutter analyze` sans erreur, `flutter test` au vert (sortie de `scripts/check.*` jointe),
commits lisibles, liste des fichiers créés/modifiés.
