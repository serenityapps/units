import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_text/serenity_text.dart';

import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';
import 'package:units/domain/conversion/unit_input_splitter.dart';
import 'package:units/domain/conversion/unit_search.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_labels.dart';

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

/// Zero to or from a reciprocal unit ("0 L/100 km"): no answer exists.
final class ResultZeroInReciprocal extends ConverterResult {
  const ResultZeroInReciprocal();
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

/// A line under the field saying how the input was read (F3).
@immutable
sealed class InputHint {
  const InputHint();
}

/// "Read as 1234": a separator was read as grouping.
final class ReadAs extends InputHint {
  const ReadAs(this.number);

  final String number;

  @override
  bool operator ==(Object other) => other is ReadAs && other.number == number;

  @override
  int get hashCode => number.hashCode;
}

/// 'Read as 5 (ignored "kmh")': trailing text that names no unit.
final class ReadAsIgnoring extends InputHint {
  const ReadAsIgnoring(this.number, this.suffix);

  final String number;
  final String suffix;

  @override
  bool operator ==(Object other) =>
      other is ReadAsIgnoring &&
      other.number == number &&
      other.suffix == suffix;

  @override
  int get hashCode => Object.hash(number, suffix);
}

/// The converter screen's state and actions (units.md §8.1).
///
/// The view pushes the text field's value in with [setText] and reads
/// [result]; parsing, converting and formatting all happen here. The state
/// is saved [saveDelay] after the last change, and at once on [onPaused].
///
/// Trailing text ("5 km") is split off [settleDelay] after the last
/// keystroke: a unit it names becomes the from unit (switching category if
/// needed) and [autoSwitch] fires so the view can announce it.
class ConverterViewModel extends ChangeNotifier {
  ConverterViewModel({
    required this._catalog,
    required this._engine,
    required this._stateRepository,
    required this._settings,
    required this._clipboard,
    required this._haptics,
    required this._clock,
    this._locale = 'en',
  }) {
    _parser = LocaleNumberParser(_locale);
    _formatter = SignificantFormatter(_locale);
    _settings.precision.addListener(_onPrecision);
    _splitter = UnitInputSplitter(_allUnits);
    _state = _restore();
    _from = _unit(_state.from);
    _to = _unit(_state.to);
    _recompute();
    copyResult = Command0<void>(() => _copy(_copyText!));
    copyResultWithUnit = Command0<void>(() => _copy(copyTextWithUnit!));
  }

  /// How long the state waits after the last change before it is saved.
  static const saveDelay = Duration(milliseconds: 300);

  /// How long the input must stay unchanged before trailing text is split
  /// off (F3; the same band as a settled result, F16).
  static const settleDelay = Duration(milliseconds: 500);

  final UnitCatalogRepository _catalog;
  final ConversionEngine _engine;
  final ConverterStateRepository _stateRepository;
  final UnitsSettingsRepository _settings;
  final ClipboardService _clipboard;
  final Haptics _haptics;
  final Clock _clock;
  String _locale;
  late LocaleNumberParser _parser;
  late SignificantFormatter _formatter;
  late UnitInputSplitter _splitter;
  UnitSearch? _search;
  String _query = '';
  List<UnitSearchGroup> _searchResults = const [];

  late ConverterState _state;
  late Unit _from;
  late Unit _to;
  ConverterResult _result = const NoResult();
  InputHint? _hint;
  String? _copyText;
  Timer? _saveTimer;
  Timer? _settleTimer;

  /// Trailing text found unmatched when the input settled; shown in [hint]
  /// until the text changes.
  String? _unmatchedSuffix;

  final _autoSwitch = ValueNotifier<Unit?>(null);

  /// Copies the result number (locale format, no unit). Enabled only while
  /// [canCopy].
  late final Command0<void> copyResult;

  /// Copies the result with its unit symbol ("212 °F"), F8's second form.
  late final Command0<void> copyResultWithUnit;

