import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:units/data/catalog/units_catalog.dart';
import 'package:units/domain/conversion/unit_input_splitter.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';

void main() {
  final splitter = UnitInputSplitter(
    unitsCatalog,
    // Test-only alias, so "oz" names a mass and a volume unit.
    aliases: (u) => u.id.value == 'usFluidOunce' ? const ['oz'] : const [],
  );
  final en = LocaleNumberParser('en');

  SplitNumber number(
    String text, {
    LocaleNumberParser? parser,
    UnitCategory current = UnitCategory.length,
  }) => splitter.split(text, parser ?? en, current) as SplitNumber;

  group('numbers (F3, through LocaleNumberParser)', () {
    final cases = <(String, String, double, double?)>[
      ('en', '1,234.5', 1234.5, 1234.5),
      ('en', '1,000', 1000, 1000),
      ('en', '1,5', 1.5, null),
      ('pt', '1.234,5', 1234.5, 1234.5),
      ('pt', '1,5', 1.5, null),
      ('pt', '1.000', 1000, 1000),
      ('es', '1,5', 1.5, null),
      ('en', '1 1/2', 1.5, null),
      ('en', '3/4', 0.75, null),
      ('en', '\u22122', -2, null),
      ('en', '  42 ', 42, null),
    ];
    for (final (locale, text, value, readAs) in cases) {
      test('$locale "$text" → $value', () {
        final n = number(text, parser: LocaleNumberParser(locale));
        expect(n.value, value);
        expect(n.readAs, readAs);
        expect(n.unit, isNull);
        expect(n.ignoredSuffix, isNull);
        expect(n.numberText, text);
      });
    }

    test('no number is SplitInvalid with the reason', () {
      expect(
        (splitter.split('abc', en, UnitCategory.length) as SplitInvalid).reason,
        NumberInvalidReason.notANumber,
      );
      expect(
        (splitter.split('', en, UnitCategory.length) as SplitInvalid).reason,
        NumberInvalidReason.empty,
      );
    });
  });

  group('suffix → unit', () {
    Unit? unitOf(String text, [UnitCategory current = UnitCategory.length]) =>
        number(text, current: current).unit;

    test('"5 km" names kilometre and leaves "5"', () {
      final n = number('5 km');
      expect(n.value, 5);
      expect(n.unit?.id, const UnitId('kilometre'));
      expect(n.numberText, '5');
      expect(n.ignoredSuffix, isNull);
    });

    test('a unit of another category matches too', () {
      expect(unitOf('2 kg')?.id, const UnitId('kilogram'));
      expect(unitOf('100 km/h')?.id, const UnitId('kilometrePerHour'));
      expect(unitOf('3/4 cup')?.id, const UnitId('usCup'));
      expect(unitOf('1,5 L')?.id, const UnitId('litre'));
    });

    test('case is ignored when no symbol matches exactly', () {
      expect(unitOf('5 KM')?.id, const UnitId('kilometre'));
      expect(unitOf('20 °c')?.id, const UnitId('celsius'));
      expect(unitOf('5 mb')?.id, const UnitId('megabyte'));
    });

    test('symbols that only share a prefix stay apart', () {
      expect(unitOf('5 B')?.id, const UnitId('byte'));
      expect(unitOf('5 bit')?.id, const UnitId('bit'));
      expect(unitOf('5 m')?.id, const UnitId('metre'));
      expect(unitOf('5 mi')?.id, const UnitId('mile'));
    });

    test('"kmh" names no unit: ignored, the number stays', () {
      final n = number('5 kmh');
      expect(n.value, 5);
      expect(n.unit, isNull);
      expect(n.ignoredSuffix, 'kmh');
      expect(n.numberText, '5');
    });

    test('several matches: the current category wins', () {
      expect(
        unitOf('8 oz', UnitCategory.volume)?.id,
        const UnitId('usFluidOunce'),
      );
      expect(unitOf('8 oz', UnitCategory.mass)?.id, const UnitId('ounce'));
    });

    test('several matches, none in the current category: ignored', () {
      final n = number('8 oz');
      expect(n.unit, isNull);
      expect(n.ignoredSuffix, 'oz');
    });

    test('aliases fold case and accents', () {
      final withAlias = UnitInputSplitter(
        unitsCatalog,
        aliases: (u) => u.id.value == 'inch' ? const ['Polegada'] : const [],
      );
      expect(
        withAlias.match('polegada', UnitCategory.mass)?.id,
        const UnitId('inch'),
      );
      expect(
        withAlias.match('POLEGADÁ', UnitCategory.mass)?.id,
        const UnitId('inch'),
      );
      expect(
        UnitInputSplitter(unitsCatalog).match('polegada', UnitCategory.length),
        isNull,
      );
    });
  });
}
