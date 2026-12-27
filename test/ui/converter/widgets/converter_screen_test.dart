import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:serenity_ui/serenity_ui.dart';
import 'package:units/data/repositories/units_settings_repository.dart';

import '../../../../testing/converter_helpers.dart';
import '../../../../testing/fakes/app_dependencies.dart';

void main() {
  testWidgets('opens on the converter and converts 100 °C to °F (F1)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(fakeDependencies()));
    await tester.pumpAndSettle();
    expect(find.text('Length'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await pick(tester, 'Category', 'Temperature');
    expect(find.text('Choose a category'), findsNothing);
    await pick(tester, 'From', 'Celsius');
    await pick(tester, 'To', 'Fahrenheit');

    await tester.enterText(valueField, '100');
    await tester.pump();
    expect(shown(tester), '212 °F');
    expect(find.bySemanticsLabel('Result: 212, Fahrenheit'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    await tester.tap(find.bySemanticsLabel('Swap units'));
    await tester.pump();
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains('Converting from Fahrenheit to Celsius'),
    );
    expect(shown(tester), '37.77777778 °C');
    handle.dispose();
  });

  testWidgets('the category list marks the current category', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(fakeDependencies()));
    await tester.pumpAndSettle();
    await tester.tap(choice('Category'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Length').last),
      isSemantics(isSelected: true, isButton: true),
    );
    expect(
      tester.getSemantics(find.text('Mass')),
      isSemantics(isSelected: false, isButton: true),
    );
    handle.dispose();
  });

  testWidgets('going back from a picker keeps the pair', (tester) async {
    await tester.pumpWidget(app(fakeDependencies()));
    await tester.pumpAndSettle();
    for (final row in ['Category', 'From']) {
      await tester.tap(choice(row));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    expect(find.text('Length'), findsOneWidget);
    expect(find.text('Metre (m)'), findsOneWidget);
    expect(find.text('Kilometre (km)'), findsOneWidget);
  });

  testWidgets('empty input shows an error and no result', (tester) async {
    await tester.pumpWidget(app(fakeDependencies()));
    await tester.pumpAndSettle();
    await tester.enterText(valueField, '');
    await tester.pump();
    expect(find.text('Enter a number'), findsOneWidget);
    expect(shown(tester), '—');
  });

  testWidgets('a result too large to show', (tester) async {
    await tester.pumpWidget(app(fakeDependencies()));
    await tester.pumpAndSettle();
    await pick(tester, 'From', 'Kilometre');
    await pick(tester, 'To', 'Micrometre');
    await tester.enterText(valueField, '1E300');
    await tester.pump();
    expect(shown(tester), 'Too large to show');
  });

  testWidgets('0 L/100 km says it cannot be converted', (tester) async {
    await tester.pumpWidget(app(fakeDependencies()));
    await tester.pumpAndSettle();
    await pick(tester, 'Category', 'Fuel economy');
    await pick(tester, 'From', 'Litres per 100 kilometres');
    await pick(tester, 'To', 'Miles per US gallon');
    await tester.enterText(valueField, '0');
    await tester.pump();
    expect(shown(tester), "0 L/100 km can't be converted");
    await tester.enterText(valueField, '5');
    await tester.pump();
    expect(shown(tester), '47.04291667 mpg');
  });

  testWidgets('copy puts the number on the clipboard', (tester) async {
    final clipboard = FakeClipboardService();
    await tester.pumpWidget(app(fakeDependencies(clipboard: clipboard)));
    await tester.pumpAndSettle();
    await tester.enterText(valueField, '2500');
    await tester.pump();
    await tester.tap(find.byType(BigReadout));
    await tester.pump();
    expect(clipboard.copies.single.text, '2.5');
    expect(find.text('Copied 2.5'), findsOneWidget);
  });

  testWidgets('uses the decimal comma in Portuguese', (tester) async {
    await tester.pumpWidget(app(fakeDependencies(), 'pt'));
    await tester.pumpAndSettle();
    expect(find.text('Comprimento'), findsOneWidget);
    await tester.enterText(valueField, '1,5');
    await tester.pump();
    expect(shown(tester), '0,0015 km');
  });

  testWidgets('speaks Spanish', (tester) async {
    await tester.pumpWidget(app(fakeDependencies(), 'es'));
    await tester.pumpAndSettle();
    expect(find.text('Longitud'), findsOneWidget);
  });

  group('F8: copy', () {
    testWidgets('⋮ offers both forms; each confirms with a toast', (
      tester,
    ) async {
      final clipboard = FakeClipboardService();
      final haptics = FakeHaptics();
      await tester.pumpWidget(
        app(fakeDependencies(clipboard: clipboard, haptics: haptics)),
      );
      await tester.pumpAndSettle();
      await tester.enterText(valueField, '2500');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('More copy options'));
      await tester.pumpAndSettle();
      expect(find.text('Copy 2.5'), findsOneWidget);
      await tester.tap(find.text('Copy 2.5 km'));
      await tester.pumpAndSettle();
      expect(clipboard.copies.single.text, '2.5 km');
      expect(find.text('Copied 2.5 km'), findsOneWidget);
      expect(haptics.played, ['success']);

      await tester.longPress(find.byType(BigReadout));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy 2.5'));
      await tester.pumpAndSettle();
      expect(clipboard.copies.last.text, '2.5');
      expect(find.text('Copied 2.5'), findsOneWidget);
    });

    testWidgets('a failed copy says so', (tester) async {
      final clipboard = FakeClipboardService()..error = Exception('no');
      await tester.pumpWidget(app(fakeDependencies(clipboard: clipboard)));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BigReadout));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't copy. Try again."), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('More copy options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy 0.001 km'));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't copy. Try again."), findsOneWidget);
    });

    testWidgets('nothing to copy while the input is invalid', (tester) async {
      final clipboard = FakeClipboardService();
      await tester.pumpWidget(app(fakeDependencies(clipboard: clipboard)));
      await tester.pumpAndSettle();
      await input(tester, 'x');
      await tester.tap(find.byType(BigReadout));
      await tester.pump();
      expect(clipboard.copies, isEmpty);
    });
  });

  group('F16: the result', () {
    testWidgets('is one node and is announced once it settles', (tester) async {
      final clock = FakeClock();
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(fakeDependencies(clock: clock)));
      await tester.pumpAndSettle();
      tester.takeAnnouncements();
      for (final text in ['2', '25', '250']) {
        await tester.enterText(valueField, text);
        await tester.pump();
        clock.elapse(const Duration(milliseconds: 100));
      }
      expect(tester.takeAnnouncements(), isEmpty, reason: 'not per keystroke');
      clock.elapse(const Duration(milliseconds: 500));
      await tester.pump();
      expect(tester.takeAnnouncements().map((a) => a.message), [
        'Result: 0.25, Kilometre',
      ]);
      expect(find.bySemanticsLabel('Result: 0.25, Kilometre'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a screen reader gets a Read result aloud button', (
      tester,
    ) async {
      setAccessibility(tester, screenReader: true);
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Read result aloud'));
      await tester.pump();
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        contains('Result: 0.001, Kilometre'),
      );
    });

    testWidgets('messages are spoken as text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await input(tester, 'x');
      expect(find.bySemanticsLabel('Result: Enter a number'), findsOneWidget);
      handle.dispose();
    });
  });

  testWidgets('the gear opens Settings', (tester) async {
    await tester.pumpWidget(app(fakeDependencies()));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Precision'), findsOneWidget);
  });

  testWidgets('the unit labels and category header are labelled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(fakeDependencies()));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Category: Length. Change category'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('From unit: Metre. Change'), findsOneWidget);
    expect(find.bySemanticsLabel('To unit: Kilometre. Change'), findsOneWidget);
    handle.dispose();
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('passes the accessibility suite at ${scale}x text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      expect(tester.takeException(), isNull);
    });
  }

  group('F3: forgiving input', () {
    testWidgets('"1,000" in en reads as a thousand, with a hint', (
      tester,
    ) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await tester.enterText(valueField, '1,000');
      await tester.pump();
      expect(shown(tester), '1 km');
      expect(find.text('Read as 1000'), findsOneWidget);
    });

    // Typed through the free-text field, as a keyboard or paste would.
    for (final (locale, text, result) in [
      ('en', '1,234.5', '1.2345 km'),
      ('pt', '1.234,5', '1,2345 km'),
      ('en', '1,5', '0.0015 km'),
      ('en', '1 1/2', '0.0015 km'),
      ('en', '3/4', '0.00075 km'),
      ('en', '\u22122', '-0.002 km'),
    ]) {
      testWidgets('typing "$text" in $locale shows $result', (tester) async {
        await tester.pumpWidget(app(fakeDependencies(), locale));
        await tester.pumpAndSettle();
        await input(tester, text);
        expect(tester.widget<EditableText>(valueField).controller.text, text);
        expect(shown(tester), result);
        expect(
          find.text(locale == 'pt' ? 'Digite um número' : 'Enter a number'),
          findsNothing,
        );
      });
    }

    testWidgets('"5 km" while from is mi switches the unit, announced', (
      tester,
    ) async {
      final clock = FakeClock();
      await tester.pumpWidget(app(fakeDependencies(clock: clock)));
      await tester.pumpAndSettle();
      await pick(tester, 'From', 'Mile');
      await pick(tester, 'To', 'Metre');
      await input(tester, '5 km');
      clock.elapse(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.text('Kilometre (km)'), findsOneWidget);
      expect(shown(tester), '5,000 m');
      expect(tester.widget<EditableText>(valueField).controller.text, '5');
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        contains('Converting from Kilometre (km)'),
      );
    });

    testWidgets('"5 kmh" keeps the unit and says what was ignored', (
      tester,
    ) async {
      final clock = FakeClock();
      await tester.pumpWidget(app(fakeDependencies(clock: clock), 'pt'));
      await tester.pumpAndSettle();
      await input(tester, '5 kmh');
      clock.elapse(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.text('Lido como 5 ("kmh" ignorado)'), findsOneWidget);
      expect(shown(tester), '0,005 km');
    });

    testWidgets('invalid input keeps the text and asks for a number', (
      tester,
    ) async {
      await tester.pumpWidget(app(fakeDependencies(), 'es'));
      await tester.pumpAndSettle();
      await input(tester, 'abc');
      expect(tester.widget<EditableText>(valueField).controller.text, 'abc');
      expect(find.text('Introduce un número'), findsOneWidget);
      expect(shown(tester), '—');
    });
  });

  group('F2: opens on the last conversion', () {
    // A real kill and restart (serenity_test relaunch): the app is composed
    // as main.dart does, over preferences re-opened from the same file.
    Future<FakeClock> start(WidgetTester tester) async {
      final launch = await launchApp(tester, composeReal(tester));
      await tester.pumpAndSettle();
      return launch.clock;
    }

    Future<void> restart(WidgetTester tester) => relaunchApp(tester);

    testWidgets('convert 3 ft → m, relaunch: same category, pair, value', (
      tester,
    ) async {
      final clock = await start(tester);
      await pick(tester, 'From', 'Foot');
      await pick(tester, 'To', 'Metre');
      await tester.enterText(valueField, '3');
      await tester.pump();
      clock.elapse(const Duration(milliseconds: 300));
      await tester.pump();

      await restart(tester);
      expect(find.text('Length'), findsOneWidget);
      expect(find.text('Foot (ft)'), findsOneWidget);
      expect(find.text('Metre (m)'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(shown(tester), '0.9144 m');
      expect(find.text('Choose a category'), findsNothing);
    });

    testWidgets('going to the background saves at once, before the delay', (
      tester,
    ) async {
      await start(tester);
      await pick(tester, 'Category', 'Mass');
      await tester.enterText(valueField, '2');
      await tester.pump();

      // No time passes: only the pause relaunch sends can have saved it.
      await restart(tester);
      expect(find.text('Mass'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });
  });

  group('F17: inline tip', () {
    testWidgets('the first visit shows "Tap the result to copy it" under '
        'the result; × closes it, also after a relaunch', (tester) async {
      await launchApp(tester, composeReal(tester));
      await tester.pumpAndSettle();
      final tip = find.widgetWithText(InlineTip, 'Tap the result to copy it');
      expect(tip, findsOneWidget);
      expect(
        tester.getTopLeft(tip).dy,
        greaterThan(tester.getBottomLeft(find.byType(BigReadout)).dy),
      );
      await expectAccessible(tester);

      await tester.ensureVisible(find.bySemanticsLabel('Close tip'));
      await tester.tap(find.bySemanticsLabel('Close tip'));
      await tester.pumpAndSettle();
      expect(tip, findsNothing);

      await relaunchApp(tester);
      expect(tip, findsNothing);
    });

    testWidgets('pt and es wording', (tester) async {
      for (final (locale, text) in [
        ('pt', 'Toque no resultado para copiá-lo'),
        ('es', 'Toca el resultado para copiarlo'),
      ]) {
        await tester.pumpWidget(
          app(
            fakeDependencies(settings: InMemoryUnitsSettingsRepository()),
            locale,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(text), findsOneWidget);
      }
    });
  });
}
