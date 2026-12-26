import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:units/data/catalog/units_catalog.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_converter.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/core/unit_labels.dart';

void main() {
  test('every unit and category has a name in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      for (final unit in unitsCatalog) {
        expect(unitName(l, unit.id), isNotNull, reason: '${unit.id} $locale');
      }
      for (final category in UnitCategory.values) {
        expect(categoryNameOf(l, category), isNotEmpty);
      }
    }
  });

  test('aliases are trimmed lists; units without aliases have none', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(unitAliases(en, const UnitId('kilometrePerHour')), [
      'kph',
      'km/hr',
    ]);
    expect(unitAliases(en, const UnitId('kelvin')), isEmpty);
    final pt = lookupAppLocalizations(const Locale('pt'));
    expect(unitAliases(pt, const UnitId('inch')), contains('polegadas'));
  });

  test('AppUnitLabels reads the translations', () {
    final labels = AppUnitLabels(lookupAppLocalizations(const Locale('es')));
    final inch = unitsCatalog.firstWhere((u) => u.id.value == 'inch');
    expect(labels.name(inch), 'Pulgada');
    expect(labels.aliases(inch), contains('pulgadas'));
    expect(labels.categoryName(UnitCategory.pressure), 'Presión');
    const unknown = Unit(
      UnitId('furlong'),
      'fur',
      UnitCategory.length,
      Affine(1),
    );
    expect(labels.name(unknown), 'furlong');
  });

  test('every alias names one unit in its category', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      for (final category in UnitCategory.values) {
        final seen = <String, UnitId>{};
        for (final unit in unitsCatalog.where((u) => u.category == category)) {
          for (final a in unitAliases(l, unit.id)) {
            final key = a.toLowerCase();
            expect(seen[key], anyOf(isNull, unit.id), reason: '$locale "$a"');
            seen[key] = unit.id;
          }
        }
      }
    }
  });

  test('an unknown id has no name', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(unitName(l, const UnitId('furlong')), isNull);
  });
}
