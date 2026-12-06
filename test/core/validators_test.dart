import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/core/utils/validators.dart';

void main() {
  test('normalizeHandle retire @ et met en minuscules', () {
    expect(normalizeHandle('  @Alex_KOTEYO '), 'alex_koteyo');
    expect(normalizeHandle('@@eusai'), 'eusai');
  });

  test('validateHandle', () {
    expect(validateHandle('alex_koteyo'), isNull);
    expect(validateHandle('@alex.k'), isNull);
    expect(validateHandle(''), isNotNull);
    expect(validateHandle('ab'), isNotNull);
    expect(validateHandle('nom avec espace'), isNotNull);
    expect(validateHandle('a' * 25), isNotNull);
  });

  test('validateDisplayName', () {
    expect(validateDisplayName('Alex'), isNull);
    expect(validateDisplayName('   '), isNotNull);
    expect(validateDisplayName('x' * 51), isNotNull);
  });
}
