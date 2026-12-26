import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:units/app.dart';
import 'package:units/ui/converter/widgets/converter_screen.dart';

import '../../../../testing/fakes/app_dependencies.dart';

Widget app(AppDependencies deps, [String locale = 'en']) =>
    UnitsApp(locale: Locale(locale), dependencies: deps);

/// Puts [text] into the converter as a paste would. The kit's
/// SerenityNumberField still filters keystrokes to digits and one separator
/// (until PLT-12's NumberField takes free text), so text like "5 km" can only
/// reach the view model this way for now.
Future<void> input(WidgetTester tester, String text) async {
  tester
      .widget<ConverterView>(find.byType(ConverterView))
      .viewModel
      .setText(text);
  await tester.pump();
}

Future<void> pick(WidgetTester tester, String row, String item) async {
  await tester.tap(find.text(row));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.text(item),
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(find.text(item));
  await tester.pumpAndSettle();
}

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

    await tester.enterText(find.byType(EditableText), '100');
    await tester.pump();
    expect(find.text('212 °F'), findsOneWidget);
    expect(find.bySemanticsLabel('Result: 212 Fahrenheit'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    await tester.tap(find.text('Swap units'));
    await tester.pump();
    expect(find.text('37.77777778 °C'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the category list marks the current category', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(fakeDependencies()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Length')),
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
      await tester.tap(find.text(row));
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
    await tester.enterText(find.byType(EditableText), '');
    await tester.pump();
    expect(find.text('Enter a number'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('a result too large to show', (tester) async {
    await tester.pumpWidget(app(fakeDependencies()));
    await tester.pumpAndSettle();
    await pick(tester, 'From', 'Kilometre');
    await pick(tester, 'To', 'Micrometre');
    await tester.enterText(find.byType(EditableText), '1${'0' * 300}');
    await tester.pump();
    expect(find.text('Too large to show'), findsOneWidget);
  });

  testWidgets('0 L/100 km says it cannot be converted', (tester) async {
    await tester.pumpWidget(app(fakeDependencies()));
    await tester.pumpAndSettle();
    await pick(tester, 'Category', 'Fuel economy');
    await pick(tester, 'From', 'Litres per 100 kilometres');
    await pick(tester, 'To', 'Miles per US gallon');
    await tester.enterText(find.byType(EditableText), '0');
    await tester.pump();
    expect(find.text("0 L/100 km can't be converted"), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '5');
    await tester.pump();
    expect(find.text('47.04291667 mpg'), findsOneWidget);
  });

  testWidgets('copy puts the number on the clipboard', (tester) async {
    final clipboard = FakeClipboardService();
    await tester.pumpWidget(app(fakeDependencies(clipboard: clipboard)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '2500');
    await tester.pump();
    await tester.tap(find.text('Copy result'));
    await tester.pump();
    expect(clipboard.copies.single.text, '2.5');
    expect(find.text('Copied'), findsOneWidget);
  });

  testWidgets('uses the decimal comma in Portuguese', (tester) async {
    await tester.pumpWidget(app(fakeDependencies(), 'pt'));
    await tester.pumpAndSettle();
    expect(find.text('Comprimento'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '1,5');
    await tester.pump();
    expect(find.text('0,0015 km'), findsOneWidget);
  });

  testWidgets('speaks Spanish', (tester) async {
    await tester.pumpWidget(app(fakeDependencies(), 'es'));
    await tester.pumpAndSettle();
    expect(find.text('Longitud'), findsOneWidget);
  });

  group('F3: forgiving input', () {
    testWidgets('"1,000" in en reads as a thousand, with a hint', (
      tester,
    ) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), '1,000');
      await tester.pump();
      expect(find.text('1 km'), findsOneWidget);
      expect(find.text('Read as 1000'), findsOneWidget);
    });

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
      expect(find.text('5,000 m'), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        '5',
      );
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
      expect(find.text('0,005 km'), findsOneWidget);
    });

    testWidgets('invalid input keeps the text and asks for a number', (
      tester,
    ) async {
      await tester.pumpWidget(app(fakeDependencies(), 'es'));
      await tester.pumpAndSettle();
      await input(tester, 'abc');
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'abc',
      );
      expect(find.text('Introduce un número'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
    });
  });

  group('F2: opens on the last conversion', () {
    // A real kill and restart (serenity_test relaunch): the app is composed
    // as main.dart does, over preferences re-opened from the same file.
    ComposeApp compose(WidgetTester tester) => (launch) {
      // The old process died: a new engine starts detached. relaunch() goes
      // from paused straight to resumed, which AppLifecycleListener rejects
      // (paused → resumed isn't a real transition), so the death is marked
      // here until the kit's relaunch does it.
      if (launch.number > 1) {
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.detached,
        );
      }
      return app(
        composeDependencies(
          stores: launch.stores,
          clock: launch.clock,
          clipboard: FakeClipboardService(),
        ),
      );
    };

    Future<FakeClock> start(WidgetTester tester) async {
      final launch = await launchApp(tester, compose(tester));
      await tester.pumpAndSettle();
      return launch.clock;
    }

    Future<void> restart(WidgetTester tester) async {
      await relaunch(tester);
      await tester.pumpAndSettle();
    }

    testWidgets('convert 3 ft → m, relaunch: same category, pair, value', (
      tester,
    ) async {
      final clock = await start(tester);
      await pick(tester, 'From', 'Foot');
      await pick(tester, 'To', 'Metre');
      await tester.enterText(find.byType(EditableText), '3');
      await tester.pump();
      clock.elapse(const Duration(milliseconds: 300));
      await tester.pump();

      await restart(tester);
      expect(find.text('Length'), findsOneWidget);
      expect(find.text('Foot (ft)'), findsOneWidget);
      expect(find.text('Metre (m)'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('0.9144 m'), findsOneWidget);
      expect(find.text('Choose a category'), findsNothing);
    });

    testWidgets('going to the background saves at once, before the delay', (
      tester,
    ) async {
      await start(tester);
      await pick(tester, 'Category', 'Mass');
      await tester.enterText(find.byType(EditableText), '2');
      await tester.pump();

      // No time passes: only the pause relaunch sends can have saved it.
      await restart(tester);
      expect(find.text('Mass'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });
  });
}
