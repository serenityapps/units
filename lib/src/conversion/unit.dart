/// The physical quantity a unit measures.
enum UnitCategory { length, mass, temperature, volume, area, speed, time, data }

/// A unit of measure, defined by an affine map to its category's base unit.
///
/// A value `v` in this unit equals `v * factor + offset` in the base unit.
class Unit {
  const Unit(
    this.id,
    this.symbol,
    this.category,
    this.factor, {
    this.offset = 0,
  });

  /// Stable identifier, also the key for the localized unit name.
  final String id;

  /// Short symbol shown next to values, such as "km".
  final String symbol;

  final UnitCategory category;
  final double factor;
  final double offset;

  double toBase(double value) => value * factor + offset;

  double fromBase(double value) => (value - offset) / factor;

  @override
  String toString() => 'Unit($id)';
}
