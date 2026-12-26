import 'package:flutter/foundation.dart';
import 'package:serenity_core/serenity_core.dart';

import 'package:units/data/codecs/pair_list_codec.dart';
import 'package:units/domain/models/conversion_pair.dart';

/// Favorite pairs (F6), in the order they were added. Writes show at once;
/// a failed write is returned and the change stays for this session.
abstract interface class FavoritesRepository {
  ValueListenable<List<ConversionPair>> get pairs;

  /// Adds [pair] at the end; nothing happens when it is already there.
  Future<Result<void>> add(ConversionPair pair);

  Future<Result<void>> remove(ConversionPair pair);

  /// Puts back a list, e.g. on Undo.
  Future<Result<void>> replaceAll(List<ConversionPair> pairs);
}

/// `units.v1.favorites`: `["psi>bar"]`; corrupt or missing → empty.
const favoritesKey = PrefKey<List<ConversionPair>>(
  'favorites',
  version: 1,
  fallback: [],
  codec: pairListCodec,
);

/// [FavoritesRepository] on core [Prefs].
class PrefsFavoritesRepository implements FavoritesRepository {
  PrefsFavoritesRepository(this._prefs)
    : _pairs = ValueNotifier(_prefs.read(favoritesKey));

  final Prefs _prefs;
  final ValueNotifier<List<ConversionPair>> _pairs;

  @override
  ValueListenable<List<ConversionPair>> get pairs => _pairs;

  @override
  Future<Result<void>> add(ConversionPair pair) async {
    if (_pairs.value.contains(pair)) return const Result.ok(null);
    return replaceAll([..._pairs.value, pair]);
  }

  @override
  Future<Result<void>> remove(ConversionPair pair) =>
      replaceAll([..._pairs.value]..remove(pair));

  @override
  Future<Result<void>> replaceAll(List<ConversionPair> pairs) {
    _pairs.value = List.unmodifiable(pairs);
    return _prefs.write(favoritesKey, _pairs.value);
  }
}
