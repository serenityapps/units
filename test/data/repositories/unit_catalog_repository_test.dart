import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:units/data/catalog/units_catalog.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_converter.dart';

void main() {
  final repo = ConstUnitCatalogRepository();

  test('unit ids are unique', () {
    final ids = unitsCatalog.map((u) => u.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('every category has a base unit with factor 1 and no offset', () {
    expect(repo.categories, UnitCategory.values);
    for (final category in repo.categories) {
      final units = repo.unitsIn(category);
      expect(units, isNotEmpty, reason: category.name);
      expect(units.first.converter, const Affine(1), reason: category.name);
    }
  });

  test('byId finds every unit', () {
    for (final unit in unitsCatalog) {
      expect(repo.byId(unit.id), isA<Ok<Unit>>());
      expect((repo.byId(unit.id) as Ok<Unit>).value, unit);
    }
  });

  test('an unknown id is an UnknownUnit error, never a throw', () {
    final r = repo.byId(const UnitId('furlong'));
    expect(r, isA<Error<Unit>>());
    final error = (r as Error<Unit>).error;
    expect(error, isA<UnknownUnit>());
    expect((error as UnknownUnit).id, const UnitId('furlong'));
    expect(error.toString(), 'UnknownUnit(furlong)');
  });

  test('lists are unmodifiable', () {
    expect(
      () => repo.categories.add(UnitCategory.mass),
      throwsUnsupportedError,
    );
    expect(
      () => repo.unitsIn(UnitCategory.mass).clear(),
      throwsUnsupportedError,
    );
  });

  test('categories without units are left out', () {
    final small = ConstUnitCatalogRepository(
      units: const [Unit(UnitId('metre'), 'm', UnitCategory.length, Affine(1))],
    );
    expect(small.categories, [UnitCategory.length]);
    expect(small.unitsIn(UnitCategory.mass), isEmpty);
  });
}
