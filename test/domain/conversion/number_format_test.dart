import 'package:flutter_test/flutter_test.dart';
import 'package:units/domain/conversion/number_format.dart';

void main() {
  test('parses either decimal mark', () {
    expect(parseUserNumber('1.5'), 1.5);
    expect(parseUserNumber('1,5'), 1.5);
    expect(parseUserNumber(' -2 '), -2);
  });

  test('rejects incomplete input', () {
    for (final t in ['', '-', '.', '-.', 'abc']) {
      expect(parseUserNumber(t), isNull, reason: t);
    }
  });

  test('formats per locale with up to 6 decimals', () {
    expect(formatResult(1234.5, 'en'), '1,234.5');
    expect(formatResult(1234.5, 'pt'), '1.234,5');
    expect(formatResult(1 / 3, 'en'), '0.333333');
    expect(formatResult(2, 'en'), '2');
  });

  test('uses scientific notation for extreme values', () {
    expect(formatResult(1e20, 'en'), contains('E'));
    expect(formatResult(1e-9, 'en'), contains('E'));
  });
}
