import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_core/testing.dart';
import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';

void main() {
  const state = ConverterState(
    category: UnitCategory.length,
    from: UnitId('metre'),
    to: UnitId('foot'),
    text: '1,5',
  );

  group('PrefsConverterStateRepository', () {
    late MemoryKeyValueStore store;
    late PrefsConverterStateRepository repo;

    setUp(() {
      store = MemoryKeyValueStore();
      repo = PrefsConverterStateRepository(
        memoryPrefs(
          appKey: 'units',
          stores: KeyValueStores(
            backedUp: store,
            deviceLocal: MemoryKeyValueStore(),
            session: MemoryKeyValueStore(),
          ),
        ),
      );
    });

    test('missing → null', () {
      expect(repo.load(), isNull);
    });

    test('saves under units.v1.state in the documented shape', () async {
      expect(await repo.save(state), isA<Ok<void>>());
      expect(
        store.values['units.v1.state'],
        '{"c":"length","f":"metre","t":"foot","v":"1,5"}',
      );
      expect(repo.load(), state);
    });

    test('corrupt values fall back to null', () {
      for (final raw in <Object>[
        'not json',
        '[1]',
        '{"c":"length","f":"metre","t":"foot"}',
        '{"c":"furlongs","f":"metre","t":"foot","v":"1"}',
        '{"c":"length","f":1,"t":"foot","v":"1"}',
        42,
      ]) {
        store.values['units.v1.state'] = raw;
        expect(repo.load(), isNull, reason: '$raw');
      }
    });

    test('a failed write is an Error', () async {
      store.writeError = Exception('disk full');
      expect(await repo.save(state), isA<Error<void>>());
    });
  });

  test('null encodes as null', () {
    expect(converterStateToJson(null), isNull);
  });

  test('InMemoryConverterStateRepository keeps the last save', () async {
    final repo = InMemoryConverterStateRepository();
    expect(repo.load(), isNull);
    expect(await repo.save(state), isA<Ok<void>>());
    expect(repo.load(), state);
  });
}
