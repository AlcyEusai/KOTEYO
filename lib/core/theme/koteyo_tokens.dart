import 'package:flutter/material.dart';

/// Couleurs de KOTEYO, échantillonnées sur la maquette officielle
/// (`docs/design/maquette-koteyo.png`).
abstract final class KoteyoColors {
  // Fonds et surfaces
  static const Color background = Color(0xFF0A081A);
  static const Color backgroundDeep = Color(0xFF060612);
  static const Color surface = Color(0xFF0E101C);
  static const Color surfaceInput = Color(0xFF141524);
  static const Color surfacePill = Color(0xFF1B1D2D);
  static const Color surfaceSelected = Color(0xFF161844);
  static const Color surfaceViolet = Color(0xFF38257D);

  // Bordures
  static const Color border = Color(0xFF26214D);
  static const Color borderStrong = Color(0xFF3A3470);
  static const Color divider = Color(0xFF1B1A33);
  static const Color violetBorder = Color(0x808B3AFB);
  static const Color violetGlow = Color(0x338B3AFB);

  // Identité : violet électrique, magenta, turquoise
  static const Color violet = Color(0xFF8B3AFB);
  static const Color violetLight = Color(0xFFB642F6);
  static const Color violetSoft = Color(0xFFB8A4FF);
  static const Color magenta = Color(0xFFED16E0);
  static const Color turquoise = Color(0xFF00D6FD);
  static const Color turquoiseDeep = Color(0xFF04ABD3);

  // Navigation et contrôles
  static const Color navActive = Color(0xFF4E19CE);
  static const Color pillActive = Color(0xFF3E35F1);
  static const Color switchOn = Color(0xFF7010E3);

  // Texte
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF97A1AF);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color textOnViolet = Color(0xFFCFC8F5);

  // États
  static const Color like = Color(0xFFFF3B6B);
  static const Color badge = Color(0xFFF32D46);
  static const Color danger = Color(0xFFFF4D6D);
  static const Color success = Color(0xFF22D3A0);
}

/// Dégradés de la marque.
abstract final class KoteyoGradients {
  /// Boutons principaux (« Commencer », « Publier ») : magenta → violet → turquoise.
  static const LinearGradient cta = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFEE1AE0), Color(0xFF9A3BFB), Color(0xFF00D1FD)],
  );

  /// Bandeau « Une seule appli. Un monde de possibilités. »
  static const LinearGradient brand = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFC056F3), Color(0xFF04ABD3)],
  );

  /// Bouton « + » central de la navigation mobile.
  static const LinearGradient plus = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFED16E0), Color(0xFF8B3AFB)],
  );

  /// Logo (triangle de lecture).
  static const LinearGradient logo = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9B4DFB), Color(0xFFE83AD6)],
  );

  /// Anneau autour des avatars.
  static const LinearGradient ring = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFED16E0), Color(0xFF8B3AFB), Color(0xFF00D6FD)],
  );

  /// Fond d'écran général.
  static const LinearGradient screen = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF130B34), Color(0xFF0A081A), Color(0xFF07111F)],
  );

  /// Voile sombre pour la lisibilité du texte sur les vidéos.
  static const LinearGradient scrimBottom = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00000000), Color(0xCC000000)],
  );

  static const LinearGradient scrimTop = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x99000000), Color(0x00000000)],
  );
}

abstract final class KoteyoRadius {
  static const double card = 18;
  static const double control = 14;
  static const double sheet = 24;
  static const double pill = 999;
}

abstract final class KoteyoSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}
