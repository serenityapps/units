import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/core/unit_labels.dart';
import 'package:units/ui/unit_picker/view_models/unit_picker_view_model.dart';

void main() {
  final catalog = ConstUnitCatalogRepository();

  UnitPickerViewModel make() => UnitPickerViewModel(
    catalog: catalog,
    category: UnitCategory.pressure,
    selected: const UnitId('bar'),
    labels: AppUnitLabels(lookupAppLocalizations(const Locale('en'))),
  );

  test('with no query: the category, in catalog order', () {
    final vm = make();
    expect(vm.groups.single.category, UnitCategory.pressure);
    expect(vm.groups.single.units, catalog.unitsIn(UnitCategory.pressure));
    expect(vm.noMatch, isFalse);
    expect(vm.selected, const UnitId('bar'));
  });

  test('a query searches only the category', () {
    final vm = make()..setQuery('inch');
    expect(vm.groups.map((g) => g.category), [UnitCategory.pressure]);
    expect(vm.groups.single.units.map((u) => u.id.value), [
      'psi',
      'inchOfMercury',
    ]);
  });

  test('"Search all categories" widens the scope and notifies once', () {
    final vm = make();
    var notified = 0;
    vm
      ..addListener(() => notified++)
      ..setAllCategories(true)
      ..setAllCategories(true);
    expect(notified, 1);
    expect(vm.allCategories, isTrue);
    expect(vm.groups.map((g) => g.category), UnitCategory.values);
    vm.setQuery('inch');
    expect(vm.groups.first.category, UnitCategory.length);
  });

  test('no match', () {
    final vm = make()
      ..setQuery('xyz')
      ..setQuery('xyz');
    expect(vm.query, 'xyz');
    expect(vm.noMatch, isTrue);
  });
}
