import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/domain/conversion/unit_search.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_labels.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/core/unit_labels.dart';

void main() {
  final catalog = ConstUnitCatalogRepository();
  final all = [for (final c in catalog.categories) ...catalog.unitsIn(c)];

  UnitSearch searchIn(String locale) =>
      UnitSearch(all, AppUnitLabels(lookupAppLocalizations(Locale(locale))));

  List<String> ids(List<Unit> units) => [for (final u in units) u.id.value];

  group('en', () {
    final search = searchIn('en');

    test('"psi" puts pound per square inch first (F5)', () {
      final found = search.search('psi');
      expect(found.first.id.value, 'psi');
      expect(found.first.category, UnitCategory.pressure);
    });

    test('"kph" finds km/h through its alias', () {
      expect(search.search('kph').first.id.value, 'kilometrePerHour');
    });

    test('case-insensitive, and matches a word inside a name', () {
      expect(search.search('MERCURY').map((u) => u.id.value), [
        'millimetreOfMercury',
        'inchOfMercury',
      ]);
    });

    test('an exact symbol beats a name that starts with the query', () {
      final found = ids(search.search('m'));
      expect(found.first, 'metre');
      expect(found, contains('mile'));
    });

    test('a symbol without its sign still matches ("f" → °F)', () {
      expect(ids(search.search('f')).first, 'fahrenheit');
    });

    test('a contained match ranks after prefixes', () {
      final found = ids(search.search('gram'));
      expect(found.indexOf('gram'), 0);
      expect(found.indexOf('kilogram'), greaterThan(0));
    });

    test('a category name finds its units last', () {
      final found = search.search('pressure');
      expect(found, isNotEmpty);
      expect(found.every((u) => u.category == UnitCategory.pressure), isTrue);
    });

    test('blank and unknown queries find nothing', () {
      expect(search.search('  '), isEmpty);
      expect(search.search('xyz'), isEmpty);
    });

    test('within limits to one category', () {
      expect(
        search
            .search('inch', within: UnitCategory.length)
            .map((u) => u.category)
            .toSet(),
        {UnitCategory.length},
      );
    });

    test('grouped by category, groups ordered by their best unit', () {
      final groups = search.searchGrouped('inch');
      expect(groups.first.category, UnitCategory.length);
      expect(groups.first.units.first.id.value, 'inch');
      expect(
        groups.map((g) => g.category),
        containsAll([UnitCategory.area, UnitCategory.pressure]),
      );
    });

    test('groups compare by category and units', () {
      final inch = all.firstWhere((u) => u.id.value == 'inch');
      final foot = all.firstWhere((u) => u.id.value == 'foot');
      final a = UnitSearchGroup(UnitCategory.length, [inch, foot]);
      expect(a, UnitSearchGroup(UnitCategory.length, [inch, foot]));
      expect(
        a.hashCode,
        UnitSearchGroup(UnitCategory.length, [inch, foot]).hashCode,
      );
      expect(a, isNot(UnitSearchGroup(UnitCategory.length, [foot, inch])));
      expect(a, isNot(UnitSearchGroup(UnitCategory.length, [inch])));
      expect(a, isNot(UnitSearchGroup(UnitCategory.area, [inch, foot])));
      expect(a.toString(), contains('length'));
    });
  });

  group('pt', () {
    final search = searchIn('pt');

    test('"polegada" finds the inch (F5)', () {
      expect(search.search('polegada').first.id.value, 'inch');
    });

    test('accent-insensitive: "quilometro" finds quilômetro', () {
      expect(search.search('quilometro').first.id.value, 'kilometre');
    });

    test('"xícara" and "xicara" find the same cups', () {
      expect(ids(search.search('xícara')), ids(search.search('xicara')));
      expect(search.search('xicara'), isNotEmpty);
    });
  });

  group('es', () {
    final search = searchIn('es');

    test('"pulgada" finds the inch', () {
      expect(search.search('pulgada').first.id.value, 'inch');
    });

    test('"kilometro" without the accent finds kilómetro', () {
      expect(search.search('kilometro').first.id.value, 'kilometre');
    });
  });

  test('labels with no aliases and empty words are fine', () {
    final search = UnitSearch(all, const _Bare());
    expect(search.search('metre').first.id.value, 'metre');
  });
}

class _Bare implements UnitLabels {
  const _Bare();

  @override
  List<String> aliases(Unit unit) => const [''];

  @override
  String categoryName(UnitCategory category) => category.name;

  @override
  String name(Unit unit) => unit.id.value;
}
