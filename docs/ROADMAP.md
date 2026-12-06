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
| 0 | Git, nettoyage, documentation, configuration | Réalisé |
| 1 | Design system : jetons issus de la maquette, thème sombre, composants, tests | Réalisé — rendu visuel à valider sur appareil |
| 2 | Architecture : AppServices, AppController, AppScope, `main.dart` réduit | Réalisé |
| 3 | SQLite v3 (migration préservant les données), repositories, tests | Réalisé |
| 4 | Écrans : onboarding, accueil/fil vertical, créer, découvrir, messages, communautés, profil, paramètres | Réalisé — comparaison visuelle à faire sur appareil |
| 5 | Hors ligne : état réseau, `outbox`, moteur `SyncEngine` + `SyncTransport` | Réalisé côté local ; **aucun transport réseau** |
| 6 | Tests, documentation, rapport | Réalisé ; `flutter analyze` / `flutter test` à exécuter localement |

## Reste à faire (hors périmètre de ces lots)
- Exécuter `scripts/check.*` et corriger les éventuelles remarques de l'analyseur.
- Comparer chaque écran à la maquette sur Windows, Android et iOS (captures).
- Police de la maquette à embarquer dans `assets/fonts` (non téléchargeable ici) ; icônes
  d'application à remplacer (icônes Flutter par défaut).
- Identifiants de publication (`com.example.koteyo`, éditeur Windows).
- Backend et `SyncTransport` réel : messages, communautés, abonnements, synchronisation ;
  mise en file des likes/commentaires (seules les publications sont en file aujourd'hui).
- Stockage Web (`docs/WEB.md`).

## Critère de sortie de chaque lot
`flutter analyze` sans erreur, `flutter test` au vert (sortie de `scripts/check.*` jointe),
commits lisibles, liste des fichiers créés/modifiés.
