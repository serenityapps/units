import 'unit.dart';

/// Base units: metre, kilogram, kelvin, cubic metre, square metre,
/// metre per second, second and byte. Factors are exact definitions where
/// one exists (for example 1 in = 0.0254 m, 1 lb = 0.45359237 kg).
const List<Unit> allUnits = [
  // Length (base: metre)
  Unit('metre', 'm', UnitCategory.length, 1),
  Unit('kilometre', 'km', UnitCategory.length, 1000),
  Unit('centimetre', 'cm', UnitCategory.length, 0.01),
  Unit('millimetre', 'mm', UnitCategory.length, 0.001),
  Unit('micrometre', 'µm', UnitCategory.length, 1e-6),
  Unit('mile', 'mi', UnitCategory.length, 1609.344),
  Unit('yard', 'yd', UnitCategory.length, 0.9144),
  Unit('foot', 'ft', UnitCategory.length, 0.3048),
  Unit('inch', 'in', UnitCategory.length, 0.0254),
  Unit('nauticalMile', 'nmi', UnitCategory.length, 1852),

  // Mass (base: kilogram)
  Unit('kilogram', 'kg', UnitCategory.mass, 1),
  Unit('gram', 'g', UnitCategory.mass, 0.001),
  Unit('milligram', 'mg', UnitCategory.mass, 1e-6),
  Unit('tonne', 't', UnitCategory.mass, 1000),
  Unit('pound', 'lb', UnitCategory.mass, 0.45359237),
  Unit('ounce', 'oz', UnitCategory.mass, 0.028349523125),
  Unit('stone', 'st', UnitCategory.mass, 6.35029318),

  // Temperature (base: kelvin)
  Unit('kelvin', 'K', UnitCategory.temperature, 1),
  Unit('celsius', '°C', UnitCategory.temperature, 1, offset: 273.15),
  Unit(
    'fahrenheit',
    '°F',
    UnitCategory.temperature,
    5 / 9,
    offset: 273.15 - 32 * 5 / 9,
  ),

  // Volume (base: cubic metre); US customary unless named imperial
  Unit('cubicMetre', 'm³', UnitCategory.volume, 1),
  Unit('litre', 'L', UnitCategory.volume, 0.001),
  Unit('millilitre', 'mL', UnitCategory.volume, 1e-6),
  Unit('usGallon', 'gal', UnitCategory.volume, 0.003785411784),
  Unit('usQuart', 'qt', UnitCategory.volume, 0.000946352946),
  Unit('usPint', 'pt', UnitCategory.volume, 0.000473176473),
  Unit('usCup', 'cup', UnitCategory.volume, 0.0002365882365),
  Unit('usFluidOunce', 'fl oz', UnitCategory.volume, 2.95735295625e-5),
  Unit('tablespoon', 'tbsp', UnitCategory.volume, 1.478676478125e-5),
  Unit('teaspoon', 'tsp', UnitCategory.volume, 4.92892159375e-6),
  Unit('imperialGallon', 'imp gal', UnitCategory.volume, 0.00454609),

  // Area (base: square metre)
  Unit('squareMetre', 'm²', UnitCategory.area, 1),
  Unit('squareKilometre', 'km²', UnitCategory.area, 1e6),
  Unit('squareCentimetre', 'cm²', UnitCategory.area, 1e-4),
  Unit('hectare', 'ha', UnitCategory.area, 1e4),
  Unit('acre', 'ac', UnitCategory.area, 4046.8564224),
  Unit('squareFoot', 'ft²', UnitCategory.area, 0.09290304),
  Unit('squareInch', 'in²', UnitCategory.area, 0.00064516),
  Unit('squareMile', 'mi²', UnitCategory.area, 2589988.110336),

  // Speed (base: metre per second)
  Unit('metrePerSecond', 'm/s', UnitCategory.speed, 1),
  Unit('kilometrePerHour', 'km/h', UnitCategory.speed, 1 / 3.6),
  Unit('milePerHour', 'mph', UnitCategory.speed, 0.44704),
  Unit('knot', 'kn', UnitCategory.speed, 1852 / 3600),
  Unit('footPerSecond', 'ft/s', UnitCategory.speed, 0.3048),

  // Time (base: second); a year is 365 days
  Unit('second', 's', UnitCategory.time, 1),
  Unit('millisecond', 'ms', UnitCategory.time, 0.001),
  Unit('minute', 'min', UnitCategory.time, 60),
  Unit('hour', 'h', UnitCategory.time, 3600),
  Unit('day', 'd', UnitCategory.time, 86400),
  Unit('week', 'wk', UnitCategory.time, 604800),
  Unit('year', 'yr', UnitCategory.time, 31536000),

  // Digital storage (base: byte)
  Unit('byte', 'B', UnitCategory.data, 1),
  Unit('bit', 'bit', UnitCategory.data, 0.125),
  Unit('kilobyte', 'kB', UnitCategory.data, 1e3),
  Unit('megabyte', 'MB', UnitCategory.data, 1e6),
  Unit('gigabyte', 'GB', UnitCategory.data, 1e9),
  Unit('terabyte', 'TB', UnitCategory.data, 1e12),
  Unit('kibibyte', 'KiB', UnitCategory.data, 1024),
  Unit('mebibyte', 'MiB', UnitCategory.data, 1048576),
  Unit('gibibyte', 'GiB', UnitCategory.data, 1073741824),
];

/// Units of one category, in catalog order.
List<Unit> unitsIn(UnitCategory category) =>
    allUnits.where((u) => u.category == category).toList(growable: false);

/// Looks up a unit by its id. Throws [ArgumentError] when it is unknown.
Unit unitById(String id) => allUnits.firstWhere(
  (u) => u.id == id,
  orElse: () => throw ArgumentError.value(id, 'id', 'Unknown unit'),
);
