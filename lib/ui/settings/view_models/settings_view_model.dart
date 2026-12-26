import 'package:flutter/foundation.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_text/serenity_text.dart';

import 'package:units/data/repositories/units_settings_repository.dart';

/// The settings screen: units' Conversion section (F14; core's shell rows
/// come with UNT-14).
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required this._settings}) {
    _settings.precision.addListener(notifyListeners);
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

  /// Saves a new precision; an error means it applies to this session only.
  late final Command1<void, DigitPrecision> setPrecision;

  DigitPrecision get precision => _settings.precision.value;

  @override
  void dispose() {
    _settings.precision.removeListener(notifyListeners);
    setPrecision.dispose();
    super.dispose();
  }
}
