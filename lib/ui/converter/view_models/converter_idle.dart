import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:serenity_core/serenity_core.dart';

/// Units' idle moment for the supporter card (units.md §8.6, F15): true
/// while the converter is the screen on top, no text field has focus, the
/// keyboard is closed and the result hasn't changed for [settle].
///
/// The view feeds it what it sees; the timing runs on [Clock], so tests
/// drive it with a fake clock. [beforeIdle] runs each time it is about to
/// turn true (units records the foreground time so far there, so the card's
/// rules see this session's use too).
class ConverterIdle extends ChangeNotifier implements ValueListenable<bool> {
  ConverterIdle({
    required this._clock,
    this.beforeIdle,
    this.settle = const Duration(seconds: 2),
  });

  /// How long the result must stay the same (F15: "never within 2 s of a
  /// result change").
  final Duration settle;

  final Future<void> Function()? beforeIdle;
  final Clock _clock;

  bool _value = false;
  bool _onScreen = false;
  bool _fieldFocused = false;
  bool _keyboardOpen = false;
  bool _settled = false;
  bool _disposed = false;
  Object? _result;
  bool _hasResult = false;
  Timer? _timer;

  /// Counts calls to [_update], so an idle moment that ends while
  /// [beforeIdle] runs doesn't turn true afterwards.
  int _generation = 0;

  @override
  bool get value => _value;

  /// The converter is (or stops being) the route on top: a pushed screen
  /// or an open sheet ends the idle moment.
  bool get onScreen => _onScreen;
  set onScreen(bool on) {
    if (on == onScreen) return;
    _onScreen = on;
    _update();
  }

  /// A text field (value or search) has focus.
  bool get fieldFocused => _fieldFocused;
  set fieldFocused(bool focused) {
    if (focused == fieldFocused) return;
    _fieldFocused = focused;
    _update();
  }

  /// The on-screen keyboard covers part of the screen.
  bool get keyboardOpen => _keyboardOpen;
  set keyboardOpen(bool open) {
    if (open == keyboardOpen) return;
    _keyboardOpen = open;
    _update();
  }

  /// The result shown now (anything with ==); a different one restarts the
  /// [settle] wait.
  Object? get result => _result;
  set result(Object? result) {
    if (_hasResult && result == this.result) return;
    _hasResult = true;
    _result = result;
    _settled = false;
    _timer?.cancel();
    _timer = _clock.timer(settle, () {
      _settled = true;
      _update();
    });
    _update();
  }

  void _update() {
    final generation = ++_generation;
    final idle = _onScreen && !_fieldFocused && !_keyboardOpen && _settled;
    if (!idle) {
      _set(false);
      return;
    }
    if (_value) return;
    final before = beforeIdle;
    if (before == null) {
      _set(true);
      return;
    }
    unawaited(
      before().then((_) {
        if (!_disposed && generation == _generation) _set(true);
      }),
    );
  }

  void _set(bool value) {
    if (value == _value) return;
    _value = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
