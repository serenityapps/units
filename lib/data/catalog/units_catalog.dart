import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_converter.dart';

/// Every unit the app offers, grouped by category; the first unit of each
/// category is its base unit (factor 1, no offset). Reach it through
/// `UnitCatalogRepository`, never directly from the UI.
///
/// Base units: metre, kilogram, kelvin, cubic metre, square metre,
/// metre per second, second and byte. Factors are exact definitions where
/// one exists (for example 1 in = 0.0254 m, 1 lb = 0.45359237 kg).
const List<Unit> unitsCatalog = [
  // Length (base: metre)
  Unit(UnitId('metre'), 'm', UnitCategory.length, Affine(1)),
  Unit(UnitId('kilometre'), 'km', UnitCategory.length, Affine(1000)),
  Unit(UnitId('centimetre'), 'cm', UnitCategory.length, Affine(0.01)),
  Unit(UnitId('millimetre'), 'mm', UnitCategory.length, Affine(0.001)),
  Unit(UnitId('micrometre'), 'µm', UnitCategory.length, Affine(1e-6)),
  Unit(UnitId('mile'), 'mi', UnitCategory.length, Affine(1609.344)),
  Unit(UnitId('yard'), 'yd', UnitCategory.length, Affine(0.9144)),
  Unit(UnitId('foot'), 'ft', UnitCategory.length, Affine(0.3048)),
  Unit(UnitId('inch'), 'in', UnitCategory.length, Affine(0.0254)),
  Unit(UnitId('nauticalMile'), 'nmi', UnitCategory.length, Affine(1852)),

  // Mass (base: kilogram)
  Unit(UnitId('kilogram'), 'kg', UnitCategory.mass, Affine(1)),
  Unit(UnitId('gram'), 'g', UnitCategory.mass, Affine(0.001)),
  Unit(UnitId('milligram'), 'mg', UnitCategory.mass, Affine(1e-6)),
  Unit(UnitId('tonne'), 't', UnitCategory.mass, Affine(1000)),
  Unit(UnitId('pound'), 'lb', UnitCategory.mass, Affine(0.45359237)),
  Unit(UnitId('ounce'), 'oz', UnitCategory.mass, Affine(0.028349523125)),
  Unit(UnitId('stone'), 'st', UnitCategory.mass, Affine(6.35029318)),

  // Temperature (base: kelvin)
  Unit(UnitId('kelvin'), 'K', UnitCategory.temperature, Affine(1)),
  Unit(
    UnitId('celsius'),
    '°C',
    UnitCategory.temperature,
    Affine(1, offset: 273.15),
  ),
  Unit(
    UnitId('fahrenheit'),
    '°F',
    UnitCategory.temperature,
    Affine(5 / 9, offset: 273.15 - 32 * 5 / 9),
  ),

  // Volume (base: cubic metre); US customary unless named imperial
  Unit(UnitId('cubicMetre'), 'm³', UnitCategory.volume, Affine(1)),
  Unit(UnitId('litre'), 'L', UnitCategory.volume, Affine(0.001)),
  Unit(UnitId('millilitre'), 'mL', UnitCategory.volume, Affine(1e-6)),
  Unit(UnitId('usGallon'), 'gal', UnitCategory.volume, Affine(0.003785411784)),
  Unit(UnitId('usQuart'), 'qt', UnitCategory.volume, Affine(0.000946352946)),
  Unit(UnitId('usPint'), 'pt', UnitCategory.volume, Affine(0.000473176473)),
  Unit(UnitId('usCup'), 'cup', UnitCategory.volume, Affine(0.0002365882365)),
  Unit(
    UnitId('usFluidOunce'),
    'fl oz',
    UnitCategory.volume,
    Affine(2.95735295625e-5),
  ),
  Unit(
    UnitId('tablespoon'),
    'tbsp',
    UnitCategory.volume,
    Affine(1.478676478125e-5),
  ),
  Unit(
    UnitId('teaspoon'),
    'tsp',
    UnitCategory.volume,
    Affine(4.92892159375e-6),
  ),
  Unit(
    UnitId('imperialGallon'),
    'imp gal',
    UnitCategory.volume,
    Affine(0.00454609),
  ),

  // Area (base: square metre)
  Unit(UnitId('squareMetre'), 'm²', UnitCategory.area, Affine(1)),
  Unit(UnitId('squareKilometre'), 'km²', UnitCategory.area, Affine(1000000)),
  Unit(UnitId('squareCentimetre'), 'cm²', UnitCategory.area, Affine(1e-4)),
  Unit(UnitId('hectare'), 'ha', UnitCategory.area, Affine(10000)),
  Unit(UnitId('acre'), 'ac', UnitCategory.area, Affine(4046.8564224)),
  Unit(UnitId('squareFoot'), 'ft²', UnitCategory.area, Affine(0.09290304)),
  Unit(UnitId('squareInch'), 'in²', UnitCategory.area, Affine(0.00064516)),
  Unit(UnitId('squareMile'), 'mi²', UnitCategory.area, Affine(2589988.110336)),

  // Speed (base: metre per second)
  Unit(UnitId('metrePerSecond'), 'm/s', UnitCategory.speed, Affine(1)),
  Unit(UnitId('kilometrePerHour'), 'km/h', UnitCategory.speed, Affine(1 / 3.6)),
  Unit(UnitId('milePerHour'), 'mph', UnitCategory.speed, Affine(0.44704)),
  Unit(UnitId('knot'), 'kn', UnitCategory.speed, Affine(1852 / 3600)),
  Unit(UnitId('footPerSecond'), 'ft/s', UnitCategory.speed, Affine(0.3048)),

  // Time (base: second); a year is 365 days
  Unit(UnitId('second'), 's', UnitCategory.time, Affine(1)),
  Unit(UnitId('millisecond'), 'ms', UnitCategory.time, Affine(0.001)),
  Unit(UnitId('minute'), 'min', UnitCategory.time, Affine(60)),
  Unit(UnitId('hour'), 'h', UnitCategory.time, Affine(3600)),
  Unit(UnitId('day'), 'd', UnitCategory.time, Affine(86400)),
  Unit(UnitId('week'), 'wk', UnitCategory.time, Affine(604800)),
  Unit(UnitId('year'), 'yr', UnitCategory.time, Affine(31536000)),

  // Digital storage (base: byte)
  Unit(UnitId('byte'), 'B', UnitCategory.data, Affine(1)),
  Unit(UnitId('bit'), 'bit', UnitCategory.data, Affine(0.125)),
  Unit(UnitId('kilobyte'), 'kB', UnitCategory.data, Affine(1000)),
  Unit(UnitId('megabyte'), 'MB', UnitCategory.data, Affine(1000000)),
  Unit(UnitId('gigabyte'), 'GB', UnitCategory.data, Affine(1000000000)),
  Unit(UnitId('terabyte'), 'TB', UnitCategory.data, Affine(1000000000000)),
  Unit(UnitId('kibibyte'), 'KiB', UnitCategory.data, Affine(1024)),
  Unit(UnitId('mebibyte'), 'MiB', UnitCategory.data, Affine(1048576)),
  Unit(UnitId('gibibyte'), 'GiB', UnitCategory.data, Affine(1073741824)),
];
