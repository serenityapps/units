import 'package:flutter/foundation.dart' show immutable;
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit_converter.dart';

/// A unit's stable id, e.g. `metre`. Persisted and used as the key of the
/// unit's localized name, so an id is never renamed once released.
extension type const UnitId(String value) {}

/// A unit of measure.
@immutable
final class Unit {
  const Unit(this.id, this.symbol, this.category, this.converter);

  final UnitId id;

  /// Short symbol shown next to values, such as "km".
  final String symbol;

  final UnitCategory category;
  final UnitConverter converter;

  @override
  bool operator ==(Object other) =>
      other is Unit &&
      other.id == id &&
      other.symbol == symbol &&
      other.category == category &&
      other.converter == converter;

  @override
  int get hashCode => Object.hash(id, symbol, category, converter);

  @override
  String toString() => 'Unit(${id.value})';
}
