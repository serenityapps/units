import 'dart:io' show Platform;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:serenity_ui/serenity_ui.dart';
import 'package:units/app.dart';
import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/data/repositories/favorites_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/conversion_pair.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/converter/widgets/choice_button.dart';
import 'package:units/ui/converter/widgets/converter_screen.dart';
import 'package:units/ui/core/unit_labels.dart';

import '../testing/converter_helpers.dart'
    show listScrollable, shown, valueField;
import '../testing/fakes/app_dependencies.dart';
import '../testing/fakes/fake_converter_state_repository.dart';
import '../testing/fakes/fake_region_source.dart';
import '../testing/pseudo/pseudo.dart';

/// The locale `integration-test.yml` runs this file with: en, pt, es and the
/// pseudo-locales en-XA and ar-XB (PLATFORM §4). The pseudo-locales use the
/// generated pseudo strings, the app's and core's (D33).
const localeTag = String.fromEnvironment('SERENITY_LOCALE', defaultValue: 'en');

/// One integration test per acceptance criterion of units.md §4 (F1–F17,
/// fakes through AppDependencies), plus the store screenshots (UNT-17).
/// Every expectation reads its words from the app's localizations, so the
/// same run checks every locale.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  var surfaceReady = false;

  Widget units(AppDependencies deps) => UnitsApp(
    locale: localeOfTag(localeTag),
    localizationsDelegates: delegatesForTag(localeTag),
    dependencies: deps,
  );

  BuildContext screen(WidgetTester t) =>
      t.element(find.byType(ConverterView, skipOffstage: false));
  AppLocalizations l10n(WidgetTester t) => AppLocalizations.of(screen(t));
  CoreLocalizations core(WidgetTester t) => CoreLocalizations.of(screen(t));
  bool decimalComma(WidgetTester t) => const {
    'pt',
    'es',
  }.contains(Localizations.localeOf(screen(t)).languageCode);
  String name(WidgetTester t, String id) => unitName(l10n(t), UnitId(id)) ?? id;

  FakeConverterStateRepository saved(
    UnitCategory category,
    String from,
    String to,
    String text,
  ) => FakeConverterStateRepository(
    ConverterState(
      category: category,
      from: UnitId(from),
      to: UnitId(to),
      text: text,
    ),
  );

  Future<void> start(WidgetTester tester, AppDependencies deps) async {
    await tester.pumpWidget(units(deps));
    await tester.pumpAndSettle();
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (Platform.isAndroid && !surfaceReady) {
      await binding.convertFlutterSurfaceToImage();
      surfaceReady = true;
    }
    await tester.pumpAndSettle();
    await binding.takeScreenshot(name);
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(valueField, text);
    await tester.pump();
  }

  /// Taps the from (1) or to (2) unit and picks [id] in the list.
  Future<void> pickUnit(WidgetTester tester, int row, String id) async {
    await tester.tap(find.byType(ChoiceButton).at(row));
    await tester.pumpAndSettle();
    final entry = find.widgetWithText(SerenityListTile, name(tester, id));
    await tester.scrollUntilVisible(entry, 200, scrollable: listScrollable());
    await tester.tap(entry);
    await tester.pumpAndSettle();
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byType(SettingsButton));
    await tester.pumpAndSettle();
  }

  group('store screenshots (UNT-17)', () {
    testWidgets('converter with favorites', (tester) async {
      final prefs = Prefs(appKey: appKey, stores: memoryKeyValueStores());
      final favorites = PrefsFavoritesRepository(prefs);
      ConversionPair p(String a, String b) =>
          ConversionPair(UnitId(a), UnitId(b));
      await favorites.replaceAll([
        p('celsius', 'fahrenheit'),
        p('psi', 'bar'),
        p('kilogram', 'pound'),
      ]);
      await start(
        tester,
        fakeDependencies(
          converterState: saved(
            UnitCategory.temperature,
            'celsius',
            'fahrenheit',
            '100',
          ),
          favorites: favorites,
        ),
      );
      await shot(tester, '1_converter');
    });

    testWidgets('search', (tester) async {
      await start(tester, fakeDependencies());
      await tester.enterText(
        find.descendant(
          of: find.byType(SerenitySearchField),
          matching: find.byType(EditableText),
        ),
        'km',
      );
      await shot(tester, '2_search');
    });

    testWidgets('feet and inches', (tester) async {
      await start(
        tester,
        fakeDependencies(
          converterState: saved(UnitCategory.length, 'metre', 'foot', '1.8'),
        ),
      );
      await shot(tester, '3_feet_inches');
    });

    testWidgets('all units', (tester) async {
      await start(
        tester,
        fakeDependencies(
          converterState: saved(UnitCategory.length, 'metre', 'foot', '1.8'),
        ),
      );
      final button = find.widgetWithText(SerenityButton, l10n(tester).allUnits);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      await shot(tester, '4_all_units');
    });

    testWidgets('settings', (tester) async {
      await start(tester, fakeDependencies());
      await openSettings(tester);
      await shot(tester, '5_settings');
    });
  });

  group('acceptance criteria', () {
    testWidgets('F1: 100 °C → 212 °F as you type, no button', (tester) async {
      await start(
        tester,
        fakeDependencies(
          converterState: saved(
            UnitCategory.temperature,
            'celsius',
            'fahrenheit',
            '',
          ),
        ),
      );
      await type(tester, '100');
      expect(shown(tester), '212 °F');
    });

    testWidgets('F2: 3 ft → m survives a relaunch', (tester) async {
      final clock = (await launchApp(tester, (launch) {
        // A relaunch starts detached (serenity_test goes from paused to
        // resumed, which AppLifecycleListener rejects).
        if (launch.number > 1) {
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.detached,
          );
        }
        return units(
          composeDependencies(
            stores: launch.stores,
            clock: launch.clock,
            clipboard: FakeClipboardService(),
            supporterStore: FakeSupporterStore(),
            region: FakeRegionSource(),
          ),
        );
      })).clock;
      await tester.pumpAndSettle();
      await pickUnit(tester, 1, 'foot');
      await pickUnit(tester, 2, 'metre');
      await type(tester, '3');
      clock.elapse(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await relaunch(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining(name(tester, 'foot')), findsOneWidget);
      expect(tester.widget<EditableText>(valueField).controller.text, '3');
      expect(shown(tester), decimalComma(tester) ? '0,9144 m' : '0.9144 m');
    });

    testWidgets('F3: grouping, fractions, minus and a typed unit', (
      tester,
    ) async {
      final clock = FakeClock();
      await start(tester, fakeDependencies(clock: clock));
      final comma = decimalComma(tester);
      await type(tester, comma ? '1.234,5' : '1,234.5');
      expect(shown(tester), comma ? '1,2345 km' : '1.2345 km');
      await type(tester, '1 1/2');
      expect(shown(tester), comma ? '0,0015 km' : '0.0015 km');
      await type(tester, '\u22122');
      expect(shown(tester), comma ? '-0,002 km' : '-0.002 km');
      await type(tester, '5 mi');
      clock.elapse(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.textContaining(name(tester, 'mile')), findsOneWidget);
      expect(tester.widget<EditableText>(valueField).controller.text, '5');
    });

    testWidgets('F4: swap exchanges the units, value kept', (tester) async {
      await start(tester, fakeDependencies());
      await tester.tap(find.bySemanticsLabel(l10n(tester).swapUnits));
      await tester.pumpAndSettle();
      expect(
        shown(tester),
        '1,000 m'.replaceAll(',', decimalComma(tester) ? '.' : ','),
      );
    });

    testWidgets('F5: "psi" finds pound per square inch first', (tester) async {
      await start(tester, fakeDependencies());
      await tester.enterText(
        find.descendant(
          of: find.byType(SerenitySearchField),
          matching: find.byType(EditableText),
        ),
        'psi',
      );
      await tester.pumpAndSettle();
      final first = tester.widget<SerenityListTile>(
        find.byType(SerenityListTile).first,
      );
      expect(first.title, contains(name(tester, 'psi')));
    });

    testWidgets('F6: ☆ adds the pair as a chip', (tester) async {
      await start(
        tester,
        fakeDependencies(
          converterState: saved(UnitCategory.pressure, 'psi', 'bar', '30'),
        ),
      );
      final star = find.bySemanticsLabel(l10n(tester).favoriteToggle);
      await tester.ensureVisible(star);
      await tester.pumpAndSettle();
      await tester.tap(star);
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(SerenityChip, l10n(tester).pairChip('psi', 'bar')),
        findsOneWidget,
      );
    });

    testWidgets('F7: conversions become recent chips, newest first', (
      tester,
    ) async {
      final clock = FakeClock();
      await start(tester, fakeDependencies(clock: clock));
      for (final unit in ['mile', 'foot', 'inch']) {
        await pickUnit(tester, 2, unit);
        await type(tester, '2');
        clock.elapse(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
        await type(tester, '3');
        clock.elapse(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
      }
      final chips = [
        for (final c in tester.widgetList<SerenityChip>(
          find.byType(SerenityChip),
        ))
          c.label,
      ];
      final l = l10n(tester);
      expect(chips.take(3), [
        l.pairChip('m', 'in'),
        l.pairChip('m', 'ft'),
        l.pairChip('m', 'mi'),
      ]);
    });

    testWidgets('F8: tapping the result copies the number', (tester) async {
      final clipboard = FakeClipboardService();
      await start(
        tester,
        fakeDependencies(
          clipboard: clipboard,
          converterState: saved(
            UnitCategory.temperature,
            'celsius',
            'fahrenheit',
            '100',
          ),
        ),
      );
      await tester.tap(find.byType(BigReadout));
      await tester.pumpAndSettle();
      expect(clipboard.copies.map((c) => c.text), ['212']);
    });

    testWidgets('F9: all units lists every unit of the category', (
      tester,
    ) async {
      await start(tester, fakeDependencies());
      final button = find.widgetWithText(SerenityButton, l10n(tester).allUnits);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.textContaining(name(tester, 'kilometre')), findsWidgets);
    });

    testWidgets('F10: 1.8 m in feet also reads 5 ft 10.9 in', (tester) async {
      await start(
        tester,
        fakeDependencies(
          converterState: saved(UnitCategory.length, 'metre', 'foot', '1.8'),
        ),
      );
      final comma = decimalComma(tester);
      expect(
        find.text(l10n(tester).mixedFeetInches('5', comma ? '10,9' : '10.9')),
        findsOneWidget,
      );
    });

    testWidgets('F11: Precision → 2 decimals applies at once', (tester) async {
      await start(
        tester,
        fakeDependencies(settings: InMemoryUnitsSettingsRepository()),
      );
      await type(tester, '1234.5678');
      await openSettings(tester);
      final l = l10n(tester);
      await tester.tap(find.widgetWithText(SettingsRow, l.precisionLabel));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(SerenityRadioRow, l.precisionDecimals(2)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(core(tester).back));
      await tester.pumpAndSettle();
      expect(shown(tester), endsWith(' km'));
      expect(shown(tester).split(' ').first, matches(RegExp(r'^1[.,]23$')));
    });

    testWidgets('F13: a US phone opens on ft → m', (tester) async {
      await start(
        tester,
        fakeDependencies(
          converterState: InMemoryConverterStateRepository(),
          region: FakeRegionSource('US'),
        ),
      );
      final from = tester.widget<ChoiceButton>(find.byType(ChoiceButton).at(1));
      expect(from.value, contains(name(tester, 'foot')));
    });

    testWidgets('F14: Settings has 7 rows', (tester) async {
      await start(tester, fakeDependencies());
      await openSettings(tester);
      final rows = find.byWidgetPredicate(
        (w) => w is SettingsRow || w is SerenityListTile,
      );
      await tester.scrollUntilVisible(
        find.widgetWithText(SettingsRow, core(tester).helpAndAbout),
        200,
        scrollable: find
            .ancestor(
              of: find.byType(SettingsRow).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(rows.evaluate().length, 7);
    });

    testWidgets('F15: the supporter card shows below the result when due', (
      tester,
    ) async {
      final clock = FakeClock();
      final prefs = Prefs(appKey: appKey, stores: memoryKeyValueStores());
      await prefs.write(SupportPromptPolicy.usageKey, 11 * 60 * 1000);
      await prefs.write(SupportPromptPolicy.sessionsKey, 3);
      await prefs.write(SupportPromptPolicy.daysKey, 2);
      await prefs.write(SupportPromptPolicy.firstDayKey, '2025-12-30');
      await prefs.write(SupportPromptPolicy.lastDayKey, '2025-12-31');
      await start(
        tester,
        fakeDependencies(
          clock: clock,
          supportPolicy: SupportPromptPolicy(prefs: prefs, clock: clock),
        ),
      );
      expect(find.byType(SupportCard), findsNothing);
      clock.elapse(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byType(SupportCard, skipOffstage: false), findsOneWidget);
      expect(
        find.text(core(tester).supportOnce('US\$ 2.99'), skipOffstage: false),
        findsOneWidget,
      );
      await shot(tester, 'support_card');
    });

    testWidgets('F16: the result is one node with value and unit', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await start(
        tester,
        fakeDependencies(
          converterState: saved(
            UnitCategory.temperature,
            'celsius',
            'fahrenheit',
            '100',
          ),
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('212.*${name(tester, 'fahrenheit')}')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('F17: the copy tip closes for good', (tester) async {
      await start(
        tester,
        fakeDependencies(settings: InMemoryUnitsSettingsRepository()),
      );
      final l = l10n(tester);
      expect(find.text(l.copyTip), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(l.closeTip));
      await tester.pumpAndSettle();
      expect(find.text(l.copyTip), findsNothing);
    });
  });
}
