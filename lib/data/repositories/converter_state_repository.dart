import 'package:serenity_core/serenity_core.dart';

import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';

/// Saves and restores the converter's last state (F2).
abstract interface class ConverterStateRepository {
  /// The saved state, or null when nothing (readable) was saved.
  ConverterState? load();

  Future<Result<void>> save(ConverterState state);
}

/// `units.v1.state`: `{"c":"length","f":"metre","t":"foot","v":"1,5"}`.
///
/// The ids are not checked against the catalog here; the view model does
/// that, since a repository never reads another repository.
const converterStateKey = PrefKey<ConverterState?>(
  'state',
  version: 1,
  fallback: null,
  codec: JsonPrefCodec<ConverterState?>(
    fromJson: converterStateFromJson,
    toJson: converterStateToJson,
  ),
);

/// Decodes the stored JSON; anything malformed is a [FormatException].
Result<ConverterState?> converterStateFromJson(Object? json) {
  if (json case {
    'c': final String c,
    'f': final String f,
    't': final String t,
    'v': final String v,
  }) {
    for (final category in UnitCategory.values) {
      if (category.name == c) {
        return Result.ok(
          ConverterState(
            category: category,
            from: UnitId(f),
            to: UnitId(t),
            text: v,
          ),
        );
      }
    }
  }
  return const Result.error(FormatException('Not a converter state'));
}

Object? converterStateToJson(ConverterState? state) => state == null
    ? null
    : {
        'c': state.category.name,
        'f': state.from.value,
        't': state.to.value,
        'v': state.text,
      };

/// [ConverterStateRepository] on core [Prefs].
class PrefsConverterStateRepository implements ConverterStateRepository {
  PrefsConverterStateRepository(this._prefs);

  final Prefs _prefs;

  @override
  ConverterState? load() => _prefs.read(converterStateKey);

  @override
  Future<Result<void>> save(ConverterState state) =>
      _prefs.write(converterStateKey, state);
}

/// Keeps the state in memory only: used when the preferences file can't be
/// opened, so the app still works for this session.
class InMemoryConverterStateRepository implements ConverterStateRepository {
  ConverterState? _state;

  @override
  ConverterState? load() => _state;

  @override
  Future<Result<void>> save(ConverterState state) async {
    _state = state;
    return const Result.ok(null);
  }
}
