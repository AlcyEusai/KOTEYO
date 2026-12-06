import 'package:flutter/widgets.dart';

import 'app_controller.dart';

/// Expose [AppController] à tout l'arbre de widgets.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Récupère le contrôleur et reconstruit le widget à chaque changement.
  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope introuvable dans l’arbre de widgets.');
    return scope!.notifier!;
  }

  /// Récupère le contrôleur sans s'abonner aux changements (callbacks).
  static AppController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope introuvable dans l’arbre de widgets.');
    return scope!.notifier!;
  }
}
