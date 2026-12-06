import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/core/utils/format.dart';

void main() {
  group('formatCount', () {
    test('affiche les petits nombres tels quels', () {
      expect(formatCount(0), '0');
      expect(formatCount(950), '950');
    });

    test('abrège en K et M', () {
      expect(formatCount(1500), '1.5K');
      expect(formatCount(12500), '12.5K');
      expect(formatCount(620000), '620K');
      expect(formatCount(2300000), '2.3M');
      expect(formatCount(1000), '1K');
    });

    test('ne produit pas 1000K', () {
      expect(formatCount(999999), '1M');
    });
  });

  group('formatRelativeTime', () {
    final now = DateTime(2026, 11, 30, 12);

    test('à l’instant', () {
      expect(formatRelativeTime(now, now: now), 'À l’instant');
    });

    test('minutes, heures, jours', () {
      expect(
        formatRelativeTime(now.subtract(const Duration(minutes: 5)), now: now),
        'Il y a 5 min',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(hours: 2)), now: now),
        'Il y a 2 h',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(days: 3)), now: now),
        'Il y a 3 j',
      );
    });

    test('au-delà d’une semaine : date jj/mm/aaaa', () {
      expect(
        formatRelativeTime(DateTime(2026, 11, 2), now: now),
        '02/11/2026',
      );
    });
  });

  group('formatBytes', () {
    test('unités', () {
      expect(formatBytes(0), '0 o');
      expect(formatBytes(2048), '2 Ko');
      expect(formatBytes(3 * 1024 * 1024), '3.0 Mo');
    });
  });

  group('hashtags', () {
    test('extractHashtags : minuscules, sans doublon, accents', () {
      expect(
        extractHashtags('Beau #Voyage en #été #voyage #nature_2'),
        ['voyage', 'été', 'nature_2'],
      );
    });

    test('extractHashtags : texte sans hashtag', () {
      expect(extractHashtags('Bonjour tout le monde'), isEmpty);
    });

    test('normalizeHashtag nettoie la saisie', () {
      expect(normalizeHashtag('  #Sun set! '), 'sunset');
      expect(normalizeHashtag('###'), '');
    });

    test('appendMissingHashtags ajoute seulement les manquants', () {
      expect(
        appendMissingHashtags('Belle vue #nature', ['nature', 'Voyage']),
        'Belle vue #nature #voyage',
      );
      expect(appendMissingHashtags('', ['sunset']), '#sunset');
      expect(appendMissingHashtags('Texte', const []), 'Texte');
    });
  });
}
