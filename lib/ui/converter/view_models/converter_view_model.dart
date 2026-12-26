import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_text/serenity_text.dart';

import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/data/repositories/favorites_repository.dart';
import 'package:units/data/repositories/recents_repository.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';
import 'package:units/domain/conversion/mixed_unit_formatter.dart';
import 'package:units/domain/conversion/regional_defaults.dart';
import 'package:units/domain/conversion/unit_input_splitter.dart';
import 'package:units/domain/conversion/unit_search.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/conversion_pair.dart';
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

/// A favorite or recent pair with its units, for the chips row (F6, F7).
@immutable
final class PairChip {
  const PairChip({
    required this.pair,
    required this.from,
    required this.to,
    required this.favorite,
  });

  final ConversionPair pair;
  final Unit from;
  final Unit to;
  final bool favorite;

  @override
  bool operator ==(Object other) =>
      other is PairChip && other.pair == pair && other.favorite == favorite;

  @override
  int get hashCode => Object.hash(pair, favorite);
}

/// The result in feet and inches or pounds and ounces (F10), numbers
/// formatted for the locale.
@immutable
final class MixedResult {
  const MixedResult(this.kind, this.major, this.minor);

  final MixedKind kind;
  final String major;
  final String minor;

  @override
  bool operator ==(Object other) =>
      other is MixedResult &&
      other.kind == kind &&
      other.major == major &&
      other.minor == minor;

  @override
  int get hashCode => Object.hash(kind, major, minor);
}

/// One row of "All units" (F9): the value in [unit], or null when it has
/// none there (too large, or 0 in a reciprocal unit).
@immutable
final class AllUnitsRow {
  const AllUnitsRow(this.unit, this.text);

  final Unit unit;
  final String? text;

  @override
  bool operator ==(Object other) =>
      other is AllUnitsRow && other.unit == unit && other.text == text;

