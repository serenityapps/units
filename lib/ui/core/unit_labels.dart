// Maps catalog ids to translated names and aliases. Keep in sync with
// units_catalog.dart; test/ui/core/unit_labels_test.dart fails if a unit has
// no name.

import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_labels.dart';
import 'package:units/l10n/app_localizations.dart';

/// [UnitLabels] over the app's translations.
class AppUnitLabels implements UnitLabels {
  const AppUnitLabels(this._l);

  final AppLocalizations _l;

  @override
  String name(Unit unit) => unitName(_l, unit.id) ?? unit.id.value;

  @override
  List<String> aliases(Unit unit) => unitAliases(_l, unit.id);

  @override
  String categoryName(UnitCategory category) => categoryNameOf(_l, category);
}

String categoryNameOf(AppLocalizations l, UnitCategory c) => switch (c) {
  UnitCategory.length => l.category_length,
  UnitCategory.mass => l.category_mass,
  UnitCategory.temperature => l.category_temperature,
  UnitCategory.volume => l.category_volume,
  UnitCategory.area => l.category_area,
  UnitCategory.speed => l.category_speed,
  UnitCategory.time => l.category_time,
  UnitCategory.data => l.category_data,
  UnitCategory.pressure => l.category_pressure,
  UnitCategory.energy => l.category_energy,
  UnitCategory.power => l.category_power,
  UnitCategory.fuelEconomy => l.category_fuelEconomy,
};

String? unitName(AppLocalizations l, UnitId id) => switch (id.value) {
  'metre' => l.unit_metre,
  'kilometre' => l.unit_kilometre,
  'decimetre' => l.unit_decimetre,
  'centimetre' => l.unit_centimetre,
  'millimetre' => l.unit_millimetre,
  'micrometre' => l.unit_micrometre,
  'mile' => l.unit_mile,
  'yard' => l.unit_yard,
  'foot' => l.unit_foot,
  'inch' => l.unit_inch,
  'nauticalMile' => l.unit_nauticalMile,
  'kilogram' => l.unit_kilogram,
  'gram' => l.unit_gram,
  'milligram' => l.unit_milligram,
  'tonne' => l.unit_tonne,
  'pound' => l.unit_pound,
  'ounce' => l.unit_ounce,
  'stone' => l.unit_stone,
  'carat' => l.unit_carat,
  'kelvin' => l.unit_kelvin,
  'celsius' => l.unit_celsius,
  'fahrenheit' => l.unit_fahrenheit,
  'cubicMetre' => l.unit_cubicMetre,
  'litre' => l.unit_litre,
  'millilitre' => l.unit_millilitre,
  'usGallon' => l.unit_usGallon,
  'usQuart' => l.unit_usQuart,
  'usPint' => l.unit_usPint,
  'usCup' => l.unit_usCup,
  'usLegalCup' => l.unit_usLegalCup,
  'metricCup' => l.unit_metricCup,
  'usFluidOunce' => l.unit_usFluidOunce,
  'tablespoon' => l.unit_tablespoon,
  'teaspoon' => l.unit_teaspoon,
  'imperialGallon' => l.unit_imperialGallon,
  'imperialPint' => l.unit_imperialPint,
  'imperialFluidOunce' => l.unit_imperialFluidOunce,
  'squareMetre' => l.unit_squareMetre,
  'squareKilometre' => l.unit_squareKilometre,
  'squareCentimetre' => l.unit_squareCentimetre,
  'hectare' => l.unit_hectare,
  'acre' => l.unit_acre,
  'squareFoot' => l.unit_squareFoot,
  'squareInch' => l.unit_squareInch,
  'squareMile' => l.unit_squareMile,
  'metrePerSecond' => l.unit_metrePerSecond,
  'kilometrePerHour' => l.unit_kilometrePerHour,
  'milePerHour' => l.unit_milePerHour,
  'knot' => l.unit_knot,
  'footPerSecond' => l.unit_footPerSecond,
  'second' => l.unit_second,
  'millisecond' => l.unit_millisecond,
  'minute' => l.unit_minute,
  'hour' => l.unit_hour,
  'day' => l.unit_day,
  'week' => l.unit_week,
  'year' => l.unit_year,
  'byte' => l.unit_byte,
  'bit' => l.unit_bit,
  'kilobyte' => l.unit_kilobyte,
  'megabyte' => l.unit_megabyte,
  'gigabyte' => l.unit_gigabyte,
  'terabyte' => l.unit_terabyte,
  'kibibyte' => l.unit_kibibyte,
  'mebibyte' => l.unit_mebibyte,
  'gibibyte' => l.unit_gibibyte,
  'pascal' => l.unit_pascal,
  'hectopascal' => l.unit_hectopascal,
  'kilopascal' => l.unit_kilopascal,
  'megapascal' => l.unit_megapascal,
  'bar' => l.unit_bar,
  'millibar' => l.unit_millibar,
  'psi' => l.unit_psi,
  'atmosphere' => l.unit_atmosphere,
  'millimetreOfMercury' => l.unit_millimetreOfMercury,
  'inchOfMercury' => l.unit_inchOfMercury,
  'kilogramForcePerSquareCentimetre' => l.unit_kilogramForcePerSquareCentimetre,
  'joule' => l.unit_joule,
  'kilojoule' => l.unit_kilojoule,
  'calorie' => l.unit_calorie,
  'kilocalorie' => l.unit_kilocalorie,
  'wattHour' => l.unit_wattHour,
  'kilowattHour' => l.unit_kilowattHour,
  'btu' => l.unit_btu,
  'electronvolt' => l.unit_electronvolt,
  'watt' => l.unit_watt,
  'kilowatt' => l.unit_kilowatt,
  'megawatt' => l.unit_megawatt,
  'horsepower' => l.unit_horsepower,
  'metricHorsepower' => l.unit_metricHorsepower,
  'btuPerHour' => l.unit_btuPerHour,
  'kilometrePerLitre' => l.unit_kilometrePerLitre,
  'litrePer100Kilometres' => l.unit_litrePer100Kilometres,
  'milePerUsGallon' => l.unit_milePerUsGallon,
  'milePerImperialGallon' => l.unit_milePerImperialGallon,
  _ => null,
};

