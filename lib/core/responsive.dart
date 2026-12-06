/// Points de rupture de l'interface.
abstract final class Breakpoints {
  /// À partir de cette largeur : barre latérale (bureau/tablette large).
  /// En dessous : barre de navigation basse (mobile).
  static const double desktop = 900;
}

bool isDesktopWidth(double width) => width >= Breakpoints.desktop;