  /// What [copyResult] copies ("212"); null while there is nothing to copy.
  String? get copyText => _copyText;

  /// What [copyResultWithUnit] copies ("212 °F").
  String? get copyTextWithUnit {
    final text = _copyText;
    return text == null ? null : '$text ${_to.symbol}';
  }

  UnitCategory get category => _state.category;
  Unit get from => _from;
  Unit get to => _to;

  /// The raw input, as typed or restored.
  String get text => _state.text;

  ConverterResult get result => _result;

  /// How the input was read, when that isn't obvious; null otherwise.
  InputHint? get hint => _hint;

  /// The unit trailing text switched to, set each time it happens (the
  /// view announces "Converting from …"). Null until the first switch.
  ValueListenable<Unit?> get autoSwitch => _autoSwitch;

  /// True when the text isn't a number (the field shows its error).
  bool get inputInvalid => _result is NoResult;

  bool get canCopy => _copyText != null;

  /// The categories and units the pickers offer.
  List<UnitCategory> get categories => _catalog.categories;
  List<Unit> unitsIn(UnitCategory category) => _catalog.unitsIn(category);

  /// Follows the app's locale, for parsing and formatting.
  void setLocale(String locale) {
    if (locale == _locale) return;
    _locale = locale;
    _parser = LocaleNumberParser(locale);
    _formatter = SignificantFormatter(locale);
    _recompute();
    notifyListeners();
  }

  /// The precision setting changed (F11): reformat the visible result.
  void _onPrecision() {
    _recompute();
    notifyListeners();
  }

  /// The current language's unit names and aliases, so typed suffixes like
  /// "5 polegadas" or "5 kph" name a unit (F3).
  void setLabels(UnitLabels labels) {
    final all = _allUnits;
    _splitter = UnitInputSplitter(
      all,
      aliases: (u) => [labels.name(u), ...labels.aliases(u)],
    );
    _search = UnitSearch(all, labels);
    _runSearch();
  }

  /// What the home search field holds (F5).
  String get query => _query;

  /// True while the search field has text: results replace the converter.
  bool get searching => _query.trim().isNotEmpty;

  /// Units matching [query], grouped by category, best group first.
  List<UnitSearchGroup> get searchResults => _searchResults;

  void setQuery(String query) {
    if (query == _query) return;
    _query = query;
    _runSearch();
    notifyListeners();
  }

  void clearSearch() => setQuery('');

  void _runSearch() {
    _searchResults = _search?.searchGrouped(_query) ?? const [];
  }

  /// A search result was tapped (§6.3): a unit of another category becomes
  /// the from unit, with that category's default partner; one of this
  /// category becomes the to unit (the units swap when it is the from
  /// unit). The search clears.
  void applySearchResult(Unit unit) {
    _query = '';
    _runSearch();
    if (unit.category != _state.category) {
      pickFrom(unit);
    } else if (unit.id == _state.from) {
      swap();
    } else {
      pickTo(unit);
    }
  }

  List<Unit> get _allUnits => [
    for (final c in _catalog.categories) ..._catalog.unitsIn(c),
  ];

  void setText(String text) {
    if (text == _state.text) return;
    _unmatchedSuffix = null;
    _update(_state.copyWith(text: text));
    _settleTimer?.cancel();
    _settleTimer = _clock.timer(settleDelay, _settle);
  }

  void swap() => _update(_state.copyWith(from: _to.id, to: _from.id));

  /// [unit] becomes the from unit; from another category it brings that
  /// category and its default partner as the to unit.
  void pickFrom(Unit unit) {
    if (unit.category == _state.category) {
      _update(_state.copyWith(from: unit.id));
    } else {
      _update(
        _state.copyWith(
          category: unit.category,
          from: unit.id,
          to: _partnerOf(unit).id,
        ),
      );
    }
  }

