import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_core/testing.dart';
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
}
