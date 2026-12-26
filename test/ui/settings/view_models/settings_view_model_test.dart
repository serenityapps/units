import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_core/testing.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:units/data/repositories/recents_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/models/conversion_pair.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/ui/settings/view_models/settings_view_model.dart';

PrefsRecentsRepository _recents() => PrefsRecentsRepository(
  Prefs(appKey: 'units', stores: memoryKeyValueStores()),
);

const _kmMi = ConversionPair(UnitId('kilometre'), UnitId('mile'));
const _kgLb = ConversionPair(UnitId('kilogram'), UnitId('pound'));

void main() {
  test('offers auto and fixed 0, 1, 2, 3, 4, 6, 8 (F11)', () {
    expect(SettingsViewModel.precisionChoices.map((p) => p.decimals), [
      null,
      0,
      1,
      2,
      3,
      4,
      6,
      8,
    ]);
  });

  test('setPrecision saves and notifies', () async {
    final settings = InMemoryUnitsSettingsRepository();
    final vm = SettingsViewModel(settings: settings, recents: _recents());
    var heard = 0;
    vm.addListener(() => heard++);
    expect(vm.precision, const DigitPrecision.auto());
    await vm.setPrecision.execute(const DigitPrecision.fixed(3));
    expect(vm.precision, const DigitPrecision.fixed(3));
    expect(settings.precision.value, const DigitPrecision.fixed(3));
    expect(vm.setPrecision.completed, isTrue);
    expect(heard, 1);
    vm.dispose();
    await settings.setPrecision(const DigitPrecision.auto());
    expect(heard, 1, reason: 'no longer listening');
  });

  test('a failed save is an error on the command', () async {
    final store = MemoryKeyValueStore()..writeError = Exception('disk full');
    final vm = SettingsViewModel(
      recents: _recents(),
      settings: PrefsUnitsSettingsRepository(
        memoryPrefs(
          appKey: 'units',
          stores: KeyValueStores(
            backedUp: store,
            deviceLocal: MemoryKeyValueStore(),
            session: MemoryKeyValueStore(),
          ),
        ),
      ),
    );
    await vm.setPrecision.execute(const DigitPrecision.fixed(1));
    expect(vm.setPrecision.error, isTrue);
    expect(vm.precision, const DigitPrecision.fixed(1));
  });

  group('F7: recents', () {
    late PrefsRecentsRepository recents;
    late InMemoryUnitsSettingsRepository settings;
    late SettingsViewModel vm;

    setUp(() async {
      recents = _recents();
      await recents.record(_kmMi);
      await recents.record(_kgLb);
      settings = InMemoryUnitsSettingsRepository();
      vm = SettingsViewModel(settings: settings, recents: recents);
    });

    test('clear empties the list and returns it for Undo', () async {
      expect(vm.hasRecents, isTrue);
      final (before, result) = await vm.clearRecents();
      expect(result, isA<Ok<void>>());
      expect(before, [_kgLb, _kmMi]);
      expect(vm.hasRecents, isFalse);
      await vm.restoreRecents(before);
      expect(recents.pairs.value, [_kgLb, _kmMi]);
    });

    test(
      'off stops recording and clears; Undo leaves the switch off',
      () async {
        expect(vm.rememberRecents, isTrue);
        final (before, result) = await vm.setRememberRecents(false);
        expect(result, isA<Ok<void>>());
        expect(vm.rememberRecents, isFalse);
        expect(vm.hasRecents, isFalse);
        await vm.restoreRecents(before);
        expect(vm.hasRecents, isTrue);
        expect(vm.rememberRecents, isFalse);
      },
    );

    test('on clears nothing', () async {
      await settings.setRememberRecents(false);
      final (before, _) = await vm.setRememberRecents(true);
      expect(before, isEmpty);
      expect(vm.hasRecents, isTrue);
    });

    test('a failed switch save keeps the list', () async {
      final store = MemoryKeyValueStore()..writeError = Exception('full');
      final failing = PrefsUnitsSettingsRepository(
        Prefs(
          appKey: 'units',
          stores: KeyValueStores(
            backedUp: store,
            deviceLocal: MemoryKeyValueStore(),
            session: MemoryKeyValueStore(),
          ),
        ),
      );
      final vm = SettingsViewModel(settings: failing, recents: recents);
      final (before, result) = await vm.setRememberRecents(false);
      expect(result, isA<Error<void>>());
      expect(before, isEmpty);
      expect(vm.hasRecents, isTrue);
    });
  });
}
