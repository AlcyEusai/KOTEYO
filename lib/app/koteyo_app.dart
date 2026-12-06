import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme/koteyo_theme.dart';
import '../screens/app_shell.dart';
import '../screens/onboarding_screen.dart';
import 'app_controller.dart';
import 'app_scope.dart';
import 'route_observer.dart';

class KoteyoApp extends StatelessWidget {
  const KoteyoApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = buildKoteyoTheme();

    return AppScope(
      controller: controller,
      child: MaterialApp(
        title: 'KOTEYO',
        debugShowCheckedModeBanner: false,
        theme: theme,
        darkTheme: theme,
        themeMode: ThemeMode.dark,
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        navigatorObservers: [koteyoRouteObserver],
        home: const RootScreen(),
      ),
    );
  }
}

/// Choisit entre l'accueil (onboarding terminé) et l'écran de bienvenue.
class RootScreen extends StatelessWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    if (app.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return app.settings.onboardingDone
        ? const AppShell()
        : const OnboardingScreen();
  }
}

/// Écran affiché si l'initialisation (base de données) échoue.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final theme = buildKoteyoTheme();

    return MaterialApp(
      title: 'KOTEYO',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'KOTEYO n’a pas pu démarrer',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Text('$error', textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
