import 'package:flutter_test/flutter_test.dart';
import 'package:units/conversion.dart';

void expectClose(double actual, double expected) {
  final tolerance = 1e-9 * (expected.abs() > 1 ? expected.abs() : 1);
  expect(actual, closeTo(expected, tolerance));
}

double c(double value, String from, String to) =>
    convert(value, unitById(from), unitById(to));

void main() {
  group('catalog', () {
    test('unit ids are unique', () {
      final ids = allUnits.map((u) => u.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('every category has a base unit with factor 1 and no offset', () {
      for (final category in UnitCategory.values) {
        final units = unitsIn(category);
        expect(units, isNotEmpty, reason: category.name);
        expect(units.first.factor, 1, reason: category.name);
        expect(units.first.offset, 0, reason: category.name);
      }
    });

    test('unknown id throws', () {
      expect(() => unitById('furlong'), throwsArgumentError);
    });
  });

  group('known values', () {
    test('length', () {
      expectClose(c(1, 'mile', 'kilometre'), 1.609344);
      expectClose(c(12, 'inch', 'foot'), 1);
      expectClose(c(1, 'nauticalMile', 'metre'), 1852);
    });

    test('mass', () {
      expectClose(c(1, 'pound', 'gram'), 453.59237);
      expectClose(c(16, 'ounce', 'pound'), 1);
      expectClose(c(1, 'stone', 'pound'), 14);
    });

    test('temperature', () {
      expectClose(c(100, 'celsius', 'fahrenheit'), 212);
      expectClose(c(0, 'celsius', 'kelvin'), 273.15);
      expectClose(c(-40, 'fahrenheit', 'celsius'), -40);
      expectClose(c(32, 'fahrenheit', 'kelvin'), 273.15);
    });

    test('volume', () {
      expectClose(c(1, 'usGallon', 'litre'), 3.785411784);
      expectClose(c(4, 'usQuart', 'usGallon'), 1);
      expectClose(c(3, 'teaspoon', 'tablespoon'), 1);
    });

    test('area', () {
      expectClose(c(1, 'hectare', 'squareMetre'), 10000);
      expectClose(c(640, 'acre', 'squareMile'), 1);
    });

    test('speed', () {
      expectClose(c(36, 'kilometrePerHour', 'metrePerSecond'), 10);
      expectClose(c(1, 'knot', 'kilometrePerHour'), 1.852);
    });

    test('time', () {
      expectClose(c(1, 'day', 'hour'), 24);
      expectClose(c(1, 'week', 'minute'), 10080);
    });

    test('data', () {
      expectClose(c(1, 'gibibyte', 'byte'), 1073741824);
      expectClose(c(8, 'bit', 'byte'), 1);
      expectClose(c(1, 'megabyte', 'kilobyte'), 1000);
    });
  });

  test('every pair round-trips', () {
    const values = [0.0, 1.0, -40.0, 123.456, 1e6];
    for (final category in UnitCategory.values) {
      final units = unitsIn(category);
      for (final a in units) {
        for (final b in units) {
          for (final v in values) {
            expectClose(convert(convert(v, a, b), b, a), v);
          }
        }
      }
    }
  });

  test('converting across categories throws', () {
    expect(
      () => convert(1, unitById('metre'), unitById('kilogram')),
      throwsArgumentError,
    );
  });
}
