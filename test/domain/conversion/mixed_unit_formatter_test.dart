import 'package:flutter_test/flutter_test.dart';
import 'package:units/domain/conversion/mixed_unit_formatter.dart';
import 'package:units/domain/models/unit.dart';

void main() {
  const foot = UnitId('foot');
  const inch = UnitId('inch');
  const pound = UnitId('pound');
  const ounce = UnitId('ounce');

  test('1.8 m in feet → 5 ft 10.9 in (F10)', () {
    expect(
      MixedUnitFormatter.split(1.8 / 0.3048, foot),
      const MixedValue(MixedKind.feetInches, 5, 10.9),
    );
  });

  test('3.3 kg in pounds → 7 lb 4.4 oz', () {
    expect(
      MixedUnitFormatter.split(3.3 / 0.45359237, pound),
      const MixedValue(MixedKind.poundsOunces, 7, 4.4),
    );
  });

  test('carries: 11.96 in → 1 ft 0 in, 15.97 oz → 1 lb 0 oz', () {
    expect(
      MixedUnitFormatter.split(11.96, inch),
      const MixedValue(MixedKind.feetInches, 1, 0),
    );
    expect(
      MixedUnitFormatter.split(15.97, ounce),
      const MixedValue(MixedKind.poundsOunces, 1, 0),
    );
    expect(
      MixedUnitFormatter.split(23.99, inch),
      const MixedValue(MixedKind.feetInches, 2, 0),
    );
  });

  test('negative values keep the sign on the major part', () {
    expect(
      MixedUnitFormatter.split(-1.5, foot),
      const MixedValue(MixedKind.feetInches, -1, 6),
    );
  });

  test(
    'none under one major unit, above the limit, non-finite or other units',
    () {
      expect(MixedUnitFormatter.split(0.5, foot), isNull);
      expect(MixedUnitFormatter.split(11.9, inch), isNull);
      expect(MixedUnitFormatter.split(10000000, foot), isNull);
      expect(MixedUnitFormatter.split(double.infinity, foot), isNull);
      expect(MixedUnitFormatter.split(5, const UnitId('metre')), isNull);
    },
  );

  test('values compare by kind and parts', () {
    const a = MixedValue(MixedKind.feetInches, 5, 10.9);
    expect(a, const MixedValue(MixedKind.feetInches, 5, 10.9));
    expect(
      a.hashCode,
      const MixedValue(MixedKind.feetInches, 5, 10.9).hashCode,
    );
    expect(a, isNot(const MixedValue(MixedKind.poundsOunces, 5, 10.9)));
    expect(a, isNot(const MixedValue(MixedKind.feetInches, 4, 10.9)));
    expect(a, isNot(const MixedValue(MixedKind.feetInches, 5, 10.8)));
    expect(a.toString(), 'MixedValue(feetInches, 5, 10.9)');
  });
}
