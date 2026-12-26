import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_core/testing.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:serenity_time/testing.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_converter.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/converter/view_models/converter_view_model.dart';
import 'package:units/ui/core/unit_labels.dart';

import '../../../../testing/fakes/fake_converter_state_repository.dart';

void main() {
  late FakeClock clock;
  late FakeConverterStateRepository repo;
  late FakeClipboardService clipboard;
  late FakeHaptics haptics;
  late InMemoryUnitsSettingsRepository settings;
  final catalog = ConstUnitCatalogRepository();

  Unit unit(String id) => (catalog.byId(UnitId(id)) as Ok<Unit>).value;

  ConverterViewModel make({
    ConverterState? saved,
    UnitCatalogRepository? units,
    String locale = 'en',
  }) {
    repo.stored = saved;
    return ConverterViewModel(
      catalog: units ?? catalog,
      engine: const ConversionEngine(),
      stateRepository: repo,
      settings: settings,
      clipboard: clipboard,
      haptics: haptics,
      clock: clock,
      locale: locale,
    );
  }

  setUp(() {
    clock = FakeClock();
    repo = FakeConverterStateRepository();
    clipboard = FakeClipboardService();
    haptics = FakeHaptics();
    settings = InMemoryUnitsSettingsRepository();
  });

  test('with nothing saved: first category, its first two units, "1"', () {
    final vm = make();
    expect(vm.category, UnitCategory.length);
    expect(vm.from, unit('metre'));
    expect(vm.to, unit('kilometre'));
    expect(vm.text, '1');
    expect(vm.result, const ResultValue('0.001'));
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
      expect(vm.to, unit('kilometre'));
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
      expect(vm.from, unit('kelvin'));
      expect(vm.to, unit('celsius'));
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
      expect(vm.to, unit('gram'));
      expect(vm.result, const ResultValue('2,000'));
      vm.setText('3 g');
      clock.elapse(settle);
      expect(vm.from, unit('gram'));
      expect(vm.to, unit('kilogram'));
    });

    test('switching to another category takes its default partner', () {
      final vm = make()..setText('20 °F');
      clock.elapse(settle);
      expect(vm.category, UnitCategory.temperature);
      expect(vm.from, unit('fahrenheit'));
      expect(vm.to, unit('kelvin'));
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
      final vm = make()..setQuery('polegada');
      vm.setLabels(AppUnitLabels(lookupAppLocalizations(const Locale('pt'))));
      expect(vm.searchResults.first.units.first, unit('inch'));
    });

    test('a unit of another category becomes from, with its partner', () {
      final vm = withLabels()..setQuery('psi');
      vm.applySearchResult(unit('psi'));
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