/// The unit's aliases in the current language: comma-separated in the ARB
/// files, trimmed, empty entries dropped.
List<String> unitAliases(AppLocalizations l, UnitId id) {
  final raw = switch (id.value) {
    'metre' => l.aliases_metre,
    'kilometre' => l.aliases_kilometre,
    'centimetre' => l.aliases_centimetre,
    'millimetre' => l.aliases_millimetre,
    'micrometre' => l.aliases_micrometre,
    'mile' => l.aliases_mile,
    'yard' => l.aliases_yard,
    'foot' => l.aliases_foot,
    'inch' => l.aliases_inch,
    'kilogram' => l.aliases_kilogram,
    'gram' => l.aliases_gram,
    'tonne' => l.aliases_tonne,
    'pound' => l.aliases_pound,
    'ounce' => l.aliases_ounce,
    'celsius' => l.aliases_celsius,
    'fahrenheit' => l.aliases_fahrenheit,
    'cubicMetre' => l.aliases_cubicMetre,
    'litre' => l.aliases_litre,
    'millilitre' => l.aliases_millilitre,
    'usGallon' => l.aliases_usGallon,
    'usCup' => l.aliases_usCup,
    'usFluidOunce' => l.aliases_usFluidOunce,
    'tablespoon' => l.aliases_tablespoon,
    'teaspoon' => l.aliases_teaspoon,
    'squareMetre' => l.aliases_squareMetre,
    'squareKilometre' => l.aliases_squareKilometre,
    'squareCentimetre' => l.aliases_squareCentimetre,
    'hectare' => l.aliases_hectare,
    'acre' => l.aliases_acre,
    'squareFoot' => l.aliases_squareFoot,
    'squareInch' => l.aliases_squareInch,
    'squareMile' => l.aliases_squareMile,
    'kilometrePerHour' => l.aliases_kilometrePerHour,
    'milePerHour' => l.aliases_milePerHour,
    'knot' => l.aliases_knot,
    'second' => l.aliases_second,
    'minute' => l.aliases_minute,
    'hour' => l.aliases_hour,
    'day' => l.aliases_day,
    'year' => l.aliases_year,
    'psi' => l.aliases_psi,
    'atmosphere' => l.aliases_atmosphere,
    'kilogramForcePerSquareCentimetre' =>
      l.aliases_kilogramForcePerSquareCentimetre,
    'kilocalorie' => l.aliases_kilocalorie,
    'kilowattHour' => l.aliases_kilowattHour,
    'horsepower' => l.aliases_horsepower,
    'metricHorsepower' => l.aliases_metricHorsepower,
    'btuPerHour' => l.aliases_btuPerHour,
    'kilometrePerLitre' => l.aliases_kilometrePerLitre,
    'litrePer100Kilometres' => l.aliases_litrePer100Kilometres,
    'milePerUsGallon' => l.aliases_milePerUsGallon,
    'milePerImperialGallon' => l.aliases_milePerImperialGallon,
    _ => '',
  };
  return [
    for (final a in raw.split(','))
      if (a.trim().isNotEmpty) a.trim(),
  ];
}
