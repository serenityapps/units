import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';

/// Localized unit and category labels, without Flutter, so domain code
/// (input splitting, search) and its tests stay pure (units.md §8.1). The
/// app's implementation reads the translations; view models get it from the
/// view when the locale changes.
abstract interface class UnitLabels {
  String name(Unit unit);

  /// Other words people type for [unit], in the current language.
  List<String> aliases(Unit unit);

  String categoryName(UnitCategory category);
}
