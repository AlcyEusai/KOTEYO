import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/theme/koteyo_tokens.dart';
import '../ui/ui.dart';
import '../widgets/network_required.dart';
import 'edit_profile_screen.dart';

/// Écran de bienvenue : « Commencer », « Se connecter », « Créer un compte ».
///
/// KOTEYO fonctionne sans serveur : le compte est un profil local sur cet
/// appareil. La connexion à un compte en ligne n'existe pas encore.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _starting = false;

  Future<void> _start() async {
    final app = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _starting = true);

    try {
      await app.completeOnboarding();
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Démarrage impossible : $error')),
      );
      if (mounted) setState(() => _starting = false);
    }
  }

  void _createProfile() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            const KoteyoPage(child: EditProfileScreen(isSetup: true)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KoteyoBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const KoteyoLogoMark(size: 96),
                    const SizedBox(height: 20),
                    const Text(
                      'KOTEYO',
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Connect. Share. Anywhere.',
                      style: TextStyle(
                        color: KoteyoColors.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 36),
                    GradientButton(
                      label: 'Commencer',
                      loading: _starting,
                      onPressed: _start,
                    ),
                    const SizedBox(height: 12),
                    OutlineActionButton(
                      label: 'Se connecter',
                      onPressed: () => showNetworkRequiredDialog(
                        context,
                        message:
                            'La connexion à un compte en ligne nécessite un '
                            'service en ligne.',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlineActionButton(
                      label: 'Créer un compte',
                      onPressed: _starting ? null : _createProfile,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Votre compte est créé sur cet appareil. KOTEYO fonctionne '
                      'sans Internet : vos publications restent stockées localement.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: KoteyoColors.textMuted,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
