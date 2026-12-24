import 'unit.dart';

/// Converts [value] from one unit to another of the same category.
///
/// Throws [ArgumentError] when the units measure different quantities.
double convert(double value, Unit from, Unit to) {
  if (from.category != to.category) {
    throw ArgumentError(
      'Cannot convert ${from.category.name} to ${to.category.name}',
    );
  }
  if (identical(from, to)) return value;
  return to.fromBase(from.toBase(value));
}
