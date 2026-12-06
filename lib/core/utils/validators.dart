final RegExp _handlePattern = RegExp(r'^[a-z0-9_.]{3,24}$');

/// Pseudo normalisé : sans « @ » initial, sans espaces, en minuscules.
String normalizeHandle(String raw) {
  var value = raw.trim();
  while (value.startsWith('@')) {
    value = value.substring(1);
  }
  return value.toLowerCase();
}

bool isValidHandle(String normalizedHandle) =>
    _handlePattern.hasMatch(normalizedHandle);

/// Message d'erreur pour un pseudo, ou `null` s'il est valide.
String? validateHandle(String raw) {
  final handle = normalizeHandle(raw);
  if (handle.isEmpty) return 'Le pseudo est obligatoire.';
  if (!isValidHandle(handle)) {
    return 'Le pseudo doit contenir 3 à 24 caractères : lettres minuscules, '
        'chiffres, « _ » ou « . ».';
  }
  return null;
}

/// Message d'erreur pour un nom affiché, ou `null` s'il est valide.
String? validateDisplayName(String raw) {
  final name = raw.trim();
  if (name.isEmpty) return 'Le nom est obligatoire.';
  if (name.length > 50) return 'Le nom ne doit pas dépasser 50 caractères.';
  return null;
}
