import 'package:flutter/foundation.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_text/serenity_text.dart';

import 'package:units/data/repositories/recents_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/models/conversion_pair.dart';

/// The settings screen: units' Conversion section (F11, F7; core's shell
/// rows come with UNT-14).
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required this._settings, required this._recents}) {
    _settings.precision.addListener(notifyListeners);
    _settings.rememberRecents.addListener(notifyListeners);
    _recents.pairs.addListener(notifyListeners);
    setPrecision = Command1<void, DigitPrecision>(_settings.setPrecision);
  }

  /// The choices F11 offers: auto, then fixed 0, 1, 2, 3, 4, 6 and 8.
  static const precisionChoices = [
    DigitPrecision.auto(),
    DigitPrecision.fixed(0),
    DigitPrecision.fixed(1),
    DigitPrecision.fixed(2),
    DigitPrecision.fixed(3),
    DigitPrecision.fixed(4),
    DigitPrecision.fixed(6),
    DigitPrecision.fixed(8),
  ];

  final UnitsSettingsRepository _settings;
  final RecentsRepository _recents;

  /// Saves a new precision; an error means it applies to this session only.
  late final Command1<void, DigitPrecision> setPrecision;

  DigitPrecision get precision => _settings.precision.value;

  bool get rememberRecents => _settings.rememberRecents.value;

  bool get hasRecents => _recents.pairs.value.isNotEmpty;

  /// Turns recording of recents on or off (F7). Off also clears the list;
  /// the list before is returned for Undo (empty when there was none).
  Future<(List<ConversionPair>, Result<void>)> setRememberRecents(
    bool on,
  ) async {
    final saved = await _settings.setRememberRecents(on);
    if (on || saved is Error<void>) return (const <ConversionPair>[], saved);
    return clearRecents();
  }

  /// Empties recents; returns the list before, for [restoreRecents] (Undo).
  Future<(List<ConversionPair>, Result<void>)> clearRecents() async {
    final before = _recents.pairs.value;
    return (before, await _recents.replaceAll(const []));
  }

  /// Puts recents back (Undo); the switch stays as it is.
  Future<Result<void>> restoreRecents(List<ConversionPair> pairs) =>
      _recents.replaceAll(pairs);

  @override
  void dispose() {
    _settings.precision.removeListener(notifyListeners);
    _settings.rememberRecents.removeListener(notifyListeners);
    _recents.pairs.removeListener(notifyListeners);
    setPrecision.dispose();
    super.dispose();
  }
}
