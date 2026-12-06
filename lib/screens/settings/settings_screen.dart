import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/theme/koteyo_tokens.dart';
import '../../ui/ui.dart';
import '../navigation.dart';
import 'settings_pages.dart';

/// Page de paramètres : en-tête, liste des rubriques, état hors ligne.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ScreenHeader(title: title, onBack: () => Navigator.of(context).pop()),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  void _open(BuildContext context, Widget page) {
    pushKoteyoPage<void>(context, page);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final profile = app.profile;

    return Column(
      children: [
        ScreenHeader(title: 'Paramètres', onBack: onBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KoteyoCard(
                      glow: true,
                      child: Row(
                        children: [
                          KoteyoAvatar(
                            name: profile?.displayName ?? 'KOTEYO',
                            imagePath: profile?.avatarPath,
                            size: 52,
                            ring: true,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile?.displayName ?? 'KOTEYO',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Compte local • ${app.online ? 'Réseau détecté' : 'Hors ligne'}',
                                  style: const TextStyle(
                                    color: KoteyoColors.turquoise,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    KoteyoCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Column(
                        children: [
                          SettingsTile(
                            icon: Icons.person_outline,
                            title: 'Compte et sécurité',
                            onTap: () =>
                                _open(context, const AccountSettingsPage()),
                          ),
                          const Divider(),
                          SettingsTile(
                            icon: Icons.lock_outline,
                            title: 'Confidentialité',
                            onTap: () =>
                                _open(context, const PrivacySettingsPage()),
                          ),
                          const Divider(),
                          SettingsTile(
                            icon: Icons.notifications_none,
                            title: 'Notifications',
                            onTap: () => _open(
                              context,
                              const NotificationsSettingsPage(),
                            ),
                          ),
                          const Divider(),
                          SettingsTile(
                            icon: Icons.palette_outlined,
                            title: 'Apparence',
                            onTap: () =>
                                _open(context, const AppearanceSettingsPage()),
                          ),
                          const Divider(),
                          SettingsTile(
                            icon: Icons.storage_outlined,
                            title: 'Stockage et données',
                            onTap: () =>
                                _open(context, const StorageSettingsPage()),
                          ),
                          const Divider(),
                          SettingsTile(
                            icon: Icons.sync_alt,
                            title: 'Réseau et synchronisation',
                            onTap: () =>
                                _open(context, const NetworkSettingsPage()),
                          ),
                          const Divider(),
                          SettingsTile(
                            icon: Icons.info_outline,
                            title: 'À propos de KOTEYO',
                            onTap: () =>
                                _open(context, const AboutSettingsPage()),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    NetworkStatusCard(
                      status: app.networkStatus,
                      onTap: () => _open(context, const NetworkSettingsPage()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
