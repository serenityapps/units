import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_core/testing.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/ui/settings/view_models/settings_view_model.dart';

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
    final vm = SettingsViewModel(settings: settings);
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
}
