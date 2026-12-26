import 'package:serenity_core/serenity_core.dart';

import 'package:units/data/catalog/units_catalog.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';

/// No unit has this id: a stale saved id, or a typo in code.
final class UnknownUnit implements Exception {
  const UnknownUnit(this.id);

  final UnitId id;

  @override
  String toString() => 'UnknownUnit(${id.value})';
}

/// The units the app can convert between: the seam over the const catalog,
/// so tests and features never reach the list directly.
abstract interface class UnitCatalogRepository {
  /// Categories in display order.
  List<UnitCategory> get categories;

  /// Units of [category] in catalog order; the first is the base unit.
  List<Unit> unitsIn(UnitCategory category);

  /// The unit with [id], or [UnknownUnit]. Never throws.
  Result<Unit> byId(UnitId id);
}

/// [UnitCatalogRepository] over the const [unitsCatalog].
class ConstUnitCatalogRepository implements UnitCatalogRepository {
  ConstUnitCatalogRepository({List<Unit> units = unitsCatalog})
    : _byId = {for (final u in units) u.id: u},
      _byCategory = {
        for (final c in UnitCategory.values)
          c: List.unmodifiable(units.where((u) => u.category == c)),
      };

  final Map<UnitId, Unit> _byId;
  final Map<UnitCategory, List<Unit>> _byCategory;

  @override
  List<UnitCategory> get categories => List.unmodifiable([
    for (final c in UnitCategory.values)
      if (_byCategory[c]!.isNotEmpty) c,
  ]);

  @override
  List<Unit> unitsIn(UnitCategory category) => _byCategory[category]!;

  @override
  Result<Unit> byId(UnitId id) {
    final unit = _byId[id];
    return unit == null ? Result.error(UnknownUnit(id)) : Result.ok(unit);
  }
}
