import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:serenity_core/serenity_core.dart';

import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';
import 'package:units/domain/conversion/number_format.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';

/// What the result area shows.
@immutable
sealed class ConverterResult {
  const ConverterResult();
}

/// The input isn't a number: "—" and the field's error.
final class NoResult extends ConverterResult {
  const NoResult();
}

/// The answer overflowed: "Too large to show", nothing to copy.
final class ResultTooLarge extends ConverterResult {
  const ResultTooLarge();
}

/// A formatted answer, e.g. "212".
final class ResultValue extends ConverterResult {
  const ResultValue(this.text);

  final String text;

  @override
  bool operator ==(Object other) => other is ResultValue && other.text == text;

  @override
  int get hashCode => text.hashCode;
}

/// The converter screen's state and actions (units.md §8.1).
///
/// The view pushes the text field's value in with [setText] and reads
/// [result]; parsing, converting and formatting all happen here. The state
/// is saved [saveDelay] after the last change, and at once on [onPaused].
class ConverterViewModel extends ChangeNotifier {
  ConverterViewModel({
    required this._catalog,
    required this._engine,
    required this._stateRepository,
    required ClipboardService clipboard,
    required this._clock,
    this._locale = 'en',
  }) {
    _state = _restore();
    _from = _unit(_state.from);
    _to = _unit(_state.to);
    _recompute();
    copyResult = Command0<void>(() => clipboard.copy(_copyText!));
  }

  /// How long the state waits after the last change before it is saved.
  static const saveDelay = Duration(milliseconds: 300);

  final UnitCatalogRepository _catalog;
  final ConversionEngine _engine;
  final ConverterStateRepository _stateRepository;
  final Clock _clock;
  String _locale;

  late ConverterState _state;
  late Unit _from;
  late Unit _to;
  ConverterResult _result = const NoResult();
  String? _copyText;
  Timer? _saveTimer;

  /// Copies the result number (locale format, no unit). Enabled only while
  /// [canCopy].
  late final Command0<void> copyResult;

  UnitCategory get category => _state.category;
  Unit get from => _from;
  Unit get to => _to;

  /// The raw input, as typed or restored.
  String get text => _state.text;

  ConverterResult get result => _result;

  /// True when the text isn't a number (the field shows its error).
  bool get inputInvalid => _result is NoResult;

  bool get canCopy => _copyText != null;

  /// The categories and units the pickers offer.
  List<UnitCategory> get categories => _catalog.categories;
  List<Unit> get unitsInCategory => _catalog.unitsIn(_state.category);
  List<Unit> unitsIn(UnitCategory category) => _catalog.unitsIn(category);

  /// Follows the app's locale, for parsing and formatting.
  void setLocale(String locale) {
    if (locale == _locale) return;
    _locale = locale;
    _recompute();
    notifyListeners();
  }

  void setText(String text) {
    if (text == _state.text) return;
    _update(_state.copyWith(text: text));
  }

  void swap() => _update(_state.copyWith(from: _to.id, to: _from.id));

  void pickFrom(Unit unit) => _update(_state.copyWith(from: unit.id));

  void pickTo(Unit unit) => _update(_state.copyWith(to: unit.id));

  /// Switches category with its default pair; the typed value stays.
  void setCategory(UnitCategory category) {
    if (category == _state.category) return;
    final (from, to) = _defaultPair(category);
    _update(
      _state.copyWith(category: category, from: from.id, to: to.id),
    );
  }

  /// The app is going to the background: save now, not after the delay.
  Future<void> onPaused() async {
    if (_saveTimer == null) return;
    _saveTimer!.cancel();
    _saveTimer = null;
    await _save();
  }

  void _update(ConverterState next) {
    _state = next;
    _from = _unit(next.from);
    _to = _unit(next.to);
    _recompute();
    copyResult.clearResult();
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = _clock.timer(saveDelay, () {
      _saveTimer = null;
      unawaited(_save());
    });
  }

  Future<void> _save() async {
    final saved = await _stateRepository.save(_state);
    if (saved case Error(:final error)) {
      Log.warn('Converter state could not be saved', error);
    }
  }

  void _recompute() {
    final value = parseUserNumber(_state.text);
    if (value == null) {
      _result = const NoResult();
      _copyText = null;
      return;
    }
    switch (_engine.convert(value, _from, _to)) {
      case Ok(:final value):
        final text = formatResult(value, _locale);
        _result = ResultValue(text);
        _copyText = text;
      case Error():
        _result = const ResultTooLarge();
        _copyText = null;
    }
  }

  /// The saved state when its ids still fit the catalog, else the default.
  ConverterState _restore() {
    final saved = _stateRepository.load();
    if (saved != null) {
      final units = _catalog.unitsIn(saved.category).map((u) => u.id);
      if (units.contains(saved.from) && units.contains(saved.to)) {
        return saved;
      }
      Log.warn('Saved converter state names unknown units; using defaults');
    }
    final category = _catalog.categories.first;
    final (from, to) = _defaultPair(category);
    return ConverterState(
      category: category,
      from: from.id,
      to: to.id,
      text: '1',
    );
  }

  /// The first two units of [category] (regional defaults come in UNT-13).
  (Unit, Unit) _defaultPair(UnitCategory category) {
    final units = _catalog.unitsIn(category);
    return (units[0], units.length > 1 ? units[1] : units[0]);
  }

  Unit _unit(UnitId id) => switch (_catalog.byId(id)) {
    Ok(:final value) => value,
    // Ids come from the catalog or were checked in _restore.
    Error(:final error) => throw StateError('$error'),
  };

  @override
  void dispose() {
    // A change still waiting for its save is written now, not dropped.
    if (_saveTimer != null) {
      _saveTimer!.cancel();
      unawaited(_save());
    }
    copyResult.dispose();
    super.dispose();
  }
}
