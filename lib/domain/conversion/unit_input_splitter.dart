import 'package:flutter/foundation.dart' show immutable;
import 'package:serenity_text/serenity_text.dart';

import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';

/// What [UnitInputSplitter.split] read from the field.
@immutable
sealed class SplitInput {
  const SplitInput();
}

/// No number: the field shows "Enter a number" and keeps the text.
final class SplitInvalid extends SplitInput {
  const SplitInvalid(this.reason);

  final NumberInvalidReason reason;
}

/// A number, maybe followed by a unit.
final class SplitNumber extends SplitInput {
  const SplitNumber({
    required this.value,
    required this.numberText,
    this.readAs,
    this.unit,
    this.ignoredSuffix,
  });

  final double value;

  /// The input without its trailing text ("5 km" gives "5").
  final String numberText;

  /// Set when a separator was read as grouping ("1,000" in en).
  final double? readAs;

  /// The unit the trailing text names, when exactly one fits.
  final Unit? unit;

  /// Trailing text that names no unit, or several of which none is in the
  /// current category ("kmh").
  final String? ignoredSuffix;
}

/// Splits "5 km" into the number (read by [LocaleNumberParser]) and the unit
/// its trailing text names (F3).
///
/// The suffix matches a unit's symbol or one of its `aliases`, ignoring case
/// and accents. When several units match, the one in the current category
/// wins; several with none in it is no match.
class UnitInputSplitter {
  UnitInputSplitter(this._units, {this._aliases = _noAliases});

  final List<Unit> _units;
  final Iterable<String> Function(Unit unit) _aliases;

  static Iterable<String> _noAliases(Unit unit) => const [];

  SplitInput split(
    String text,
    LocaleNumberParser parser,
    UnitCategory current,
  ) {
    switch (parser.parse(text)) {
      case NumberInvalid(:final reason):
        return SplitInvalid(reason);
      case NumberOk(:final value, :final readAs, :final ignoredSuffix):
        if (ignoredSuffix == null) {
          return SplitNumber(
            value: value,
            numberText: text,
            readAs: readAs,
          );
        }
        final trimmed = text.trim();
        final numberText = trimmed
            .substring(0, trimmed.length - ignoredSuffix.length)
            .trim();
        final unit = match(ignoredSuffix, current);
        return SplitNumber(
          value: value,
          numberText: numberText,
          readAs: readAs,
          unit: unit,
          ignoredSuffix: unit == null ? ignoredSuffix : null,
        );
    }
  }

  /// The one unit [suffix] names, preferring [current]'s units; null when
  /// none, or several outside [current], fit.
  Unit? match(String suffix, UnitCategory current) {
    final folded = foldForSearch(suffix);
    final found = _units
        .where(
          (u) =>
              foldForSearch(u.symbol) == folded ||
              _aliases(u).any((a) => foldForSearch(a) == folded),
        )
        .toList();
    if (found.length == 1) return found.single;
    final here = found.where((u) => u.category == current).toList();
    return here.length == 1 ? here.single : null;
  }
}
