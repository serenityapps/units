import 'package:flutter/foundation.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_text/serenity_text.dart';

import 'package:units/data/codecs/precision_codec.dart';

/// Units' own settings (the Conversion section, F14).
abstract interface class UnitsSettingsRepository {
  /// How results are rounded (F11); listen to apply a change at once.
  ValueListenable<DigitPrecision> get precision;

  Future<Result<void>> setPrecision(DigitPrecision value);

  /// Whether conversions are recorded as recents (F7); on by default.
  ValueListenable<bool> get rememberRecents;

  Future<Result<void>> setRememberRecents(bool on);
}

/// `units.v1.rememberRecents`: bool; corrupt or missing → true.
const rememberRecentsKey = PrefKey<bool>(
  'rememberRecents',
  version: 1,
  fallback: true,
  codec: PrefCodec.boolean,
);

/// `units.v1.precision`: `"auto"` or `"fixed:2"`; corrupt or missing → auto.
const precisionKey = PrefKey<DigitPrecision>(
  'precision',
  version: 1,
  fallback: DigitPrecision.auto(),
  codec: PrecisionCodec(),
);

/// [UnitsSettingsRepository] on core [Prefs].
class PrefsUnitsSettingsRepository implements UnitsSettingsRepository {
  PrefsUnitsSettingsRepository(this._prefs)
    : _precision = ValueNotifier(_prefs.read(precisionKey)),
      _rememberRecents = ValueNotifier(_prefs.read(rememberRecentsKey));

  final Prefs _prefs;
  final ValueNotifier<DigitPrecision> _precision;
  final ValueNotifier<bool> _rememberRecents;

  @override
  ValueListenable<bool> get rememberRecents => _rememberRecents;

  @override
  Future<Result<void>> setRememberRecents(bool on) {
    _rememberRecents.value = on;
    return _prefs.write(rememberRecentsKey, on);
  }

  @override
  ValueListenable<DigitPrecision> get precision => _precision;

  /// Shows the new value at once; a failed write is returned (and the value
  /// stays for this session).
  @override
  Future<Result<void>> setPrecision(DigitPrecision value) {
    _precision.value = value;
    return _prefs.write(precisionKey, value);
  }
}

/// Keeps settings in memory only: used when the preferences file can't be
/// opened.
class InMemoryUnitsSettingsRepository implements UnitsSettingsRepository {
  final ValueNotifier<DigitPrecision> _precision = ValueNotifier(
    const DigitPrecision.auto(),
  );

  final ValueNotifier<bool> _rememberRecents = ValueNotifier(true);

  @override
  ValueListenable<DigitPrecision> get precision => _precision;

  @override
  Future<Result<void>> setPrecision(DigitPrecision value) async {
    _precision.value = value;
    return const Result.ok(null);
  }

  @override
  ValueListenable<bool> get rememberRecents => _rememberRecents;

  @override
  Future<Result<void>> setRememberRecents(bool on) async {
    _rememberRecents.value = on;
    return const Result.ok(null);
  }
}
