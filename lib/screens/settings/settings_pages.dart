import 'package:flutter/material.dart';

import '../../app/app_controller.dart';
import '../../app/app_scope.dart';
import '../../core/app_info.dart';
import '../../core/sync_messages.dart';
import '../../core/theme/koteyo_tokens.dart';
import '../../core/utils/format.dart';
import '../../models/app_settings.dart';
import '../../ui/ui.dart';
import '../../widgets/network_required.dart';
import '../edit_profile_screen.dart';
import '../navigation.dart';
import 'settings_screen.dart';

Widget _group(List<Widget> children) {
  return KoteyoCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    child: Column(children: children),
  );
}

/// Compte et sécurité.
class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = AppScope.of(context).profile;

    return SettingsPage(
      title: 'Compte et sécurité',
      children: [
        _group([
          SettingsTile(
            icon: Icons.badge_outlined,
            title: 'Nom affiché',
            subtitle: profile?.displayName ?? '—',
          ),
          const Divider(),
          SettingsTile(
            icon: Icons.alternate_email,
            title: 'Pseudo',
            subtitle: profile?.displayHandle ?? '—',
          ),
          const Divider(),
          SettingsTile(
            icon: Icons.event_outlined,
            title: 'Profil créé le',
            subtitle: profile == null ? '—' : formatDate(profile.createdAt),
          ),
          const Divider(),
          SettingsTile(
            icon: Icons.edit_outlined,
            title: 'Modifier le profil',
            onTap: () =>
                pushKoteyoPage<void>(context, const EditProfileScreen()),
          ),
        ]),
        const SizedBox(height: 16),
        const InfoBanner(
          message:
              'Votre compte est un profil local, stocké sur cet appareil. '
              'Il n’y a ni mot de passe ni connexion en ligne dans cette version.',
        ),
        const SizedBox(height: 16),
        _group([
          SettingsTile(
            icon: Icons.cloud_outlined,
            title: 'Compte en ligne',
            subtitle: 'Nécessite un service en ligne',
            onTap: () => showNetworkRequiredDialog(
              context,
              message: 'Se connecter à un compte en ligne nécessite un service en ligne.',
            ),
          ),
        ]),
      ],
    );
  }
}

/// Confidentialité.
class PrivacySettingsPage extends StatelessWidget {
  const PrivacySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return SettingsPage(
      title: 'Confidentialité',
      children: [
        _group([
          SettingsSwitchTile(
            icon: Icons.lock_outline,
            title: 'Local uniquement par défaut',
            subtitle:
                'Les nouvelles publications ne seront jamais envoyées, '
                'même si une synchronisation existe un jour.',
            value: app.settings.defaultLocalOnly,
            onChanged: (value) =>
                app.setSetting(AppSettings.keyDefaultLocalOnly, value),
          ),
        ]),
        const SizedBox(height: 16),
        const InfoBanner(
          message:
              'Vos données restent sur cet appareil. Dans cette version, '
              'aucune donnée n’est envoyée à un serveur.',
          icon: Icons.shield_outlined,
        ),
      ],
    );
  }
}

/// Notifications (préférences enregistrées, aucune notification n'est émise).
class NotificationsSettingsPage extends StatelessWidget {
  const NotificationsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final settings = app.settings;

    Widget toggle(IconData icon, String title, String key, bool value) {
      return SettingsSwitchTile(
        icon: icon,
        title: title,
        value: value,
        onChanged: (next) => app.setSetting(key, next),
      );
    }

    return SettingsPage(
      title: 'Notifications',
      children: [
        const InfoBanner(
          message:
              'Les notifications nécessitent un service en ligne. Vos '
              'préférences sont enregistrées et seront appliquées quand il '
              'sera disponible ; aucune notification n’est émise aujourd’hui.',
        ),
        const SizedBox(height: 16),
        _group([
          toggle(
            Icons.favorite_border,
            'J’aime',
            AppSettings.keyNotifyLikes,
            settings.notifyLikes,
          ),
          const Divider(),
          toggle(
            Icons.chat_bubble_outline,
            'Commentaires',
            AppSettings.keyNotifyComments,
            settings.notifyComments,
          ),
          const Divider(),
          toggle(
            Icons.mail_outline,
            'Messages',
            AppSettings.keyNotifyMessages,
            settings.notifyMessages,
          ),
          const Divider(),
          toggle(
            Icons.person_add_alt,
            'Nouveaux abonnés',
            AppSettings.keyNotifyFollowers,
            settings.notifyFollowers,
          ),
        ]),
      ],
    );
  }
}

