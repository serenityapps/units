import 'package:flutter/foundation.dart' show immutable;

/// How a unit maps to its category's base unit.
///
/// Sealed so the conversion engine handles every kind; fuel economy adds a
/// reciprocal converter (UNT-7).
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
