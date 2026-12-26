import 'package:flutter/foundation.dart';
import 'package:serenity_core/serenity_core.dart';

import 'package:units/data/codecs/pair_list_codec.dart';
import 'package:units/domain/models/conversion_pair.dart';

/// Recent pairs (F7), newest first, at most [RecentsRepository.capacity].
/// Writes show at once; a failed write is returned and the change stays for
/// this session. Leaving favorites out is the caller's job (a repository
/// never reads another).
abstract interface class RecentsRepository {
  static const capacity = 6;

  ValueListenable<List<ConversionPair>> get pairs;

  /// Moves [pair] to the front (no duplicates) and drops the oldest past
  /// [capacity].
  Future<Result<void>> record(ConversionPair pair);

  Future<Result<void>> remove(ConversionPair pair);

  /// Puts back a list, e.g. on Undo.
  Future<Result<void>> replaceAll(List<ConversionPair> pairs);
}

/// `units.v1.recents`: `["km>mile"]`, max 6; corrupt or missing → empty.
const recentsKey = PrefKey<List<ConversionPair>>(
  'recents',
  version: 1,
  fallback: [],
  codec: pairListCodec,
);

/// [RecentsRepository] on core [Prefs].
class PrefsRecentsRepository implements RecentsRepository {
  PrefsRecentsRepository(this._prefs)
    : _pairs = ValueNotifier(_prefs.read(recentsKey));

  final Prefs _prefs;
  final ValueNotifier<List<ConversionPair>> _pairs;

  @override
  ValueListenable<List<ConversionPair>> get pairs => _pairs;

  @override
  Future<Result<void>> record(ConversionPair pair) {
    if (_pairs.value.isNotEmpty && _pairs.value.first == pair) {
      return Future.value(const Result.ok(null));
    }
    return replaceAll([pair, ..._pairs.value.where((p) => p != pair)]);
  }

  @override
  Future<Result<void>> remove(ConversionPair pair) =>
      replaceAll([..._pairs.value]..remove(pair));

  @override
  Future<Result<void>> replaceAll(List<ConversionPair> pairs) {
    _pairs.value = List.unmodifiable(pairs.take(RecentsRepository.capacity));
    return _prefs.write(recentsKey, _pairs.value);
  }
}