/// Apparence et lecture des vidéos.
class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return SettingsPage(
      title: 'Apparence',
      children: [
        _group([
          const SettingsTile(
            icon: Icons.dark_mode_outlined,
            title: 'Thème',
            subtitle: 'Sombre — violet électrique et turquoise',
            trailing: Icon(Icons.check_circle, color: KoteyoColors.turquoise),
          ),
        ]),
        const SizedBox(height: 16),
        _group([
          SettingsSwitchTile(
            icon: Icons.play_circle_outline,
            title: 'Lecture automatique',
            subtitle: 'Lance la vidéo affichée dans le fil.',
            value: app.settings.autoplayVideos,
            onChanged: (value) =>
                app.setSetting(AppSettings.keyAutoplayVideos, value),
          ),
          const Divider(),
          SettingsSwitchTile(
            icon: Icons.volume_off_outlined,
            title: 'Vidéos muettes',
            subtitle: 'Coupe le son des vidéos par défaut.',
            value: app.settings.muteVideos,
            onChanged: (value) =>
                app.setSetting(AppSettings.keyMuteVideos, value),
          ),
        ]),
      ],
    );
  }
}

/// Stockage et données locales.
class StorageSettingsPage extends StatefulWidget {
  const StorageSettingsPage({super.key});

  @override
  State<StorageSettingsPage> createState() => _StorageSettingsPageState();
}

class _StorageSettingsPageState extends State<StorageSettingsPage> {
  Future<StorageStats>? _stats;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stats ??= AppScope.read(context).storageStats();
  }

  Future<void> _deleteAll() async {
    final app = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer toutes mes publications ?'),
        content: const Text(
          'Toutes les publications, leurs médias, commentaires, j’aime et '
          'favoris seront supprimés de cet appareil. Votre profil et vos '
          'paramètres sont conservés. Cette action est définitive.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Tout supprimer',
              style: TextStyle(color: KoteyoColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await app.deleteAllContent();
      messenger.showSnackBar(
        const SnackBar(content: Text('Publications supprimées.')),
      );
      if (mounted) {
        setState(() => _stats = app.storageStats());
      }
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Suppression impossible : $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: 'Stockage et données',
      children: [
        FutureBuilder<StorageStats>(
          future: _stats,
          builder: (context, snapshot) {
            final stats = snapshot.data;

            return _group([
              SettingsTile(
                icon: Icons.article_outlined,
                title: 'Publications',
                subtitle: stats == null ? '…' : '${stats.postCount}',
              ),
              const Divider(),
              SettingsTile(
                icon: Icons.perm_media_outlined,
                title: 'Médias stockés',
                subtitle: stats == null ? '…' : formatBytes(stats.mediaBytes),
              ),
            ]);
          },
        ),
        const SizedBox(height: 16),
        _group([
          SettingsTile(
            icon: Icons.delete_outline,
            title: 'Supprimer toutes mes publications',
            subtitle: 'Efface le contenu de cet appareil.',
            destructive: true,
            onTap: _deleteAll,
          ),
        ]),
      ],
    );
  }
}

/// Réseau et synchronisation : état réel, sans rien promettre.
class NetworkSettingsPage extends StatelessWidget {
  const NetworkSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final report = app.lastSyncReport;

    return SettingsPage(
      title: 'Réseau et synchronisation',
      children: [
        NetworkStatusCard(status: app.networkStatus),
        const SizedBox(height: 16),
        _group([
          SettingsTile(
            icon: Icons.wifi,
            title: 'Réseau de l’appareil',
            subtitle: app.online ? 'Détecté' : 'Non détecté',
          ),
          const Divider(),
          SettingsTile(
            icon: Icons.dns_outlined,
            title: 'Serveur de synchronisation',
            subtitle: app.syncConfigured ? 'Configuré' : 'Non configuré',
          ),
          const Divider(),
          SettingsTile(
            icon: Icons.schedule,
            title: 'Éléments en attente',
            subtitle: '${app.pendingSyncCount}',
          ),
        ]),
        if (report != null) ...[
          const SizedBox(height: 16),
          InfoBanner(message: describeSyncReport(report)),
        ],
        const SizedBox(height: 16),
        GradientButton(
          label: 'Synchroniser maintenant',
          icon: Icons.sync,
          loading: app.syncing,
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            final result = await app.syncNow();
            messenger.showSnackBar(
              SnackBar(content: Text(describeSyncReport(result))),
            );
          },
        ),
        const SizedBox(height: 16),
        const InfoBanner(
          message:
              'Les publications créées hors ligne restent en attente dans une '
              'file locale. Aucun serveur n’est configuré dans cette version : '
              'rien n’est envoyé.',
        ),
      ],
    );
  }
}

/// À propos.
class AboutSettingsPage extends StatelessWidget {
  const AboutSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: 'À propos de KOTEYO',
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: KoteyoLogo(
              markSize: 56,
              wordmarkSize: 34,
              showTagline: true,
            ),
          ),
        ),
        _group([
          const SettingsTile(
            icon: Icons.tag,
            title: 'Version',
            subtitle: appVersion,
          ),
          const Divider(),
          SettingsTile(
            icon: Icons.description_outlined,
            title: 'Licences open source',
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'KOTEYO',
              applicationVersion: appVersion,
            ),
          ),
        ]),
        const SizedBox(height: 16),
        const InfoBanner(
          message:
              'KOTEYO est un réseau social multimédia conçu pour fonctionner '
              'avec ou sans Internet : vos données sont stockées sur votre appareil.',
        ),
      ],
    );
  }
}