  @override
  int get hashCode => Object.hash(unit, text);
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
    required this._favorites,
    required this._recents,
    required this._clipboard,
    required this._haptics,
    required this._clock,
    this._locale = 'en',
    this._region,
  }) {
    _parser = LocaleNumberParser(_locale);
    _formatter = SignificantFormatter(_locale);
    _settings.precision.addListener(_onPrecision);
    _settings.copyTipClosed.addListener(notifyListeners);
    _favorites.pairs.addListener(_onPairsChanged);
    _recents.pairs.addListener(_onPairsChanged);
    _splitter = UnitInputSplitter(_allUnits);
    _state = _restore();
    _from = _unit(_state.from);
    _to = _unit(_state.to);
    _recompute();
    copyResult = Command0<void>(() => _copy(_copyText!));
    copyResultWithUnit = Command0<void>(() => _copy(copyTextWithUnit!));
    toggleFavorite = Command0<void>(_toggleFavorite);
    copyValue = Command1<void, String>(_copy);
    _onPairsChanged();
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
  final FavoritesRepository _favorites;
  final RecentsRepository _recents;
  List<PairChip> _chips = const [];
  final ClipboardService _clipboard;
  final Haptics _haptics;
  final Clock _clock;
  String _locale;

  /// The device's region (F13); null uses the world (metric) defaults.
  final String? _region;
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
  double? _value;
  MixedResult? _mixed;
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

  /// Adds the current pair to favorites, or removes it (F6); an error means
  /// the change holds for this session only.
  late final Command0<void> toggleFavorite;

  ConversionPair get pair => ConversionPair(_from.id, _to.id);

  /// Whether the "Tap the result to copy it" tip shows under the result
  /// (F17): until the user closes it.
  bool get showCopyTip => !_settings.copyTipClosed.value;

  /// Closes the copy tip for good (it stays listed in Help and tips). A
  /// failed write hides it for this session only.
  Future<Result<void>> closeCopyTip() => _settings.closeCopyTip();

  /// Whether the current pair is a favorite (the ☆ toggle).
  bool get isFavorite => _favorites.pairs.value.contains(pair);

  /// Favorites (in the order added) then recents (newest first, favorites
  /// left out), each with units the catalog still has.
  List<PairChip> get chips => _chips;

  /// Copies a value from "All units" (F9).
  late final Command1<void, String> copyValue;

  /// The result as feet + inches or pounds + ounces, when to is one of
  /// those units and the result is at least one foot or pound (F10).
  MixedResult? get mixed => _mixed;

  /// The value typed (null when it isn't a number) in the from unit.
  String? get fromText => _value == null
      ? null
      : _formatter.format(_value!, p: _settings.precision.value);

  /// The value in every unit of the category, for "All units" (F9); empty
  /// while the input isn't a number.
  List<AllUnitsRow> get allUnits {
    final value = _value;
    if (value == null) return const [];
    return [
      for (final unit in _catalog.unitsIn(_state.category))
        AllUnitsRow(unit, switch (_engine.convert(value, _from, unit)) {
          Ok(:final value) => _formatter.format(
            value,
            p: _settings.precision.value,
          ),
          Error() => null,
        }),
    ];
  }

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

  void _onPairsChanged() {
    final favorites = _favorites.pairs.value;
    PairChip? chip(ConversionPair p, {required bool favorite}) {
      final from = _catalog.byId(p.from);
      final to = _catalog.byId(p.to);
      if (from case Ok(value: final f) when to is Ok<Unit>) {
        if (f.category == to.value.category) {
          return PairChip(pair: p, from: f, to: to.value, favorite: favorite);
        }
      }
      Log.warn('A saved pair names unknown units; left out');
      return null;
    }

    _chips = List.unmodifiable([
      for (final p in favorites) ?chip(p, favorite: true),
      for (final p in _recents.pairs.value)
        if (!favorites.contains(p)) ?chip(p, favorite: false),
    ]);
    notifyListeners();
  }

  Future<Result<void>> _toggleFavorite() async {
    final current = pair;
    if (isFavorite) return _favorites.remove(current);
    final added = await _favorites.add(current);
    // A favorite isn't also a recent.
    if (_recents.pairs.value.contains(current)) {
      await _recents.remove(current);
    }
    return added;
  }

  /// Removes a favorite chip (F6); returns the list before, for [restoreFavorites]
  /// (the view's Undo).
  Future<(List<ConversionPair>, Result<void>)> removeFavorite(
    ConversionPair pair,
  ) async {
    final before = _favorites.pairs.value;
    return (before, await _favorites.remove(pair));
  }

  Future<Result<void>> restoreFavorites(List<ConversionPair> pairs) =>
      _favorites.replaceAll(pairs);

  /// A chip was tapped: its pair (and category) become current; the typed
  /// value stays.
  void applyPair(PairChip chip) => _update(
    _state.copyWith(
      category: chip.from.category,
      from: chip.from.id,
      to: chip.to.id,
    ),
  );

  /// Records the current pair as a recent once a typed value settles with a
  /// result (F7), unless recents are off or the pair is a favorite.
  void _recordRecent() {
    if (_result is! ResultValue || !_settings.rememberRecents.value) return;
    if (isFavorite) return;
    unawaited(_saveRecent(pair));
  }

  Future<void> _saveRecent(ConversionPair pair) async {
    if (await _recents.record(pair) case Error(:final error)) {
      Log.warn('A recent pair could not be saved', error);
    }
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
    _settleSplit(split);
    _recordRecent();
  }

  void _settleSplit(SplitNumber split) {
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

  /// The unit to pair with [unit] in its category: the default to unit,
  /// or the default from unit when [unit] is the default to unit.
  Unit _partnerOf(Unit unit) {
    final (from, to) = _defaultPair(unit.category);
    return to.id == unit.id ? from : to;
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
        _value = null;
        _mixed = null;
        return;
      case NumberOk(value: final v, :final readAs):
        value = v;
        _value = v;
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
        _mixed = _mixedOf(value);
      case Error(error: ZeroInReciprocal()):
        _result = const ResultZeroInReciprocal();
        _copyText = null;
        _mixed = null;
      case Error():
        _result = const ResultTooLarge();
        _copyText = null;
        _mixed = null;
    }
  }

  MixedResult? _mixedOf(double value) {
    final split = MixedUnitFormatter.split(value, _to.id);
    if (split == null) return null;
    final minorPrecision = split.minor == split.minor.roundToDouble()
        ? const DigitPrecision.fixed(0)
        : const DigitPrecision.fixed(MixedUnitFormatter.minorDecimals);
    return MixedResult(
      split.kind,
      _formatter.format(
        split.major.toDouble(),
        p: const DigitPrecision.fixed(0),
      ),
      _formatter.format(split.minor, p: minorPrecision),
    );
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

  /// The regional default pair of [category] (F13), falling back to its
  /// first two units if the catalog lacks one of them.
  (Unit, Unit) _defaultPair(UnitCategory category) {
    final (fromId, toId) = RegionalDefaults.forRegion(category, _region);
    if ((_catalog.byId(fromId), _catalog.byId(toId))
        case (Ok(value: final from), Ok(value: final to))
        when from.category == category && to.category == category) {
      return (from, to);
    }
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
    _settings.copyTipClosed.removeListener(notifyListeners);
    copyResult.dispose();
    copyResultWithUnit.dispose();
    toggleFavorite.dispose();
    copyValue.dispose();
    _favorites.pairs.removeListener(_onPairsChanged);
    _recents.pairs.removeListener(_onPairsChanged);
    _autoSwitch.dispose();
    super.dispose();
  }
}
