import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_converter.dart';

/// Every unit the app offers, grouped by category; the first unit of each
/// category is its base unit (factor 1, no offset). Reach it through
/// `UnitCatalogRepository`, never directly from the UI.
///
/// Ids are a public contract once 1.0 ships: never renamed or removed
/// without a legacy-id map (units.md §8.3).
///
/// Each factor cites its definition. Sources:
/// - SI: BIPM, The International System of Units, 9th ed. (2019), incl.
///   Table 8 (non-SI units accepted for use with the SI).
/// - NIST: NIST SP 811 (2008), Appendix B.8/B.9 conversion factors.
/// - 1959: International Yard and Pound Agreement (1959): 1 yd = 0.9144 m,
///   1 lb = 0.45359237 kg exactly; US customary volumes from 1 gal =
///   231 in³.
/// - UK: UK Weights and Measures Act 1985, Sch. 1: 1 imperial gallon =
///   4.54609 L exactly.
/// - IEC: IEC 80000-13: kilo = 1000; kibi = 1024.
const List<Unit> unitsCatalog = [
  // Length (base: metre)
  Unit(UnitId('metre'), 'm', UnitCategory.length, Affine(1)), // [SI]
  Unit(UnitId('kilometre'), 'km', UnitCategory.length, Affine(1000)), // [SI]
  Unit(UnitId('decimetre'), 'dm', UnitCategory.length, Affine(0.1)), // [SI]
  Unit(UnitId('centimetre'), 'cm', UnitCategory.length, Affine(0.01)), // [SI]
  Unit(UnitId('millimetre'), 'mm', UnitCategory.length, Affine(0.001)), // [SI]
  Unit(UnitId('micrometre'), 'µm', UnitCategory.length, Affine(1e-6)), // [SI]
  // 1 mi = 1760 yd [1959]
  Unit(UnitId('mile'), 'mi', UnitCategory.length, Affine(1609.344)),
  Unit(UnitId('yard'), 'yd', UnitCategory.length, Affine(0.9144)), // [1959]
  Unit(UnitId('foot'), 'ft', UnitCategory.length, Affine(0.3048)), // yd/3
  Unit(UnitId('inch'), 'in', UnitCategory.length, Affine(0.0254)), // ft/12
  // 1 nmi = 1852 m [SI Table 8]
  Unit(UnitId('nauticalMile'), 'nmi', UnitCategory.length, Affine(1852)),

  // Mass (base: kilogram)
  Unit(UnitId('kilogram'), 'kg', UnitCategory.mass, Affine(1)), // [SI]
  Unit(UnitId('gram'), 'g', UnitCategory.mass, Affine(0.001)), // [SI]
  Unit(UnitId('milligram'), 'mg', UnitCategory.mass, Affine(1e-6)), // [SI]
  // 1 t = 1000 kg [SI Table 8]
  Unit(UnitId('tonne'), 't', UnitCategory.mass, Affine(1000)),
  Unit(UnitId('pound'), 'lb', UnitCategory.mass, Affine(0.45359237)), // [1959]
  // lb/16 [1959]
  Unit(UnitId('ounce'), 'oz', UnitCategory.mass, Affine(0.028349523125)),
  // 14 lb [NIST]
  Unit(UnitId('stone'), 'st', UnitCategory.mass, Affine(6.35029318)),
  // Metric carat = 200 mg [NIST]
  Unit(UnitId('carat'), 'ct', UnitCategory.mass, Affine(0.0002)),

  // Temperature (base: kelvin)
  Unit(UnitId('kelvin'), 'K', UnitCategory.temperature, Affine(1)), // [SI]
  // t/°C = T/K − 273.15 [SI]
  Unit(
    UnitId('celsius'),
    '°C',
    UnitCategory.temperature,
    Affine(1, offset: 273.15),
  ),
  // t/°F = 1.8 t/°C + 32 [NIST B.9]
  Unit(
    UnitId('fahrenheit'),
    '°F',
    UnitCategory.temperature,
    Affine(5 / 9, offset: 273.15 - 32 * 5 / 9),
  ),

  // Volume (base: cubic metre); US customary unless named imperial
  Unit(UnitId('cubicMetre'), 'm³', UnitCategory.volume, Affine(1)), // [SI]
  // 1 L = 1 dm³ [SI Table 8]
  Unit(UnitId('litre'), 'L', UnitCategory.volume, Affine(0.001)),
  Unit(UnitId('millilitre'), 'mL', UnitCategory.volume, Affine(1e-6)), // [SI]
  // 231 in³ [1959]
  Unit(UnitId('usGallon'), 'gal', UnitCategory.volume, Affine(0.003785411784)),
  // gal/4
  Unit(UnitId('usQuart'), 'qt', UnitCategory.volume, Affine(0.000946352946)),
  // gal/8
  Unit(UnitId('usPint'), 'pt', UnitCategory.volume, Affine(0.000473176473)),
  // gal/16
  Unit(UnitId('usCup'), 'cup', UnitCategory.volume, Affine(0.0002365882365)),
  // Nutrition labelling cup = 240 mL (21 CFR 101.9(b)(5)(viii))
  Unit(UnitId('usLegalCup'), 'legal cup', UnitCategory.volume, Affine(0.00024)),
  // 250 mL (Australia, Canada, New Zealand, South Africa) [NIST]
  Unit(UnitId('metricCup'), 'metric cup', UnitCategory.volume, Affine(0.00025)),
  // gal/128
  Unit(
    UnitId('usFluidOunce'),
    'fl oz',
    UnitCategory.volume,
    Affine(2.95735295625e-5),
  ),
  // US fl oz/2 [NIST]
  Unit(
    UnitId('tablespoon'),
    'tbsp',
    UnitCategory.volume,
    Affine(1.478676478125e-5),
  ),
  // tbsp/3 [NIST]
  Unit(
    UnitId('teaspoon'),
    'tsp',
    UnitCategory.volume,
    Affine(4.92892159375e-6),
  ),
  // 4.54609 L [UK]
  Unit(
    UnitId('imperialGallon'),
    'imp gal',
    UnitCategory.volume,
    Affine(0.00454609),
  ),
  // imp gal/8 [UK]
  Unit(
    UnitId('imperialPint'),
    'imp pt',
    UnitCategory.volume,
    Affine(0.00056826125),
  ),
  // imp gal/160 [UK]
  Unit(
    UnitId('imperialFluidOunce'),
    'imp fl oz',
    UnitCategory.volume,
    Affine(2.84130625e-5),
  ),

  // Area (base: square metre)
  Unit(UnitId('squareMetre'), 'm²', UnitCategory.area, Affine(1)), // [SI]
  Unit(UnitId('squareKilometre'), 'km²', UnitCategory.area, Affine(1000000)),
  Unit(UnitId('squareCentimetre'), 'cm²', UnitCategory.area, Affine(1e-4)),
  // 1 ha = 10⁴ m² [SI Table 8]
  Unit(UnitId('hectare'), 'ha', UnitCategory.area, Affine(10000)),
  // International acre = 4840 yd² [1959; NIST]
  Unit(UnitId('acre'), 'ac', UnitCategory.area, Affine(4046.8564224)),
  Unit(UnitId('squareFoot'), 'ft²', UnitCategory.area, Affine(0.09290304)),
  Unit(UnitId('squareInch'), 'in²', UnitCategory.area, Affine(0.00064516)),
  Unit(UnitId('squareMile'), 'mi²', UnitCategory.area, Affine(2589988.110336)),

  // Speed (base: metre per second)
  Unit(UnitId('metrePerSecond'), 'm/s', UnitCategory.speed, Affine(1)),
  Unit(
    UnitId('kilometrePerHour'),
    'km/h',
    UnitCategory.speed,
    Affine(1 / 3.6),
  ),
  // mi/h [1959]
  Unit(UnitId('milePerHour'), 'mph', UnitCategory.speed, Affine(0.44704)),
  // 1 kn = 1 nmi/h [SI Table 8]
  Unit(UnitId('knot'), 'kn', UnitCategory.speed, Affine(1852 / 3600)),
  Unit(UnitId('footPerSecond'), 'ft/s', UnitCategory.speed, Affine(0.3048)),

  // Time (base: second); a year is 365 days, "month" has no fixed length
  Unit(UnitId('second'), 's', UnitCategory.time, Affine(1)), // [SI]
  Unit(UnitId('millisecond'), 'ms', UnitCategory.time, Affine(0.001)),
  // [SI Table 8]: 1 min = 60 s, 1 h = 3600 s, 1 d = 86 400 s
  Unit(UnitId('minute'), 'min', UnitCategory.time, Affine(60)),
  Unit(UnitId('hour'), 'h', UnitCategory.time, Affine(3600)),
  Unit(UnitId('day'), 'd', UnitCategory.time, Affine(86400)),
  Unit(UnitId('week'), 'wk', UnitCategory.time, Affine(604800)), // 7 d
  Unit(UnitId('year'), 'yr', UnitCategory.time, Affine(31536000)), // 365 d
  // Digital storage (base: byte) [IEC]
  Unit(UnitId('byte'), 'B', UnitCategory.data, Affine(1)),
  Unit(UnitId('bit'), 'bit', UnitCategory.data, Affine(0.125)),
  Unit(UnitId('kilobyte'), 'kB', UnitCategory.data, Affine(1000)),
  Unit(UnitId('megabyte'), 'MB', UnitCategory.data, Affine(1000000)),
  Unit(UnitId('gigabyte'), 'GB', UnitCategory.data, Affine(1000000000)),
  Unit(UnitId('terabyte'), 'TB', UnitCategory.data, Affine(1000000000000)),
  Unit(UnitId('kibibyte'), 'KiB', UnitCategory.data, Affine(1024)),
  Unit(UnitId('mebibyte'), 'MiB', UnitCategory.data, Affine(1048576)),
  Unit(UnitId('gibibyte'), 'GiB', UnitCategory.data, Affine(1073741824)),

  // Pressure (base: pascal)
  Unit(UnitId('pascal'), 'Pa', UnitCategory.pressure, Affine(1)), // [SI]
  Unit(UnitId('hectopascal'), 'hPa', UnitCategory.pressure, Affine(100)),
  Unit(UnitId('kilopascal'), 'kPa', UnitCategory.pressure, Affine(1000)),
  Unit(UnitId('megapascal'), 'MPa', UnitCategory.pressure, Affine(1000000)),
  // 1 bar = 10⁵ Pa [NIST]
  Unit(UnitId('bar'), 'bar', UnitCategory.pressure, Affine(100000)),
  Unit(UnitId('millibar'), 'mbar', UnitCategory.pressure, Affine(100)),
  // lbf/in² = 4.4482216152605 N / 6.4516e-4 m² [NIST: 6.894 757 293 168 E+03]
  Unit(
    UnitId('psi'),
    'psi',
    UnitCategory.pressure,
    Affine(6894.757293168361),
  ),
  // Standard atmosphere = 101 325 Pa exactly [NIST]
  Unit(UnitId('atmosphere'), 'atm', UnitCategory.pressure, Affine(101325)),
  // Conventional mmHg = 13.5951 g/cm³ × 9.80665 m/s² × 1 mm [NIST]
  Unit(
    UnitId('millimetreOfMercury'),
    'mmHg',
    UnitCategory.pressure,
    Affine(133.322387415),
  ),
  // Conventional inHg = 25.4 mmHg (NIST lists 3.386 389 E+03)
  Unit(
    UnitId('inchOfMercury'),
    'inHg',
    UnitCategory.pressure,
    Affine(3386.388640341),
  ),
  // kgf/cm² = 9.80665 N / 10⁻⁴ m² [NIST]
  Unit(
    UnitId('kilogramForcePerSquareCentimetre'),
    'kgf/cm²',
    UnitCategory.pressure,
    Affine(98066.5),
  ),

  // Energy (base: joule)
  Unit(UnitId('joule'), 'J', UnitCategory.energy, Affine(1)), // [SI]
  Unit(UnitId('kilojoule'), 'kJ', UnitCategory.energy, Affine(1000)),
  // Thermochemical calorie = 4.184 J exactly [NIST]
  Unit(UnitId('calorie'), 'cal', UnitCategory.energy, Affine(4.184)),
  // The food "Calorie" [NIST]
  Unit(UnitId('kilocalorie'), 'kcal', UnitCategory.energy, Affine(4184)),
  Unit(UnitId('wattHour'), 'Wh', UnitCategory.energy, Affine(3600)), // W × h
  Unit(UnitId('kilowattHour'), 'kWh', UnitCategory.energy, Affine(3600000)),
  // International Table BTU [NIST: 1.055 055 852 62 E+03]
  Unit(UnitId('btu'), 'BTU', UnitCategory.energy, Affine(1055.05585262)),
  // e × 1 V, e = 1.602 176 634 × 10⁻¹⁹ C exactly [SI]
  Unit(
    UnitId('electronvolt'),
    'eV',
    UnitCategory.energy,
    Affine(1.602176634e-19),
  ),

  // Power (base: watt)
  Unit(UnitId('watt'), 'W', UnitCategory.power, Affine(1)), // [SI]
  Unit(UnitId('kilowatt'), 'kW', UnitCategory.power, Affine(1000)),
  Unit(UnitId('megawatt'), 'MW', UnitCategory.power, Affine(1000000)),
  // Mechanical hp = 550 ft·lbf/s [NIST: 7.456 999 E+02]
  Unit(
    UnitId('horsepower'),
    'hp',
    UnitCategory.power,
    Affine(745.6998715822702),
  ),
  // Metric hp (cv, PS) = 75 kgf·m/s [NIST: 7.354 988 E+02]
  Unit(UnitId('metricHorsepower'), 'cv', UnitCategory.power, Affine(735.49875)),
  // BTU (IT) per hour
  Unit(
    UnitId('btuPerHour'),
    'BTU/h',
    UnitCategory.power,
    Affine(1055.05585262 / 3600),
  ),

  // Fuel economy (base: kilometre per litre). Brazil uses km/L, the US mpg,
  // Europe L/100 km.
  Unit(
    UnitId('kilometrePerLitre'),
    'km/L',
    UnitCategory.fuelEconomy,
    Affine(1),
  ),
  // L/100 km = 100 / (km/L)
  Unit(
    UnitId('litrePer100Kilometres'),
    'L/100 km',
    UnitCategory.fuelEconomy,
    Reciprocal(100),
  ),
  // 1 mi / 1 US gal = 1.609344 km / 3.785411784 L [1959]
  Unit(
    UnitId('milePerUsGallon'),
    'mpg',
    UnitCategory.fuelEconomy,
    Affine(1.609344 / 3.785411784),
  ),
  // 1 mi / 1 imp gal = 1.609344 km / 4.54609 L [1959, UK]
  Unit(
    UnitId('milePerImperialGallon'),
    'mpg (imp)',
    UnitCategory.fuelEconomy,
    Affine(1.609344 / 4.54609),
  ),
];
