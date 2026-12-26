import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:units/data/codecs/pair_list_codec.dart';
import 'package:units/data/repositories/favorites_repository.dart';
import 'package:units/data/repositories/recents_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/models/conversion_pair.dart';
import 'package:units/domain/models/unit.dart';

ConversionPair _p(String from, String to) =>
    ConversionPair(UnitId(from), UnitId(to));

Prefs _prefs() => Prefs(appKey: 'units', stores: memoryKeyValueStores());

void main() {
  group('pair list codec', () {
    test('round-trips ids as "from>to" strings', () {
      final pairs = [_p('psi', 'bar'), _p('usCup', 'millilitre')];
      expect(pairsToJson(pairs), ['psi>bar', 'usCup>millilitre']);
      expect(
        (pairsFromJson(pairsToJson(pairs)) as Ok<List<ConversionPair>>).value,
        pairs,
      );
    });

    test('anything else is corrupt', () {
      for (final bad in <Object?>[
        'psi>bar',
        {'a': 1},
        [1],
        ['psi'],
        ['psi>'],
        ['>bar'],
        ['psi>bar>x'],
      ]) {
        expect(pairsFromJson(bad), isA<Error<List<ConversionPair>>>());
      }
    });

    test('pairs compare by ids', () {
      expect(_p('a', 'b'), _p('a', 'b'));
      expect(_p('a', 'b').hashCode, _p('a', 'b').hashCode);
      expect(_p('a', 'b'), isNot(_p('b', 'a')));
      expect(_p('a', 'b').toString(), 'ConversionPair(a > b)');
    });
  });

  group('pref key contracts', () {
    test('units.v1.favorites', () async {
      await expectPrefKeyContract(
        favoritesKey,
        samples: [
          [_p('psi', 'bar')],
          [_p('foot', 'metre'), _p('celsius', 'fahrenheit')],
          <ConversionPair>[],
        ],
        corrupt: ['psi>bar', '[1]', '{"a":1}', 'not json', 3],
      );
    });

    test('units.v1.recents', () async {
      await expectPrefKeyContract(
        recentsKey,
        samples: [
          [_p('kilometre', 'mile')],
        ],
        corrupt: ['["x"]', 'nope'],
      );
    });

    test('units.v1.rememberRecents', () async {
      await expectPrefKeyContract(
        rememberRecentsKey,
        samples: [false, true],
        corrupt: ['yes', 1],
      );
    });
  });

  group('favorites', () {
    test(
      'add keeps order and ignores duplicates; remove; replaceAll',
      () async {
        final prefs = _prefs();
        final repo = PrefsFavoritesRepository(prefs);
        expect(repo.pairs.value, isEmpty);
        await repo.add(_p('psi', 'bar'));
        await repo.add(_p('foot', 'metre'));
        expect(await repo.add(_p('psi', 'bar')), isA<Ok<void>>());
        expect(repo.pairs.value, [_p('psi', 'bar'), _p('foot', 'metre')]);
        expect(PrefsFavoritesRepository(prefs).pairs.value, repo.pairs.value);
        await repo.remove(_p('psi', 'bar'));
        expect(repo.pairs.value, [_p('foot', 'metre')]);
        await repo.replaceAll([_p('a', 'b')]);
        expect(PrefsFavoritesRepository(prefs).pairs.value, [_p('a', 'b')]);
      },
    );

    test('a failed write is returned; the change stays', () async {
      final store = MemoryKeyValueStore()..writeError = Exception('full');
      final repo = PrefsFavoritesRepository(
        Prefs(
          appKey: 'units',
          stores: KeyValueStores(
            backedUp: store,
            deviceLocal: MemoryKeyValueStore(),
            session: MemoryKeyValueStore(),
          ),
        ),
      );
      expect(await repo.add(_p('psi', 'bar')), isA<Error<void>>());
      expect(repo.pairs.value, [_p('psi', 'bar')]);
    });
  });

  group('recents', () {
    test('newest first, no duplicates, at most 6', () async {
      final prefs = _prefs();
      final repo = PrefsRecentsRepository(prefs);
      for (var i = 0; i < 8; i++) {
        await repo.record(_p('u$i', 'v$i'));
      }
      expect(repo.pairs.value, hasLength(RecentsRepository.capacity));
      expect(repo.pairs.value.first, _p('u7', 'v7'));
      await repo.record(_p('u4', 'v4'));
      expect(repo.pairs.value.first, _p('u4', 'v4'));
      expect(repo.pairs.value.where((p) => p == _p('u4', 'v4')), hasLength(1));
      expect(await repo.record(_p('u4', 'v4')), isA<Ok<void>>());
      await repo.remove(_p('u4', 'v4'));
      expect(repo.pairs.value, isNot(contains(_p('u4', 'v4'))));
      expect(PrefsRecentsRepository(prefs).pairs.value, repo.pairs.value);
    });
  });

  group('rememberRecents setting', () {
    test('on by default; saved', () async {
      final prefs = _prefs();
      final repo = PrefsUnitsSettingsRepository(prefs);
      expect(repo.rememberRecents.value, isTrue);
      await repo.setRememberRecents(false);
      expect(
        PrefsUnitsSettingsRepository(prefs).rememberRecents.value,
        isFalse,
      );
    });

    test('in memory', () async {
      final repo = InMemoryUnitsSettingsRepository();
      expect(repo.rememberRecents.value, isTrue);
      expect(await repo.setRememberRecents(false), isA<Ok<void>>());
      expect(repo.rememberRecents.value, isFalse);
    });
  });
}
