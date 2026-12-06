import '../services/sync_engine.dart';

/// Message lisible pour le résultat d'une tentative de synchronisation.
String describeSyncReport(SyncReport report) {
  switch (report.outcome) {
    case SyncOutcome.notConfigured:
      return 'Aucun serveur de synchronisation n’est configuré : rien n’a été '
          'envoyé. Vos données restent sur cet appareil.';
    case SyncOutcome.offline:
      return 'Appareil hors ligne : la synchronisation reprendra au retour du réseau.';
    case SyncOutcome.nothingToSync:
      return 'Rien à synchroniser.';
    case SyncOutcome.completed:
      return '${report.pushed} élément(s) synchronisé(s).';
    case SyncOutcome.partial:
      return '${report.pushed} élément(s) synchronisé(s), '
          '${report.failed} en échec (nouvel essai plus tard).';
    case SyncOutcome.failed:
      return 'La synchronisation a échoué : ${report.message ?? 'erreur inconnue'}.';
  }
}
