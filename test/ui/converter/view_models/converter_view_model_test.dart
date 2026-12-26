import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_core/testing.dart';
import 'package:serenity_time/testing.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_converter.dart';
import 'package:units/ui/converter/view_models/converter_view_model.dart';

import '../../../../testing/fakes/fake_converter_state_repository.dart';

void main() {
  late FakeClock clock;
  late FakeConverterStateRepository repo;
  late FakeClipboardService clipboard;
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
      clipboard: clipboard,
      clock: clock,
      locale: locale,
    );
  }

  setUp(() {
    clock = FakeClock();
    repo = FakeConverterStateRepository();
    clipboard = FakeClipboardService();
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
    expect(vm.unitsInCategory, catalog.unitsIn(UnitCategory.length));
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

  group('copy', () {
    test('copies the number without the unit', () async {
      final vm = make()..setText('2500');
      await vm.copyResult.execute();
      expect(clipboard.copies.single.text, '2.5');
      expect(vm.copyResult.completed, isTrue);
      vm.setText('1');
      expect(vm.copyResult.completed, isFalse, reason: 'a change clears it');
    });

    test('a failed copy is an error', () async {
      clipboard.error = Exception('no clipboard');
      final vm = make();
      await vm.copyResult.execute();
      expect(vm.copyResult.error, isTrue);
    });
  });
}
