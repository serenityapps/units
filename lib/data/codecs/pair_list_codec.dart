import 'package:serenity_core/serenity_core.dart';

import 'package:units/domain/models/conversion_pair.dart';
import 'package:units/domain/models/unit.dart';

/// A list of pairs as JSON strings of ids, `["psi>bar","usCup>millilitre"]`
/// (units.md §8.3). Anything else is corrupt; the key's fallback applies.
const pairListCodec = JsonPrefCodec<List<ConversionPair>>(
  fromJson: pairsFromJson,
  toJson: pairsToJson,
);

final _pair = RegExp(r'^(\w+)>(\w+)$');

Result<List<ConversionPair>> pairsFromJson(Object? json) {
  if (json is! List<Object?>) {
    return const Result.error(FormatException('Not a list of pairs'));
  }
  final pairs = <ConversionPair>[];
  for (final item in json) {
    final match = item is String ? _pair.firstMatch(item) : null;
    if (match == null) {
      return const Result.error(FormatException('Not a pair'));
    }
    pairs.add(ConversionPair(UnitId(match[1]!), UnitId(match[2]!)));
  }
  return Result.ok(List.unmodifiable(pairs));
}

Object? pairsToJson(List<ConversionPair> pairs) => [
  for (final p in pairs) '${p.from.value}>${p.to.value}',
];
