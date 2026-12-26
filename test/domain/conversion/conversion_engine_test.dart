import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_converter.dart';

final catalog = ConstUnitCatalogRepository();
const engine = ConversionEngine();

Unit unit(String id) => switch (catalog.byId(UnitId(id))) {
  Ok(:final value) => value,
  Error(:final error) => throw StateError('$error'),
};

double ok(Result<double> r) => switch (r) {
  Ok(:final value) => value,
  Error(:final error) => throw StateError('$error'),
};

void expectClose(double actual, double expected) {
  final tolerance = 1e-9 * (expected.abs() > 1 ? expected.abs() : 1);
  expect(actual, closeTo(expected, tolerance));
}

double c(double value, String from, String to) =>
    ok(engine.convert(value, unit(from), unit(to)));

void main() {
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
      final units = catalog.unitsIn(category);
      for (final a in units) {
        for (final b in units) {
          for (final v in values) {
            expectClose(
              ok(engine.convert(ok(engine.convert(v, a, b)), b, a)),
              v,
            );
          }
        }
      }
    }
  });

  test('the same unit returns the value unchanged', () {
    expect(c(0.1, 'fahrenheit', 'fahrenheit'), 0.1);
  });

  test('an overflow is a NonFiniteResult, not a number', () {
    final r = engine.convert(1e308, unit('kilometre'), unit('millimetre'));
    expect(r, isA<Error<double>>());
    expect((r as Error<double>).error, isA<NonFiniteResult>());
    expect(r.error.toString(), 'NonFiniteResult');
  });

  test('a non-finite input is a NonFiniteResult', () {
    final r = engine.convert(double.nan, unit('metre'), unit('metre'));
    expect((r as Error<double>).error, isA<NonFiniteResult>());
  });

  test('converting across categories is a programming error', () {
    expect(
      () => engine.convert(1, unit('metre'), unit('kilogram')),
      throwsArgumentError,
    );
  });

  group('Affine', () {
    test('maps to and from the base', () {
      const f = Affine(5 / 9, offset: 255.3722222222222);
      expectClose(f.fromBase(f.toBase(98.6)), 98.6);
      expect(const Affine(2).toBase(3), 6);
      expect(const Affine(2).fromBase(6), 3);
    });

    test('equality by factor and offset', () {
      expect(const Affine(2, offset: 1), const Affine(2, offset: 1));
      expect(
        const Affine(2, offset: 1).hashCode,
        const Affine(2, offset: 1).hashCode,
      );
      expect(const Affine(2), isNot(const Affine(2, offset: 1)));
      expect(const Affine(2).toString(), 'Affine(2.0, offset: 0.0)');
    });
  });
}
