import 'package:flutter/foundation.dart' show immutable;

import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';

/// What the converter shows, saved so the app reopens on it (F2).
///
/// [text] is the raw input, not a parsed number, so the user's locale
/// formatting and a half-typed value survive a restart (ADR 0003, units.md
/// §8.3).
@immutable
final class ConverterState {
  const ConverterState({
    required this.category,
    required this.from,
    required this.to,
    required this.text,
  });

  final UnitCategory category;
  final UnitId from;
  final UnitId to;
  final String text;

  ConverterState copyWith({
    UnitCategory? category,
    UnitId? from,
    UnitId? to,
    String? text,
  }) => ConverterState(
    category: category ?? this.category,
    from: from ?? this.from,
    to: to ?? this.to,
    text: text ?? this.text,
  );

  @override
  bool operator ==(Object other) =>
      other is ConverterState &&
      other.category == category &&
      other.from == from &&
      other.to == to &&
      other.text == text;

  @override
  int get hashCode => Object.hash(category, from, to, text);

  @override
  String toString() =>
      'ConverterState(${category.name}, ${from.value} → ${to.value})';
}
