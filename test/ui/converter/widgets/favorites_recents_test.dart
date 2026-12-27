import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:serenity_ui/serenity_ui.dart';
import 'package:units/data/repositories/favorites_repository.dart';
import 'package:units/data/repositories/recents_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/models/conversion_pair.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/ui/settings/widgets/settings_screen.dart';

import '../../../../testing/converter_helpers.dart';
import '../../../../testing/fakes/app_dependencies.dart';

final Finder _settingsList = find
    .descendant(
      of: find.byType(SettingsView),
      matching: find.byType(Scrollable),
    )
    .first;

ConversionPair _p(String a, String b) => ConversionPair(UnitId(a), UnitId(b));

List<String> _chipLabels(WidgetTester tester) => [
  for (final c in tester.widgetList<SerenityChip>(find.byType(SerenityChip)))
    c.label,
];

Future<void> _convert(WidgetTester tester, FakeClock clock, String text) async {
  await tester.enterText(valueField, text);
  await tester.pump();
  clock.elapse(const Duration(milliseconds: 500));
  await tester.pump();
}

void main() {
  group('F6: favorites', () {
    testWidgets('☆ adds a chip that survives a restart', (tester) async {
      await launchApp(tester, composeReal(tester));
      await tester.pumpAndSettle();
      expect(find.byType(SerenityChip), findsNothing);
      // A first launch shows the copy tip (F17) above the ☆ row.
      await tester.tap(find.bySemanticsLabel('Close tip'));
      await tester.pumpAndSettle();
      await pick(tester, 'Category', 'Pressure');
      await pick(tester, 'From', 'Pound per square inch');
      await pick(tester, 'To', 'Bar');
      await tester.tap(find.bySemanticsLabel('Favorite'));
      await tester.pumpAndSettle();
      expect(_chipLabels(tester), ['psi → bar']);

      await pick(tester, 'Category', 'Length');
      await relaunchApp(tester);
      expect(_chipLabels(tester), ['psi → bar']);
      await tester.tap(find.text('psi → bar'));
      await tester.pumpAndSettle();
      expect(find.text('Pound per square inch (psi)'), findsOneWidget);
      expect(find.text('Bar (bar)'), findsOneWidget);
    });

    testWidgets('Remove from the chip menu, with Undo', (tester) async {
      final favorites = PrefsFavoritesRepository(
        Prefs(appKey: 'units', stores: memoryKeyValueStores()),
      );
      await favorites.replaceAll([_p('psi', 'bar'), _p('foot', 'metre')]);
      await tester.pumpWidget(app(fakeDependencies(favorites: favorites)));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Favorite options').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(_chipLabels(tester), ['ft → m']);
      expect(find.text('Removed psi → bar'), findsOneWidget);
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        contains('Removed psi → bar. Undo available'),
      );
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(_chipLabels(tester), ['psi → bar', 'ft → m']);
    });

    testWidgets('a failed save says so', (tester) async {
      final store = MemoryKeyValueStore()..writeError = Exception('full');
      final failing = PrefsFavoritesRepository(
        Prefs(
          appKey: 'units',
          stores: KeyValueStores(
            backedUp: store,
            deviceLocal: MemoryKeyValueStore(),
            session: MemoryKeyValueStore(),
          ),
        ),
      );
      await tester.pumpWidget(app(fakeDependencies(favorites: failing)));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Favorite'));
      await tester.pumpAndSettle();
      const message =
          "Couldn't save favorites; the change lasts until the app closes.";
      expect(find.text(message), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.tap(find.bySemanticsLabel('Favorite options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
    });
  });

  group('F7: recents', () {
    testWidgets('three conversions show newest first', (tester) async {
      final clock = FakeClock();
      await tester.pumpWidget(app(fakeDependencies(clock: clock)));
      await tester.pumpAndSettle();
      await _convert(tester, clock, '5');
      await pick(tester, 'To', 'Foot');
      await _convert(tester, clock, '6');
      await pick(tester, 'Category', 'Mass');
      await _convert(tester, clock, '7');
      expect(_chipLabels(tester), ['kg → lb', 'm → ft', 'm → km']);
    });

    testWidgets('Settings: Clear recents, with Undo', (tester) async {
      final recents = PrefsRecentsRepository(
        Prefs(appKey: 'units', stores: memoryKeyValueStores()),
      );
      await recents.record(_p('kilometre', 'mile'));
      await tester.pumpWidget(app(fakeDependencies(recents: recents)));
      await tester.pumpAndSettle();
      expect(_chipLabels(tester), ['km → mi']);
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Clear recents'),
        200,
        scrollable: _settingsList,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear recents'));
      await tester.pumpAndSettle();
      expect(find.text('Recents cleared'), findsOneWidget);
      expect(recents.pairs.value, isEmpty);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(recents.pairs.value, [_p('kilometre', 'mile')]);
    });

    testWidgets('Settings: remembering off clears with Undo; stays off', (
      tester,
    ) async {
      final clock = FakeClock();
      final recents = PrefsRecentsRepository(
        Prefs(appKey: 'units', stores: memoryKeyValueStores()),
      );
      await recents.record(_p('kilometre', 'mile'));
      final deps = fakeDependencies(recents: recents, clock: clock);
      await tester.pumpWidget(app(deps));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Remember recent conversions'),
        200,
        scrollable: _settingsList,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remember recent conversions'));
      await tester.pumpAndSettle();
      expect(find.text('Recents cleared'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(recents.pairs.value, [_p('kilometre', 'mile')]);
      expect(deps.settings.rememberRecents.value, isFalse);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _convert(tester, clock, '9');
      expect(recents.pairs.value, [_p('kilometre', 'mile')]);
    });
  });

  testWidgets('Settings: a failed switch save says so', (tester) async {
    final store = MemoryKeyValueStore()..writeError = Exception('full');
    final settings = PrefsUnitsSettingsRepository(
      Prefs(
        appKey: 'units',
        stores: KeyValueStores(
          backedUp: store,
          deviceLocal: MemoryKeyValueStore(),
          session: MemoryKeyValueStore(),
        ),
      ),
    );
    await tester.pumpWidget(app(fakeDependencies(settings: settings)));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Remember recent conversions'),
      200,
      scrollable: _settingsList,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remember recent conversions'));
    await tester.pumpAndSettle();
    expect(
      find.text("Couldn't save this setting; it applies until the app closes."),
      findsOneWidget,
    );
  });

  group('chips row', () {
    Future<FavoritesRepository> many() async {
      final favorites = PrefsFavoritesRepository(
        Prefs(appKey: 'units', stores: memoryKeyValueStores()),
      );
      await favorites.replaceAll([
        _p('celsius', 'fahrenheit'),
        _p('psi', 'bar'),
        _p('metre', 'foot'),
        _p('kilogram', 'pound'),
        _p('kilometre', 'mile'),
        _p('litre', 'usGallon'),
        _p('hectare', 'acre'),
      ]);
      return favorites;
    }

    testWidgets('collapses what does not fit into More; the sheet lists all', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final recents = PrefsRecentsRepository(
        Prefs(appKey: 'units', stores: memoryKeyValueStores()),
      );
      await recents.record(_p('gram', 'ounce'));
      await tester.pumpWidget(
        app(fakeDependencies(favorites: await many(), recents: recents)),
      );
      await tester.pumpAndSettle();
      final labels = _chipLabels(tester);
      expect(labels.last, startsWith('More ('));
      final shown = labels.length - 1;
      expect(labels.last, 'More (${8 - shown})');
      final rows = tester
          .widgetList(find.byType(SerenityChip))
          .map((w) => tester.getTopLeft(find.byWidget(w)).dy)
          .toSet();
      expect(rows.length, lessThanOrEqualTo(2));
      await expectAccessible(tester);

      await tester.tap(find.text(labels.last));
      await tester.pumpAndSettle();
      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('Recent'), findsOneWidget);
      expect(find.text('Gram → Ounce'), findsOneWidget);
      await tester.ensureVisible(find.text('Gram → Ounce'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gram → Ounce'));
      await tester.pumpAndSettle();
      expect(find.text('Gram (g)'), findsOneWidget);
    });

    testWidgets('at 2× text: a column of three plus More', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(app(fakeDependencies(favorites: await many())));
      await tester.pumpAndSettle();
      expect(_chipLabels(tester), [
        '°C → °F',
        'psi → bar',
        'm → ft',
        'More (4)',
      ]);
      await expectAccessible(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('closing the sheet keeps the pair', (tester) async {
      await tester.pumpWidget(app(fakeDependencies(favorites: await many())));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('More ('));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Close').last);
      await tester.pumpAndSettle();
      expect(find.text('Metre (m)'), findsOneWidget);
    });
  });
}
