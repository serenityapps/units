import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/domain/conversion/regional_defaults.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';

void main() {
  final catalog = ConstUnitCatalogRepository();

  test('every pair names two different units of its category', () {
    for (final system in MeasurementSystem.values) {
      for (final category in UnitCategory.values) {
        final (from, to) = RegionalDefaults.pair(category, system);
        expect(from, isNot(to), reason: '$category $system');
        for (final id in [from, to]) {
          final unit = catalog.byId(id);
          expect(unit, isA<Ok<Unit>>(), reason: '$id');
          expect((unit as Ok<Unit>).value.category, category);
        }
      }
    }
  });

  test('length: US ft → m, elsewhere m → ft, GB mi → km (F13)', () {
    String ids((UnitId, UnitId) p) => '${p.$1.value}>${p.$2.value}';
    expect(
      ids(RegionalDefaults.forRegion(UnitCategory.length, 'US')),
      'foot>metre',
    );
    expect(
      ids(RegionalDefaults.forRegion(UnitCategory.length, 'BR')),
      'metre>foot',
    );
    expect(
      ids(RegionalDefaults.forRegion(UnitCategory.length, null)),
      'metre>foot',
    );
    expect(
      ids(RegionalDefaults.forRegion(UnitCategory.length, 'GB')),
      'mile>kilometre',
    );
    expect(
      ids(RegionalDefaults.forRegion(UnitCategory.mass, 'GB')),
      'stone>kilogram',
    );
    expect(
      ids(RegionalDefaults.forRegion(UnitCategory.temperature, 'LR')),
      'fahrenheit>celsius',
    );
    expect(
      ids(RegionalDefaults.forRegion(UnitCategory.fuelEconomy, 'BR')),
      'kilometrePerLitre>litrePer100Kilometres',
    );
  });
}
