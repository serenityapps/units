import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:units/data/catalog/units_catalog.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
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
        expect(categoryName(l, category), isNotEmpty);
      }
    }
  });

  test('an unknown id has no name', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(unitName(l, const UnitId('furlong')), isNull);
  });
}
