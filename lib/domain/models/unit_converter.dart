import 'package:flutter/foundation.dart' show immutable;

/// How a unit maps to its category's base unit.
///
/// Sealed so the conversion engine handles every kind (ADR 0002): [Affine]
/// for linear units and temperatures, [Reciprocal] for fuel consumption.
@immutable
sealed class UnitConverter {
  const UnitConverter();

  /// [value] in this unit, expressed in the base unit.
  double toBase(double value);

  /// [value] in the base unit, expressed in this unit.
  double fromBase(double value);
}

/// `base = value * factor + offset`: every linear unit, and temperatures.
final class Affine extends UnitConverter {
  const Affine(this.factor, {this.offset = 0});

  final double factor;
  final double offset;

  @override
  double toBase(double value) => value * factor + offset;

  @override
  double fromBase(double value) => (value - offset) / factor;

  @override
  bool operator ==(Object other) =>
      other is Affine && other.factor == factor && other.offset == offset;

  @override
  int get hashCode => Object.hash(factor, offset);

  @override
  String toString() => 'Affine($factor, offset: $offset)';
}

/// `base = k / value`: units that grow as the base shrinks, like
/// L/100 km against km/L (`L/100 km = 100 / (km/L)`). Zero has no
/// reciprocal; the engine reports it as `ZeroInReciprocal`.
final class Reciprocal extends UnitConverter {
  const Reciprocal(this.k);

  final double k;

  @override
  double toBase(double value) => k / value;

  @override
  double fromBase(double value) => k / value;

  @override
  bool operator ==(Object other) => other is Reciprocal && other.k == k;

  @override
  int get hashCode => k.hashCode;

  @override
  String toString() => 'Reciprocal($k)';
}
