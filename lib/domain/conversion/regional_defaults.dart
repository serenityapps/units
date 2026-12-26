import 'package:serenity_text/serenity_text.dart';

import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';

/// The default pair per category for a measurement system (F13, §8.4):
/// the US system converts from customary units, the UK mix from miles, mph,
/// stones and pints where those apply, and everyone else from metric. The
/// region → system table is serenity_text's [RegionDefaults], shared with
/// other apps; units only maps the system to pairs.
abstract final class RegionalDefaults {
  /// The from and to units of [category] for [system].
  static (UnitId, UnitId) pair(
    UnitCategory category,
    MeasurementSystem system,
  ) {
    final (metric, us, uk) = _table[category]!;
    return switch (system) {
      MeasurementSystem.metric => metric,
      MeasurementSystem.us => us,
      MeasurementSystem.uk => uk,
    };
  }

  /// The pair for the device's [region] ("US", "GB", null).
  static (UnitId, UnitId) forRegion(UnitCategory category, String? region) =>
      pair(category, RegionDefaults.forRegion(region).measurement);

  static (UnitId, UnitId) _p(String from, String to) =>
      (UnitId(from), UnitId(to));

  /// category → (metric, US, UK) pairs.
  static final Map<
    UnitCategory,
    ((UnitId, UnitId), (UnitId, UnitId), (UnitId, UnitId))
  >
  _table = {
    UnitCategory.length: (
      _p('metre', 'foot'),
      _p('foot', 'metre'),
      _p('mile', 'kilometre'),
    ),
    UnitCategory.mass: (
      _p('kilogram', 'pound'),
      _p('pound', 'kilogram'),
      _p('stone', 'kilogram'),
    ),
    UnitCategory.temperature: (
      _p('celsius', 'fahrenheit'),
      _p('fahrenheit', 'celsius'),
      _p('celsius', 'fahrenheit'),
    ),
    UnitCategory.volume: (
      _p('litre', 'usGallon'),
      _p('usGallon', 'litre'),
      _p('imperialPint', 'litre'),
    ),
    UnitCategory.area: (
      _p('squareMetre', 'squareFoot'),
      _p('squareFoot', 'squareMetre'),
      _p('squareMetre', 'squareFoot'),
    ),
    UnitCategory.speed: (
      _p('kilometrePerHour', 'milePerHour'),
      _p('milePerHour', 'kilometrePerHour'),
      _p('milePerHour', 'kilometrePerHour'),
    ),
    UnitCategory.time: (
      _p('hour', 'minute'),
      _p('hour', 'minute'),
      _p('hour', 'minute'),
    ),
    UnitCategory.data: (
      _p('gigabyte', 'megabyte'),
      _p('gigabyte', 'megabyte'),
      _p('gigabyte', 'megabyte'),
    ),
    UnitCategory.pressure: (
      _p('bar', 'psi'),
      _p('psi', 'bar'),
      _p('psi', 'bar'),
    ),
    UnitCategory.energy: (
      _p('kilocalorie', 'kilojoule'),
      _p('kilocalorie', 'kilojoule'),
      _p('kilocalorie', 'kilojoule'),
    ),
    UnitCategory.power: (
      _p('kilowatt', 'metricHorsepower'),
      _p('horsepower', 'kilowatt'),
      _p('horsepower', 'kilowatt'),
    ),
    UnitCategory.fuelEconomy: (
      _p('kilometrePerLitre', 'litrePer100Kilometres'),
      _p('milePerUsGallon', 'litrePer100Kilometres'),
      _p('milePerImperialGallon', 'litrePer100Kilometres'),
    ),
  };
}
