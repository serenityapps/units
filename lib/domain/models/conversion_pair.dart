import 'package:flutter/foundation.dart' show immutable;

import 'package:units/domain/models/unit.dart';

/// A from → to pair of units, as favorites and recents keep it (F6, F7).
/// Ids only; the category follows from the units.
@immutable
final class ConversionPair {
  const ConversionPair(this.from, this.to);

  final UnitId from;
  final UnitId to;

  @override
  bool operator ==(Object other) =>
      other is ConversionPair && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'ConversionPair(${from.value} > ${to.value})';
}
