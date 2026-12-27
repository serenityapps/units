import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_core/testing.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:serenity_time/testing.dart';
import 'package:units/data/repositories/favorites_repository.dart';
import 'package:units/data/repositories/recents_repository.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';
import 'package:units/domain/conversion/mixed_unit_formatter.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/conversion_pair.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_converter.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/converter/view_models/converter_view_model.dart';
import 'package:units/ui/core/unit_labels.dart';

import '../../../../testing/fakes/fake_converter_state_repository.dart';

const metreToKilometre = ConverterState(
  category: UnitCategory.length,
  from: UnitId('metre'),
  to: UnitId('kilometre'),
  text: '1',
);

void main() {
  late FakeClock clock;
  late FakeConverterStateRepository repo;
  late FakeClipboardService clipboard;
  late FakeHaptics haptics;
  late InMemoryUnitsSettingsRepository settings;
  late PrefsFavoritesRepository favorites;
  late PrefsRecentsRepository recents;
  final catalog = ConstUnitCatalogRepository();

  Unit unit(String id) => (catalog.byId(UnitId(id)) as Ok<Unit>).value;

  /// Most tests start on metre → kilometre, "1" (the pre-F13 default, kept
  /// so their numbers stay readable); [fresh] starts with nothing saved.
  ConverterViewModel make({
    ConverterState? saved,
    UnitCatalogRepository? units,
    String locale = 'en',
    bool fresh = false,
    String? region,
  }) {
    repo.stored = fresh ? null : (saved ?? metreToKilometre);
    return ConverterViewModel(
      catalog: units ?? catalog,
      engine: const ConversionEngine(),
      stateRepository: repo,
      settings: settings,
      favorites: favorites,
      recents: recents,
      clipboard: clipboard,
      haptics: haptics,
      clock: clock,
      locale: locale,
      region: region,
    );
  }

  setUp(() {
    clock = FakeClock();
    repo = FakeConverterStateRepository();
    clipboard = FakeClipboardService();
    haptics = FakeHaptics();
    settings = InMemoryUnitsSettingsRepository();
    final prefs = Prefs(appKey: 'units', stores: memoryKeyValueStores());
    favorites = PrefsFavoritesRepository(prefs);
    recents = PrefsRecentsRepository(prefs);
  });

  test('with nothing saved: length, the regional pair, "1"', () {
    final vm = make(fresh: true);
    expect(vm.category, UnitCategory.length);
    expect(vm.from, unit('metre'));
    expect(vm.to, unit('foot'));
    expect(vm.text, '1');
    expect(vm.result, const ResultValue('3.280839895'));
    expect(vm.inputInvalid, isFalse);
    expect(vm.canCopy, isTrue);
    expect(vm.categories, UnitCategory.values);
    expect(vm.unitsIn(UnitCategory.mass), catalog.unitsIn(UnitCategory.mass));
  });

  test('restores a saved state (F2)', () {
    final vm = make(
      saved: const ConverterState(
        category: UnitCategory.length,
        from: UnitId('foot'),
        to: UnitId('metre'),
        text: '3',
      ),
    );
    expect(vm.from, unit('foot'));
    expect(vm.to, unit('metre'));
    expect(vm.text, '3');
    expect(vm.result, const ResultValue('0.9144'));
  });

  test('a saved state with unknown or mismatched ids falls back', () {
    for (final saved in const [
      ConverterState(
        category: UnitCategory.length,
        from: UnitId('furlong'),
        to: UnitId('metre'),
        text: '3',
      ),
      ConverterState(
        category: UnitCategory.length,
        from: UnitId('metre'),
        to: UnitId('gram'),
        text: '3',
      ),
    ]) {
      final vm = make(saved: saved);
      expect(vm.from, unit('metre'));
      expect(vm.to, unit('foot'));
      expect(vm.text, '1');
    }
  });

  test('a category with one unit pairs it with itself', () {
    final vm = make(
      units: ConstUnitCatalogRepository(
        units: const [
          Unit(UnitId('metre'), 'm', UnitCategory.length, Affine(1)),
        ],
      ),
    );
    expect(vm.from, vm.to);
  });

  group('result', () {
    test('converts as the text changes, and notifies', () {
      final vm = make();
      var notified = 0;
      vm
        ..addListener(() => notified++)
        ..setText('2500');
      expect(vm.result, const ResultValue('2.5'));
      expect(notified, 1);
      vm.setText('2500');
      expect(notified, 1, reason: 'same text is not a change');
    });

    test('text that is not a number has no result', () {
      final vm = make()..setText('abc');
      expect(vm.result, const NoResult());
      expect(vm.inputInvalid, isTrue);
      expect(vm.canCopy, isFalse);
    });

    test('an overflow shows "too large", with nothing to copy', () {
      final vm = make()
        ..pickFrom(unit('kilometre'))
        ..pickTo(unit('micrometre'))
        ..setText('1e300');
      expect(vm.result, const ResultTooLarge());
      expect(vm.inputInvalid, isFalse);
      expect(vm.canCopy, isFalse);
    });

    test('0 into or out of L/100 km has no answer', () {
      final vm = make()
        ..setCategory(UnitCategory.fuelEconomy)
        ..setText('0');
      expect(vm.from, unit('kilometrePerLitre'));
      expect(vm.to, unit('litrePer100Kilometres'));
      expect(vm.result, const ResultZeroInReciprocal());
      expect(vm.canCopy, isFalse);
      vm.setText('20');
      expect(vm.result, const ResultValue('5'));
    });

    test('formats for the locale', () {
      final vm = make(locale: 'pt')..setText('1500000');
      expect(vm.result, const ResultValue('1.500'));
      var notified = 0;
      vm
        ..addListener(() => notified++)
        ..setLocale('pt');
      expect(notified, 0);
      vm.setLocale('en');
      expect(vm.result, const ResultValue('1,500'));
      expect(notified, 1);
    });

    test('auto shows up to 10 significant digits (F11)', () {
      final vm = make()
        ..pickTo(unit('kilometre'))
        ..pickFrom(unit('mile'))
        ..setText('1');
      expect(vm.result, const ResultValue('1.609344'));
      vm
        ..pickFrom(unit('foot'))
        ..pickTo(unit('yard'));
      expect(vm.result, const ResultValue('0.3333333333'));
      vm
        ..pickFrom(unit('micrometre'))
        ..pickTo(unit('kilometre'));
      expect(vm.result, const ResultValue('1E-9'));
    });

    test('a precision change applies to the visible result at once', () async {
      final vm = make()
        ..pickFrom(unit('foot'))
        ..pickTo(unit('yard'));
      var heard = 0;
      vm.addListener(() => heard++);
      await settings.setPrecision(const DigitPrecision.fixed(2));
      expect(vm.result, const ResultValue('0.33'));
      expect(heard, 1);
      await settings.setPrecision(const DigitPrecision.fixed(0));
      expect(vm.result, const ResultValue('0'));
      await vm.copyResult.execute();
      expect(clipboard.copies.single.text, '0');
      vm.dispose();
      await settings.setPrecision(const DigitPrecision.fixed(4));
      expect(heard, 2, reason: 'no longer listening');
    });

    test('ResultValue equality', () {
      expect(const ResultValue('1'), const ResultValue('1'));
      expect(const ResultValue('1').hashCode, const ResultValue('1').hashCode);
      expect(const ResultValue('1'), isNot(const ResultValue('2')));
    });
  });

  group('pair', () {
    test('swap exchanges from and to and keeps the value', () {
      final vm = make()
        ..setText('1')
        ..swap();
      expect(vm.from, unit('kilometre'));
      expect(vm.to, unit('metre'));
      expect(vm.result, const ResultValue('1,000'));
    });

    test('pickFrom and pickTo', () {
      final vm = make()
        ..pickFrom(unit('foot'))
        ..pickTo(unit('inch'));
      expect(vm.result, const ResultValue('12'));
    });

    test('setCategory takes its default pair and keeps the text', () {
      final vm = make()
        ..setText('100')
        ..setCategory(UnitCategory.temperature);
      expect(vm.category, UnitCategory.temperature);
      expect(vm.from, unit('celsius'));
      expect(vm.to, unit('fahrenheit'));
      expect(vm.text, '100');
      var notified = 0;
      vm
        ..addListener(() => notified++)
        ..setCategory(UnitCategory.temperature);
      expect(notified, 0);
    });

    test('a unit outside the catalog is a programming error', () {
      final vm = make();
      expect(
        () => vm.pickTo(
          const Unit(UnitId('furlong'), 'fur', UnitCategory.length, Affine(1)),
        ),
        throwsStateError,
      );
    });
  });

  group('saving', () {
    test('saves 300 ms after the last change, once', () async {
      final vm = make()..setText('3');
      clock.elapse(const Duration(milliseconds: 299));
      vm.setText('30');
      clock.elapse(const Duration(milliseconds: 299));
      expect(repo.saves, isEmpty);
      clock.elapse(const Duration(milliseconds: 1));
      await pumpEventQueue();
      expect(repo.saves.single.text, '30');
      vm.dispose();
    });

    test('onPaused before the delay saves at once', () async {
      final vm = make()..setText('3');
      await vm.onPaused();
      expect(repo.saves.single.text, '3');
      clock.elapse(const Duration(seconds: 1));
      await pumpEventQueue();
      expect(repo.saves, hasLength(1), reason: 'the timer was cancelled');
      await vm.onPaused();
      expect(repo.saves, hasLength(1), reason: 'nothing pending');
    });

    test('a failed save is logged, the screen keeps working', () async {
      repo.error = Exception('disk full');
      final vm = make()..setText('3');
      await vm.onPaused();
      expect(repo.saves, isEmpty);
      expect(vm.result, const ResultValue('0.003'));
    });

    test('dispose writes a change still waiting for its save', () async {
      make()
        ..setText('7')
        ..dispose();
      await pumpEventQueue();
      expect(repo.saves.single.text, '7');
      expect(clock.pendingTimers, 0);
    });

    test('dispose with nothing pending saves nothing', () async {
      make().dispose();
      await pumpEventQueue();
      expect(repo.saves, isEmpty);
    });
  });

  group('input (F3)', () {
    const settle = ConverterViewModel.settleDelay;

    test('"1,000" in en is a thousand, with a "Read as" hint', () {
      final vm = make()..setText('1,000');
      expect(vm.result, const ResultValue('1'));
      expect(vm.hint, const ReadAs('1000'));
      vm.setText('1000');
      expect(vm.hint, isNull);
    });

    test('pt grouping and decimal comma', () {
      final vm = make(locale: 'pt')..setText('1.234,5');
      expect(vm.hint, const ReadAs('1234,5'));
      expect(vm.result, const ResultValue('1,2345'));
    });

    test('the locale decides how the text is read', () {
      final vm = make()..setText('1.000');
      expect(vm.result, const ResultValue('0.001'));
      vm.setLocale('pt');
      expect(vm.result, const ResultValue('1'));
    });

    test('fractions and the Unicode minus', () {
      final vm = make()
        ..pickTo(unit('centimetre'))
        ..setText('1 1/2');
      expect(vm.result, const ResultValue('150'));
      vm.setText('\u22122');
      expect(vm.result, const ResultValue('-200'));
    });

    test('"5 km" while from is mi switches to kilometre once settled', () {
      final vm = make()
        ..pickFrom(unit('mile'))
        ..pickTo(unit('metre'))
        ..setText('5 km');
      expect(vm.from, unit('mile'), reason: 'not settled yet');
      expect(vm.result, const ResultValue('8,046.72'));
      clock.elapse(settle);
      expect(vm.from, unit('kilometre'));
      expect(vm.to, unit('metre'));
      expect(vm.text, '5');
      expect(vm.result, const ResultValue('5,000'));
      expect(vm.autoSwitch.value, unit('kilometre'));
      expect(vm.hint, isNull);
    });

    test('a suffix naming the to unit swaps the pair', () {
      final vm = make()..setText('5 km');
      clock.elapse(settle);
      expect(vm.from, unit('kilometre'));
      expect(vm.to, unit('metre'));
    });

    test('a suffix of another category switches the category too', () {
      final vm = make()..setText('2 kg');
      clock.elapse(settle);
      expect(vm.category, UnitCategory.mass);
      expect(vm.from, unit('kilogram'));
      expect(vm.to, unit('pound'));
      expect(vm.result, const ResultValue('4.409245244'));
      vm.setText('3 lb');
      clock.elapse(settle);
      expect(vm.from, unit('pound'));
      expect(vm.to, unit('kilogram'));
    });

    test('switching to another category takes its default partner', () {
      final vm = make()..setText('20 °F');
      clock.elapse(settle);
      expect(vm.category, UnitCategory.temperature);
      expect(vm.from, unit('fahrenheit'));
      expect(vm.to, unit('celsius'), reason: 'the default from of °C → °F');
    });

    test('the same unit twice notifies autoSwitch twice', () {
      final vm = make();
      var heard = 0;
      vm.autoSwitch.addListener(() => heard++);
      vm.setText('5 kg');
      clock.elapse(settle);
      vm.setText('6 kg');
      clock.elapse(settle);
      expect(heard, greaterThanOrEqualTo(2));
      expect(vm.autoSwitch.value, unit('kilogram'));
    });

    test('with labels, names and aliases in the language name units', () {
      final vm = make(locale: 'pt')
        ..setLabels(AppUnitLabels(lookupAppLocalizations(const Locale('pt'))))
        ..setText('5 polegadas');
      clock.elapse(settle);
      expect(vm.from, unit('inch'));
      vm.setText('100 kph');
      clock.elapse(settle);
      expect(vm.from, unit('kilometrePerHour'));
      vm.setText('2 Libra');
      clock.elapse(settle);
      expect(vm.from, unit('pound'));
    });

    test('"5 kmh" keeps the unit and hints what was ignored', () {
      final vm = make()..setText('5 kmh');
      expect(vm.hint, isNull, reason: 'not settled yet');
      clock.elapse(settle);
      expect(vm.from, unit('metre'));
      expect(vm.text, '5 kmh');
      expect(vm.hint, const ReadAsIgnoring('5', 'kmh'));
      expect(vm.result, const ResultValue('0.005'));
      vm.setText('5');
      expect(vm.hint, isNull);
    });

    test('only the last keystroke settles', () {
      final vm = make()..setText('5 m');
      clock.elapse(settle - const Duration(milliseconds: 1));
      vm.setText('5 mi');
      clock.elapse(settle - const Duration(milliseconds: 1));
      expect(vm.from, unit('metre'));
      clock.elapse(const Duration(milliseconds: 1));
      expect(vm.from, unit('mile'));
    });

    test('invalid input settles to nothing and keeps the text', () {
      final vm = make()..setText('abc');
      clock.elapse(settle);
      expect(vm.text, 'abc');
      expect(vm.inputInvalid, isTrue);
      expect(vm.hint, isNull);
    });

    test('dispose cancels a pending settle', () async {
      make()
        ..setText('5 km')
        ..dispose();
      await pumpEventQueue();
      expect(clock.pendingTimers, 0);
    });

    test('hint equality', () {
      expect(const ReadAs('1'), const ReadAs('1'));
      expect(const ReadAs('1').hashCode, const ReadAs('1').hashCode);
      expect(const ReadAs('1'), isNot(const ReadAs('2')));
      expect(const ReadAsIgnoring('1', 'x'), const ReadAsIgnoring('1', 'x'));
      expect(
        const ReadAsIgnoring('1', 'x').hashCode,
        const ReadAsIgnoring('1', 'x').hashCode,
      );
      expect(
        const ReadAsIgnoring('1', 'x'),
        isNot(const ReadAsIgnoring('1', 'y')),
      );
    });
  });

  group('F5: search', () {
    ConverterViewModel withLabels([String locale = 'en']) =>
        make()
          ..setLabels(AppUnitLabels(lookupAppLocalizations(Locale(locale))));

    test('no results before labels or for a blank query', () {
      final vm = make()..setQuery('psi');
      expect(vm.searching, isTrue);
      expect(vm.searchResults, isEmpty);
      vm.setQuery('  ');
      expect(vm.searching, isFalse);
    });

    test('"psi" groups Pressure first, psi first; notifies once', () {
      final vm = withLabels();
      var notified = 0;
      vm
        ..addListener(() => notified++)
        ..setQuery('psi')
        ..setQuery('psi');
      expect(notified, 1);
      expect(vm.query, 'psi');
      expect(vm.searchResults.first.category, UnitCategory.pressure);
      expect(vm.searchResults.first.units.first, unit('psi'));
    });

    test('labels set later re-run the current query', () {
      final vm = make()
        ..setQuery('polegada')
        ..setLabels(AppUnitLabels(lookupAppLocalizations(const Locale('pt'))));
      expect(vm.searchResults.first.units.first, unit('inch'));
    });

    test('a unit of another category becomes from, with its partner', () {
      final vm = withLabels()
        ..setQuery('psi')
        ..applySearchResult(unit('psi'));
      expect(vm.category, UnitCategory.pressure);
      expect(vm.from, unit('psi'));
      expect(vm.to, isNot(unit('psi')));
      expect(vm.query, isEmpty);
      expect(vm.searchResults, isEmpty);
    });

    test('a unit of this category becomes the to unit', () {
      final vm = withLabels()..applySearchResult(unit('foot'));
      expect(vm.from, unit('metre'));
      expect(vm.to, unit('foot'));
    });

    test('the from unit itself swaps the pair', () {
      final vm = withLabels()..applySearchResult(unit('metre'));
      expect(vm.from, unit('kilometre'));
      expect(vm.to, unit('metre'));
    });

    test('clearSearch empties the query', () {
      final vm = withLabels()
        ..setQuery('psi')
        ..clearSearch();
      expect(vm.searching, isFalse);
    });
  });

  group('picking across categories', () {
    test('pickFrom another category brings its partner as to', () {
      final vm = make()..pickFrom(unit('bar'));
      expect(vm.category, UnitCategory.pressure);
      expect(vm.from, unit('bar'));
      expect(vm.to.category, UnitCategory.pressure);
      expect(vm.to, isNot(unit('bar')));
    });

    test('pickTo another category brings its partner as from', () {
      final vm = make()..pickTo(unit('gram'));
      expect(vm.category, UnitCategory.mass);
      expect(vm.to, unit('gram'));
      expect(vm.from.category, UnitCategory.mass);
      expect(vm.from, isNot(unit('gram')));
    });
  });

  group('F6, F7: favorites and recents', () {
    ConversionPair pairOf(String a, String b) =>
        ConversionPair(UnitId(a), UnitId(b));

    Future<void> convert(ConverterViewModel vm, String text) async {
      vm.setText(text);
      clock.elapse(ConverterViewModel.settleDelay);
      await Future<void>.delayed(Duration.zero);
    }

    test('☆ adds the current pair, again removes it', () async {
      final vm = make();
      expect(vm.isFavorite, isFalse);
      await vm.toggleFavorite.execute();
      expect(vm.isFavorite, isTrue);
      expect(vm.chips.single.pair, pairOf('metre', 'kilometre'));
      expect(vm.chips.single.favorite, isTrue);
      await vm.toggleFavorite.execute();
      expect(vm.isFavorite, isFalse);
      expect(vm.chips, isEmpty);
    });

    test('a settled typed value records the pair as a recent', () async {
      final vm = make();
      await convert(vm, '5');
      vm.pickTo(unit('foot'));
      await convert(vm, '6');
      vm.setCategory(UnitCategory.mass);
      await convert(vm, '7');
      expect(vm.chips.map((c) => c.pair), [
        pairOf('kilogram', 'pound'),
        pairOf('metre', 'foot'),
        pairOf('metre', 'kilometre'),
      ]);
      expect(vm.chips.every((c) => !c.favorite), isTrue);
    });

    test(
      'no recent for an invalid value, with recents off, or a favorite',
      () async {
        final vm = make();
        await convert(vm, 'x');
        expect(vm.chips, isEmpty);
        await settings.setRememberRecents(false);
        await convert(vm, '2');
        expect(vm.chips, isEmpty);
        await settings.setRememberRecents(true);
        await vm.toggleFavorite.execute();
        await convert(vm, '3');
        expect(vm.chips.map((c) => c.favorite), [true]);
      },
    );

    test('favoriting a recent moves it out of recents', () async {
      final vm = make();
      await convert(vm, '5');
      expect(vm.chips.single.favorite, isFalse);
      await vm.toggleFavorite.execute();
      expect(vm.chips.single.favorite, isTrue);
      expect(recents.pairs.value, isEmpty);
    });

    test('remove returns the list before; restore puts it back', () async {
      final vm = make();
      await favorites.replaceAll([
        pairOf('psi', 'bar'),
        pairOf('metre', 'foot'),
      ]);
      final chip = vm.chips.first;
      final (before, result) = await vm.removeFavorite(chip.pair);
      expect(result, isA<Ok<void>>());
      expect(vm.chips.map((c) => c.pair), [pairOf('metre', 'foot')]);
      await vm.restoreFavorites(before);
      expect(vm.chips.map((c) => c.pair), [
        pairOf('psi', 'bar'),
        pairOf('metre', 'foot'),
      ]);
    });

    test('a chip applies its pair and category, keeping the value', () async {
      final vm = make()..setText('2');
      await favorites.add(pairOf('psi', 'bar'));
      vm.applyPair(vm.chips.single);
      expect(vm.category, UnitCategory.pressure);
      expect(vm.from, unit('psi'));
      expect(vm.to, unit('bar'));
      expect(vm.text, '2');
    });

    test('saved pairs with unknown or mismatched units are left out', () async {
      await favorites.replaceAll([
        pairOf('nope', 'bar'),
        pairOf('psi', 'metre'),
        pairOf('psi', 'nope'),
        pairOf('psi', 'bar'),
      ]);
      final vm = make();
      expect(vm.chips.map((c) => c.pair), [pairOf('psi', 'bar')]);
    });

    test('a failed recent write is logged, not fatal', () async {
      final store = MemoryKeyValueStore()..writeError = Exception('full');
      recents = PrefsRecentsRepository(
        Prefs(
          appKey: 'units',
          stores: KeyValueStores(
            backedUp: store,
            deviceLocal: MemoryKeyValueStore(),
            session: MemoryKeyValueStore(),
          ),
        ),
      );
      final vm = make();
      await convert(vm, '5');
      expect(vm.chips.single.pair, pairOf('metre', 'kilometre'));
    });

    test('chips compare by pair and kind', () {
      final a = PairChip(
        pair: pairOf('psi', 'bar'),
        from: unit('psi'),
        to: unit('bar'),
        favorite: true,
      );
      final b = PairChip(
        pair: pairOf('psi', 'bar'),
        from: unit('psi'),
        to: unit('bar'),
        favorite: true,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(
        a,
        isNot(
          PairChip(
            pair: pairOf('psi', 'bar'),
            from: unit('psi'),
            to: unit('bar'),
            favorite: false,
          ),
        ),
      );
    });
  });

  group('F9, F10: all units and mixed results', () {
    test('1.8 m → ft shows 5 ft 10.9 in', () {
      final vm = make()
        ..pickTo(unit('foot'))
        ..setText('1.8');
      expect(vm.mixed, const MixedResult(MixedKind.feetInches, '5', '10.9'));
      expect(
        vm.mixed.hashCode,
        const MixedResult(MixedKind.feetInches, '5', '10.9').hashCode,
      );
    });

    test('a whole minor part has no decimals; Portuguese formats', () {
      final vm = make(locale: 'pt')
        ..pickTo(unit('inch'))
        ..setText('0,3048');
      expect(vm.mixed, const MixedResult(MixedKind.feetInches, '1', '0'));
      vm
        ..setText('3,3')
        ..setCategory(UnitCategory.mass)
        ..pickFrom(unit('kilogram'))
        ..pickTo(unit('pound'));
      expect(vm.mixed, const MixedResult(MixedKind.poundsOunces, '7', '4,4'));
    });

    test('no mixed line for other units, small values or no result', () {
      final vm = make();
      expect(vm.mixed, isNull);
      vm
        ..pickTo(unit('foot'))
        ..setText('0.1');
      expect(vm.mixed, isNull);
      vm.setText('x');
      expect(vm.mixed, isNull);
      vm
        ..setText('1${'0' * 300}')
        ..pickFrom(unit('kilometre'));
      expect(vm.mixed, isNull);
    });

    test('all units lists every unit of the category with its value', () {
      final vm = make()..setText('1');
      final rows = vm.allUnits;
      expect(rows.map((r) => r.unit), catalog.unitsIn(UnitCategory.length));
      expect(rows.first, AllUnitsRow(unit('metre'), '1'));
      expect(rows.firstWhere((r) => r.unit == unit('centimetre')).text, '100');
      expect(rows.first.hashCode, AllUnitsRow(unit('metre'), '1').hashCode);
      expect(vm.fromText, '1');
    });

    test('no value in a unit shows as null; nothing while invalid', () {
      final vm = make()
        ..setCategory(UnitCategory.fuelEconomy)
        ..pickFrom(unit('litrePer100Kilometres'))
        ..setText('0');
      expect(
        vm.allUnits.firstWhere((r) => r.unit == unit('kilometrePerLitre')).text,
        isNull,
      );
      vm.setText('x');
      expect(vm.allUnits, isEmpty);
      expect(vm.fromText, isNull);
    });

    test('copyValue copies the text given, with the haptic', () async {
      final vm = make();
      await vm.copyValue.execute('100');
      expect(clipboard.copies.single.text, '100');
      expect(haptics.played, ['success']);
    });
  });

  group('F13: regional defaults', () {
    test('US opens on ft → m; BR on m → ft; GB on mi → km', () {
      expect(make(fresh: true, region: 'US').from, unit('foot'));
      expect(make(fresh: true, region: 'US').to, unit('metre'));
      expect(make(fresh: true, region: 'BR').from, unit('metre'));
      expect(make(fresh: true, region: 'BR').to, unit('foot'));
      expect(make(fresh: true, region: 'GB').from, unit('mile'));
    });

    test('a category switch uses the region; the saved state wins', () {
      final vm = make(fresh: true, region: 'US')
        ..setCategory(UnitCategory.temperature);
      expect(vm.from, unit('fahrenheit'));
      expect(vm.to, unit('celsius'));
      expect(make(region: 'US').to, unit('kilometre'));
    });

    test('a catalog without a regional unit falls back to its first two', () {
      final vm = make(fresh: true, units: _OnlyKelvinAndCelsius(catalog))
        ..setCategory(UnitCategory.temperature);
      expect(vm.from, unit('kelvin'));
      expect(vm.to, unit('celsius'));
    });
  });

  group('copy', () {
    test('copies the number without the unit', () async {
      final vm = make()..setText('2500');
      await vm.copyResult.execute();
      expect(clipboard.copies.single.text, '2.5');
      expect(vm.copyResult.completed, isTrue);
      vm.setText('1');
      expect(vm.copyResult.completed, isFalse, reason: 'a change clears it');
    });

    test('a failed copy is an error, with no haptic', () async {
      clipboard.error = Exception('no clipboard');
      final vm = make();
      await vm.copyResult.execute();
      expect(vm.copyResult.error, isTrue);
      expect(haptics.played, isEmpty);
    });

    test('a copy plays the success haptic (F8)', () async {
      final vm = make();
      await vm.copyResult.execute();
      expect(haptics.played, ['success']);
    });

    test('the haptic respects the user switch', () async {
      haptics.enabled = false;
      final vm = make();
      await vm.copyResult.execute();
      expect(clipboard.copies, hasLength(1));
      expect(haptics.played, isEmpty);
    });

    test('copies with the unit symbol as the second form (F8)', () async {
      final vm = make()..setText('2500');
      expect(vm.copyText, '2.5');
      expect(vm.copyTextWithUnit, '2.5 km');
      await vm.copyResultWithUnit.execute();
      expect(clipboard.copies.single.text, '2.5 km');
      expect(vm.copyResultWithUnit.completed, isTrue);
      vm.swap();
      expect(vm.copyResultWithUnit.completed, isFalse);
    });

    test('nothing to copy while the input is invalid', () {
      final vm = make()..setText('abc');
      expect(vm.copyText, isNull);
      expect(vm.copyTextWithUnit, isNull);
    });
  });
}

/// The real catalog, with only kelvin and Celsius for temperature.
class _OnlyKelvinAndCelsius implements UnitCatalogRepository {
  _OnlyKelvinAndCelsius(this._real);

  final UnitCatalogRepository _real;

  @override
  List<UnitCategory> get categories => _real.categories;

  @override
  List<Unit> unitsIn(UnitCategory category) => [
    for (final u in _real.unitsIn(category))
      if (category != UnitCategory.temperature || u.id.value != 'fahrenheit') u,
  ];

  @override
  Result<Unit> byId(UnitId id) =>
      id.value == 'fahrenheit' ? Result.error(UnknownUnit(id)) : _real.byId(id);
}
