import 'package:flutter/foundation.dart' show immutable;
import 'package:serenity_text/serenity_text.dart';

import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_labels.dart';

/// Units found for a query, in one category, best match first.
@immutable
final class UnitSearchGroup {
  const UnitSearchGroup(this.category, this.units);

  final UnitCategory category;
  final List<Unit> units;

  @override
  bool operator ==(Object other) =>
      other is UnitSearchGroup &&
      other.category == category &&
      _sameUnits(other.units, units);

  @override
  int get hashCode => Object.hash(category, Object.hashAll(units));

  @override
  String toString() => 'UnitSearchGroup(${category.name}, $units)';
}

bool _sameUnits(List<Unit> a, List<Unit> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Finds units by name, symbol or alias in the current language (F5),
/// accent- and case-insensitive through serenity_text's [foldForSearch].
///
/// The folded index is built once per [UnitLabels] (one locale, ~100 units
/// with their aliases), so a keystroke only scans short strings.
///
/// Ranking, best first: an exact symbol, name or alias ("psi", "kph",
/// "polegada"); a name, alias or one of its words that starts with the query;
/// a symbol that starts with it; a name or alias that contains it; then units
/// whose category name starts with it. Ties keep catalog order.
final class UnitSearch {
  UnitSearch(List<Unit> units, UnitLabels labels)
    : _entries = [
        for (final (order, unit) in units.indexed)
          _Entry(
            unit: unit,
            order: order,
            symbols: _symbolKeys(unit.symbol),
            words: [
              foldForSearch(labels.name(unit)),
              for (final alias in labels.aliases(unit)) foldForSearch(alias),
            ].where((w) => w.isNotEmpty).toList(),
            category: foldForSearch(labels.categoryName(unit.category)),
          ),
      ];

  final List<_Entry> _entries;

  /// Matching units, best first; empty for a blank query. [within] limits
  /// the search to one category.
  List<Unit> search(String query, {UnitCategory? within}) {
    final q = foldForSearch(query);
    if (q.isEmpty) return const [];
    final ranked = <(int, int, Unit)>[];
    for (final e in _entries) {
      if (within != null && e.unit.category != within) continue;
      final rank = e.rank(q);
      if (rank != null) ranked.add((rank, e.order, e.unit));
    }
    ranked.sort((a, b) {
      final byRank = a.$1.compareTo(b.$1);
      return byRank != 0 ? byRank : a.$2.compareTo(b.$2);
    });
    return [for (final r in ranked) r.$3];
  }

  /// [search] grouped by category; groups are ordered by their best unit.
  List<UnitSearchGroup> searchGrouped(String query, {UnitCategory? within}) {
    final groups = <UnitCategory, List<Unit>>{};
    for (final unit in search(query, within: within)) {
      (groups[unit.category] ??= []).add(unit);
    }
    return [
      for (final MapEntry(:key, :value) in groups.entries)
        UnitSearchGroup(key, List.unmodifiable(value)),
    ];
  }

  /// The symbol folded, and without signs ("°f" → "f", "m²" → "m2").
  static List<String> _symbolKeys(String symbol) {
    final folded = foldForSearch(symbol);
    final bare = folded
        .replaceAll('²', '2')
        .replaceAll('³', '3')
        .replaceAll(RegExp('[^a-z0-9/ ]'), '');
    return {folded, if (bare.isNotEmpty) bare}.toList();
  }
}

final class _Entry {
  _Entry({
    required this.unit,
    required this.order,
    required this.symbols,
    required this.words,
    required this.category,
  });

  final Unit unit;
  final int order;
  final List<String> symbols;
  final List<String> words;
  final String category;

  int? rank(String q) {
    if (symbols.contains(q) || words.contains(q)) return 0;
    for (final w in words) {
      if (w.startsWith(q) || w.split(' ').any((part) => part.startsWith(q))) {
        return 1;
      }
    }
    if (symbols.any((s) => s.startsWith(q))) return 2;
    if (words.any((w) => w.contains(q))) return 3;
    if (category.startsWith(q)) return 4;
    return null;
  }
}
