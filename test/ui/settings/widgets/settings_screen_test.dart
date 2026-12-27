import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:serenity_ui/serenity_ui.dart';
import 'package:units/app.dart';
import 'package:units/data/repositories/units_settings_repository.dart';

import '../../../../testing/converter_helpers.dart';
import '../../../../testing/fakes/app_dependencies.dart';

Future<void> _openSettings(
  WidgetTester tester, [
  String label = 'Settings',
]) async {
  await tester.tap(find.bySemanticsLabel(label));
  await tester.pumpAndSettle();
}

Future<void> _pickPrecision(
  WidgetTester tester,
  String choice, {
  String row = 'Precision',
}) async {
  await tester.tap(find.widgetWithText(SettingsRow, row));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(SerenityRadioRow, choice));
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  group('F14: Settings via the core shell', () {
    testWidgets("7 rows: Conversion first, then core's four", (tester) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await _openSettings(tester);
      final titles = [
        for (final w in tester.widgetList<Widget>(
          find.byWidgetPredicate(
            (w) => w is SettingsRow || w is SerenityListTile,
          ),
        ))
          switch (w) {
            SettingsRow(:final title) => title,
            SerenityListTile(:final title) => title,
            _ => '',
          },
      ];
      expect(titles, [
        'Precision',
        'Remember recent conversions',
        'Clear recents',
        'Appearance',
        'Haptics',
        'Support and rate',
        'Help and about',
      ]);
      expect(find.text('Conversion'), findsOneWidget);
      expect(find.text('General'), findsOneWidget);
      // Working defaults.
      expect(find.text('Auto'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('passes the accessibility suite at ${scale}x text', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.pumpWidget(app(fakeDependencies()));
        await tester.pumpAndSettle();
        await _openSettings(tester);
        await expectAccessible(tester);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('F11: Precision → 2 decimals applies to the result at once', (
      tester,
    ) async {
      final settings = InMemoryUnitsSettingsRepository();
      await tester.pumpWidget(app(fakeDependencies(settings: settings)));
      await tester.pumpAndSettle();
      await input(tester, '1234.5678');
      expect(shown(tester), '1.2345678 km');

      await _openSettings(tester);
      expect(find.text('Up to 10 significant digits'), findsOneWidget);
      await _pickPrecision(tester, '2 decimals');
      expect(settings.precision.value, const DigitPrecision.fixed(2));
      expect(find.text('2 decimals'), findsOneWidget, reason: 'row value');
      expect(find.text('Up to 10 significant digits'), findsNothing);

      await _back(tester);
      expect(shown(tester), '1.23 km');

      await _openSettings(tester);
      await tester.tap(find.widgetWithText(SettingsRow, 'Precision'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(
          find.widgetWithText(SerenityRadioRow, '2 decimals'),
        ),
        isSemantics(isChecked: true, hasCheckedState: true),
      );
      await tester.tap(find.widgetWithText(SerenityRadioRow, 'No decimals'));
      await tester.pumpAndSettle();
      await _back(tester);
      expect(shown(tester), '1 km');
    });

    testWidgets('closing the precision sheet keeps the choice', (tester) async {
      final settings = InMemoryUnitsSettingsRepository();
      await tester.pumpWidget(app(fakeDependencies(settings: settings)));
      await tester.pumpAndSettle();
      await _openSettings(tester);
      await tester.tap(find.widgetWithText(SettingsRow, 'Precision'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Close').last);
      await tester.pumpAndSettle();
      expect(settings.precision.value, const DigitPrecision.auto());
    });

    testWidgets('a failed save says so and still applies', (tester) async {
      final store = MemoryKeyValueStore()..writeError = Exception('disk full');
      final settings = PrefsUnitsSettingsRepository(
        memoryPrefs(
          appKey: 'units',
          stores: KeyValueStores(
            backedUp: store,
            deviceLocal: MemoryKeyValueStore(),
            session: MemoryKeyValueStore(),
          ),
        ),
      );
      await tester.pumpWidget(app(fakeDependencies(settings: settings), 'pt'));
      await tester.pumpAndSettle();
      await _openSettings(tester, 'Configurações');
      await _pickPrecision(tester, '1 casa decimal', row: 'Precisão');
      expect(
        find.text(
          'Não foi possível salvar esta configuração; '
          'ela vale até o app fechar.',
        ),
        findsOneWidget,
      );
      expect(settings.precision.value, const DigitPrecision.fixed(1));
    });

    testWidgets('Spanish labels', (tester) async {
      await tester.pumpWidget(app(fakeDependencies(), 'es'));
      await tester.pumpAndSettle();
      await _openSettings(tester, 'Configuración');
      expect(find.text('Precisión'), findsOneWidget);
      expect(find.text('Automática'), findsOneWidget);
      await tester.tap(find.widgetWithText(SettingsRow, 'Precisión'));
      await tester.pumpAndSettle();
      expect(find.text('Sin decimales'), findsOneWidget);
    });

    testWidgets('Appearance → Dark follows at once', (tester) async {
      final deps = fakeDependencies();
      await tester.pumpWidget(app(deps));
      await tester.pumpAndSettle();
      await _openSettings(tester);
      await tester.tap(find.widgetWithText(SettingsRow, 'Appearance'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(SerenityRadioRow, 'Dark'));
      await tester.pumpAndSettle();
      expect(deps.appearance.value, SerenityAppearance.dark);
      expect(find.text('Dark'), findsOneWidget);
    });

    testWidgets('Haptics turns off', (tester) async {
      final haptics = FakeHaptics();
      await tester.pumpWidget(app(fakeDependencies(haptics: haptics)));
      await tester.pumpAndSettle();
      await _openSettings(tester);
      await tester.tap(find.widgetWithText(SettingsRow, 'Haptics'));
      await tester.pumpAndSettle();
      expect(haptics.enabled, isFalse);
    });

    testWidgets('Support and rate shows the store price', (tester) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await _openSettings(tester);
      await tester.tap(find.widgetWithText(SettingsRow, 'Support and rate'));
      await tester.pumpAndSettle();
      expect(find.text(r'Support · US$ 2.99 once'), findsOneWidget);
    });

    testWidgets('Help and about: source code and licences', (tester) async {
      final launcher = FakeUrlLauncherPort();
      await tester.pumpWidget(app(fakeDependencies(launcher: launcher)));
      await tester.pumpAndSettle();
      await _openSettings(tester);
      await tester.tap(find.widgetWithText(SettingsRow, 'Help and about'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(SettingsRow, 'Source code'));
      await tester.pumpAndSettle();
      expect(launcher.launched, [sourceUrl]);
      await tester.tap(
        find.widgetWithText(SettingsRow, 'Open-source licences'),
      );
      await tester.pumpAndSettle();
      expect(find.text('units'), findsOneWidget);
    });
  });

  group('F17: tips', () {
    testWidgets('Help and tips lists the copy tip first, then three more', (
      tester,
    ) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await _openSettings(tester);
      await tester.tap(find.widgetWithText(SettingsRow, 'Help and about'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(SettingsRow, 'Help and tips'));
      await tester.pumpAndSettle();
      final titles = [
        'Copy the result',
        'Type a unit after the number',
        'Search in your language',
        'Keep the pairs you use',
      ];
      for (final t in titles) {
        expect(find.text(t), findsOneWidget);
      }
      expect(
        tester.getTopLeft(find.text(titles[0])).dy,
        lessThan(tester.getTopLeft(find.text(titles[1])).dy),
      );
      await expectAccessible(tester);
    });

    for (final (locale, settings, title) in [
      ('pt', 'Configurações', 'Copiar o resultado'),
      ('es', 'Configuración', 'Copiar el resultado'),
    ]) {
      testWidgets('$locale tips', (tester) async {
        await tester.pumpWidget(app(fakeDependencies(), locale));
        await tester.pumpAndSettle();
        await _openSettings(tester, settings);
        await tester.tap(find.byType(SettingsRow).last);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(SettingsRow).first);
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
      });
    }
  });
}
