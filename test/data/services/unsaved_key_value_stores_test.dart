import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:units/data/services/unsaved_key_value_stores.dart';

void main() {
  test('keeps every kind of value in memory, per store', () async {
    final stores = unsavedKeyValueStores();
    final store = stores.backedUp;
    expect(await store.setBool('b', true), isA<Ok<void>>());
    expect(await store.setInt('i', 2), isA<Ok<void>>());
    expect(await store.setDouble('d', 1.5), isA<Ok<void>>());
    expect(await store.setString('s', 'x'), isA<Ok<void>>());
    expect(
      [store.get('b'), store.get('i'), store.get('d'), store.get('s')],
      [true, 2, 1.5, 'x'],
    );
    expect(stores.session.get('s'), isNull);
    expect(stores.deviceLocal.get('s'), isNull);
    expect(await store.remove('s'), isA<Ok<void>>());
    expect(store.get('s'), isNull);
  });
}
