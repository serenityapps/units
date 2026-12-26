import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:serenity_ui/serenity_ui.dart';
import 'package:units/app.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';

void main() {
  test('without stores, the app still works for the session', () async {
    final deps = composeDependencies(
      stores: null,
      clock: FakeClock(),
      supporterStore: FakeSupporterStore(),
    );
    const state = ConverterState(
      category: UnitCategory.mass,
      from: UnitId('gram'),
      to: UnitId('ounce'),
      text: '3',
    );
    expect(await deps.converterState.save(state), isA<Ok<void>>());
    expect(deps.converterState.load(), state);
    expect(deps.haptics.available, isTrue);
    expect(deps.clipboard, isA<SystemClipboardService>());
    expect(deps.supporter, isA<SupporterController>());
    expect(deps.appearance.value, SerenityAppearance.system);
  });

  test(
    'over opened stores, values reach them under the units prefix',
    () async {
      final stores = memoryKeyValueStores();
      final deps = composeDependencies(
        stores: stores,
        clock: FakeClock(),
        clipboard: FakeClipboardService(),
        supporterStore: FakeSupporterStore(),
      );
      await deps.haptics.setEnabled(false);
      expect(stores.backedUp.get('units.v1.haptics'), isFalse);
      expect(deps.haptics.enabled, isFalse);
    },
  );
}
