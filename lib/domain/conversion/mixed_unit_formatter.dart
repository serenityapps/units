import 'package:flutter/foundation.dart' show immutable;

import 'package:units/domain/models/unit.dart';

/// Which mixed form a result gets (F10).
enum MixedKind {
  /// "5 ft 10.9 in".
  feetInches,

  /// "7 lb 4.6 oz".
  poundsOunces,
}

/// A value as a whole major unit plus a minor rest, minor rounded to
/// [MixedUnitFormatter.minorDecimals] with carry (never "12 in" or "16 oz").
@immutable
final class MixedValue {
  const MixedValue(this.kind, this.major, this.minor);

  final MixedKind kind;

  /// Whole feet or pounds, sign included.
  final int major;

  /// Inches or ounces, rounded, never negative, below one major unit.
  final double minor;

  @override
  bool operator ==(Object other) =>
      other is MixedValue &&
      other.kind == kind &&
      other.major == major &&
      other.minor == minor;

  @override
  int get hashCode => Object.hash(kind, major, minor);

  @override
  String toString() => 'MixedValue(${kind.name}, $major, $minor)';
}

/// Splits feet/inch and pound/ounce results into "5 ft 10.9 in" parts
/// (F10). Pure arithmetic; the view model formats the numbers.
abstract final class MixedUnitFormatter {
  /// Decimals kept on the minor part.
  static const minorDecimals = 1;

  /// Mixed parts are shown from one whole major unit up to this many.
  static const maxMajor = 999999;

  static const Map<MixedKind, int> _minorPerMajor = {
    MixedKind.feetInches: 12,
    MixedKind.poundsOunces: 16,
  };

  /// The mixed form of [value] in the unit [to], or null when [to] isn't
  /// foot, inch, pound or ounce, or the value is under one major unit, too
  /// large, or not finite.
  static MixedValue? split(double value, UnitId to) {
    final (MixedKind kind, double minorTotal) = switch (to.value) {
      'foot' => (MixedKind.feetInches, value * 12),
      'inch' => (MixedKind.feetInches, value),
      'pound' => (MixedKind.poundsOunces, value * 16),
      'ounce' => (MixedKind.poundsOunces, value),
      _ => (MixedKind.feetInches, double.nan),
    };
    if (!minorTotal.isFinite) return null;
    final per = _minorPerMajor[kind]!;
    final negative = minorTotal < 0;
    final abs = minorTotal.abs();
    var major = abs ~/ per;
    var minor = _round(abs - major * per);
    if (minor >= per) {
      major += 1;
      minor = 0;
    }
    if (major < 1 || major > maxMajor) return null;
    return MixedValue(kind, negative ? -major : major, minor);
  }

  static double _round(double v) {
    const scale = 10; // 10^minorDecimals
    return (v * scale).roundToDouble() / scale;
  }
}