  /// [unit] becomes the to unit; from another category it brings that
  /// category and its default partner as the from unit.
  void pickTo(Unit unit) {
    if (unit.category == _state.category) {
      _update(_state.copyWith(to: unit.id));
    } else {
      _update(
        _state.copyWith(
          category: unit.category,
          from: _partnerOf(unit).id,
          to: unit.id,
        ),
      );
    }
  }

  /// Switches category with its default pair; the typed value stays.
  void setCategory(UnitCategory category) {
    if (category == _state.category) return;
    final (from, to) = _defaultPair(category);
    _update(_state.copyWith(category: category, from: from.id, to: to.id));
  }

  /// The app is going to the background: save now, not after the delay.
  Future<void> onPaused() async {
    if (_saveTimer == null) return;
    _saveTimer!.cancel();
    _saveTimer = null;
    await _save();
  }

  /// The input settled: split off trailing text (F3).
  void _settle() {
    _settleTimer = null;
    final split = _splitter.split(_state.text, _parser, _state.category);
    if (split is! SplitNumber) return;
    final unit = split.unit;
    if (unit != null) {
      final ConverterState next;
      if (unit.category != _state.category) {
        next = _state.copyWith(
          category: unit.category,
          from: unit.id,
          to: _partnerOf(unit).id,
          text: split.numberText,
        );
      } else if (unit.id == _state.to) {
        next = _state.copyWith(
          from: unit.id,
          to: _state.from,
          text: split.numberText,
        );
      } else {
        next = _state.copyWith(from: unit.id, text: split.numberText);
      }
      _update(next);
      _autoSwitch
        ..value = null
        ..value = unit;
    } else if (split.ignoredSuffix != null) {
      _unmatchedSuffix = split.ignoredSuffix;
      _recompute();
      notifyListeners();
    }
  }

  /// The default to unit when [unit] becomes the from unit of its category.
  Unit _partnerOf(Unit unit) {
    final (from, to) = _defaultPair(unit.category);
    return from.id == unit.id ? to : from;
  }

  void _update(ConverterState next) {
    _state = next;
    _from = _unit(next.from);
    _to = _unit(next.to);
    _recompute();
    copyResult.clearResult();
    copyResultWithUnit.clearResult();
    notifyListeners();
    _saveTimer?.cancel();
    _saveTimer = _clock.timer(saveDelay, () {
      _saveTimer = null;
      unawaited(_save());
    });
  }

  /// Copies [text]; a haptic `success` follows when it worked (Haptics is
  /// silent when the user's switch is off).
  Future<Result<void>> _copy(String text) async {
    final copied = await _clipboard.copy(text);
    if (copied is Ok<void>) await _haptics.success();
    return copied;
  }

  Future<void> _save() async {
    final saved = await _stateRepository.save(_state);
    if (saved case Error(:final error)) {
      Log.warn('Converter state could not be saved', error);
    }
  }

  void _recompute() {
    final double value;
    switch (_parser.parse(_state.text)) {
      case NumberInvalid():
        _result = const NoResult();
        _hint = null;
        _copyText = null;
        return;
      case NumberOk(value: final v, :final readAs):
        value = v;
        final plain = SignificantFormatter(_locale).format(
          v,
          p: const DigitPrecision.auto(maxSignificant: 15),
          grouping: false,
        );
        final suffix = _unmatchedSuffix;
        _hint = suffix != null
            ? ReadAsIgnoring(plain, suffix)
            : readAs != null
            ? ReadAs(plain)
            : null;
    }
    switch (_engine.convert(value, _from, _to)) {
      case Ok(:final value):
        final text = _formatter.format(value, p: _settings.precision.value);
        _result = ResultValue(text);
        _copyText = text;
      case Error(error: ZeroInReciprocal()):
        _result = const ResultZeroInReciprocal();
        _copyText = null;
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
    _settleTimer?.cancel();
    _settings.precision.removeListener(_onPrecision);
    copyResult.dispose();
    copyResultWithUnit.dispose();
    _autoSwitch.dispose();
    super.dispose();
  }
}
