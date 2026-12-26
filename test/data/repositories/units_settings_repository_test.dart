import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:units/data/repositories/units_settings_repository.dart';

void main() {
  late MemoryKeyValueStore store;
  Prefs prefs() => memoryPrefs(
    appKey: 'units',
    stores: KeyValueStores(
      backedUp: store,
      deviceLocal: MemoryKeyValueStore(),
      session: MemoryKeyValueStore(),
    ),
  );

  setUp(() => store = MemoryKeyValueStore());

  test('missing or corrupt → auto', () {
    expect(
      PrefsUnitsSettingsRepository(prefs()).precision.value,
      const DigitPrecision.auto(),
    );
    store.values['units.v1.precision'] = 'fixed:99';
    expect(
      PrefsUnitsSettingsRepository(prefs()).precision.value,
      const DigitPrecision.auto(),
    );
  });

  test('setPrecision stores units.v1.precision and notifies', () async {
    final repo = PrefsUnitsSettingsRepository(prefs());
    var heard = 0;
    repo.precision.addListener(() => heard++);
    expect(
      await repo.setPrecision(const DigitPrecision.fixed(2)),
      isA<Ok<void>>(),
    );
    expect(store.values['units.v1.precision'], 'fixed:2');
    expect(heard, 1);
    expect(
      PrefsUnitsSettingsRepository(prefs()).precision.value,
      const DigitPrecision.fixed(2),
    );
  });

  test('a failed write is returned; the value still applies now', () async {
    store.writeError = Exception('disk full');
    final repo = PrefsUnitsSettingsRepository(prefs());
    expect(
      await repo.setPrecision(const DigitPrecision.fixed(1)),
      isA<Error<void>>(),
    );
    expect(repo.precision.value, const DigitPrecision.fixed(1));
  });

  test('InMemoryUnitsSettingsRepository', () async {
    final repo = InMemoryUnitsSettingsRepository();
    expect(repo.precision.value, const DigitPrecision.auto());
    expect(
      await repo.setPrecision(const DigitPrecision.fixed(4)),
      isA<Ok<void>>(),
    );
    expect(repo.precision.value, const DigitPrecision.fixed(4));
  });

  test('units.v1.copyTipClosed contract', () async {
    await expectPrefKeyContract(
      copyTipClosedKey,
      samples: [true, false],
      corrupt: ['yes', 1],
    );
  });

  test('the copy tip shows until closed, then never again (F17)', () async {
    final repo = PrefsUnitsSettingsRepository(prefs());
    expect(repo.copyTipClosed.value, isFalse);
    var heard = 0;
    repo.copyTipClosed.addListener(() => heard++);
    expect(await repo.closeCopyTip(), isA<Ok<void>>());
    expect(repo.copyTipClosed.value, isTrue);
    expect(heard, 1);
    expect(store.values['units.v1.copyTipClosed'], true);
    expect(PrefsUnitsSettingsRepository(prefs()).copyTipClosed.value, isTrue);
  });

  test('a failed tip write is returned; the tip is hidden now', () async {
    store.writeError = Exception('disk full');
    final repo = PrefsUnitsSettingsRepository(prefs());
    expect(await repo.closeCopyTip(), isA<Error<void>>());
    expect(repo.copyTipClosed.value, isTrue);
  });

  test('InMemoryUnitsSettingsRepository closes the tip', () async {
    final repo = InMemoryUnitsSettingsRepository();
    expect(repo.copyTipClosed.value, isFalse);
    expect(await repo.closeCopyTip(), isA<Ok<void>>());
    expect(repo.copyTipClosed.value, isTrue);
  });
}
