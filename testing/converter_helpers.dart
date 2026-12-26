import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:serenity_ui/serenity_ui.dart';
import 'package:units/app.dart';
import 'package:units/ui/converter/widgets/choice_button.dart';
import 'package:units/ui/converter/widgets/converter_screen.dart';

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

/// The converter's value field (the search field is an EditableText too).
final valueField = find.descendant(
  of: find.byType(SerenityNumberField),
  matching: find.byType(EditableText),
);

/// The category header, the from unit or the to unit.
Finder choice(String row) => row == 'Category'
    ? find.byWidgetPredicate((w) => w is ChoiceButton && w.header)
    : find.widgetWithText(ChoiceButton, row);

Future<void> pick(WidgetTester tester, String row, String item) async {
  await tester.tap(choice(row));
  await tester.pumpAndSettle();
  final entry = find.widgetWithText(SerenityListTile, item);
  await tester.scrollUntilVisible(entry, 200, scrollable: listScrollable());
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

/// The scrollable of the list on top (sheet or picker), not a text field's.
Finder listScrollable() => find
    .ancestor(
      of: find.byType(SerenityListTile).last,
      matching: find.byType(Scrollable),
    )
    .first;

/// The result as shown: value and unit symbol ("212 °F").
String shown(WidgetTester tester) {
  final readout = tester.widget<BigReadout>(find.byType(BigReadout));
  return [readout.text, readout.unit].nonNulls.join(' ');
}

/// The app as `main` composes it, for serenity_test `launchApp`/`relaunch`.
///
/// A relaunch is a new process, which starts detached: relaunch() goes from
/// paused straight to resumed, which AppLifecycleListener rejects (paused →
/// resumed isn't a real transition), so the death is marked here until the
/// kit's relaunch does it.
ComposeApp composeReal(WidgetTester tester) => (launch) {
  if (launch.number > 1) {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
  }
  return app(
    composeDependencies(
      stores: launch.stores,
      clock: launch.clock,
      clipboard: FakeClipboardService(),
    ),
  );
};

/// serenity_test relaunch, then settles.
Future<void> relaunchApp(WidgetTester tester) async {
  await relaunch(tester);
  await tester.pumpAndSettle();
}

/// Opens "All units", scrolling the converter to its button first.
Future<void> openAllUnits(WidgetTester tester) async {
  final button = find.widgetWithText(SerenityButton, 'All units');
  await tester.scrollUntilVisible(
    button,
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}
