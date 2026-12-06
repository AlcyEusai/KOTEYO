/// Compteur compact : 950 -> « 950 », 12500 -> « 12.5K », 2300000 -> « 2.3M ».
String formatCount(int value) {
  if (value < 1000) return '$value';
  if (value < 1000000) {
    final thousands = value / 1000;
    if (thousands.round() >= 1000) return '1M';
    return _compact(thousands, 'K');
  }
  return _compact(value / 1000000, 'M');
}

String _compact(double value, String suffix) {
  final text = value >= 100
      ? value.round().toString()
      : value.toStringAsFixed(1);
  final clean = text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  return '$clean$suffix';
}

/// Durée relative en français : « Il y a 2 h », « À l’instant », sinon la date.
String formatRelativeTime(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final difference = reference.difference(date);

  if (difference.isNegative || difference.inSeconds < 60) {
    return 'À l’instant';
  }
  if (difference.inMinutes < 60) return 'Il y a ${difference.inMinutes} min';
  if (difference.inHours < 24) return 'Il y a ${difference.inHours} h';
  if (difference.inDays < 7) return 'Il y a ${difference.inDays} j';

  return formatDate(date);
}

/// Date courte jj/mm/aaaa.
String formatDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

/// Taille de fichier lisible : « 0 o », « 12 Ko », « 3.4 Mo ».
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes o';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} Ko';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} Mo';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} Go';
}

final RegExp hashtagPattern = RegExp(r'#([\p{L}\p{N}_]+)', unicode: true);
final RegExp _invalidTagChars = RegExp(r'[^\p{L}\p{N}_]', unicode: true);

/// Extrait les hashtags d'un texte (sans « # », minuscules, sans doublon,
/// dans l'ordre d'apparition).
List<String> extractHashtags(String text) {
  final seen = <String>{};
  final result = <String>[];

  for (final match in hashtagPattern.allMatches(text)) {
    final tag = match.group(1)!.toLowerCase();
    if (seen.add(tag)) result.add(tag);
  }

  return result;
}

/// Nettoie un hashtag saisi par l'utilisateur. Retourne une chaîne vide si
/// rien d'exploitable ne subsiste.
String normalizeHashtag(String raw) {
  final cleaned = raw.replaceAll(_invalidTagChars, '').toLowerCase();
  return cleaned.length > 30 ? cleaned.substring(0, 30) : cleaned;
}

/// Ajoute à la fin du texte les hashtags qui n'y figurent pas déjà.
String appendMissingHashtags(String text, Iterable<String> tags) {
  final present = extractHashtags(text).toSet();
  final missing = <String>[];

  for (final tag in tags) {
    final clean = normalizeHashtag(tag);
    if (clean.isNotEmpty &&
        !present.contains(clean) &&
        !missing.contains(clean)) {
      missing.add(clean);
    }
  }

  if (missing.isEmpty) return text;

  final suffix = missing.map((tag) => '#$tag').join(' ');
  final trimmed = text.trimRight();
  return trimmed.isEmpty ? suffix : '$trimmed $suffix';
}
