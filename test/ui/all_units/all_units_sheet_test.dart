import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_test/serenity_test.dart';

import '../../../testing/converter_helpers.dart';
import '../../../testing/fakes/app_dependencies.dart';

void main() {
  group('F9: all units', () {
    testWidgets('lists every unit; a row copies; Use sets the to unit', (
      tester,
    ) async {
      final clipboard = FakeClipboardService();
      await tester.pumpWidget(app(fakeDependencies(clipboard: clipboard)));
      await tester.pumpAndSettle();
      await tester.enterText(valueField, '1');
      await tester.pump();
      await openAllUnits(tester);
      expect(find.text('1 m'), findsNWidgets(2));
      expect(find.text('100 cm'), findsOneWidget);
      expect(find.text('Centimetre'), findsOneWidget);
      expect(find.bySemanticsLabel('100 cm, Centimetre'), findsOneWidget);
      await expectAccessible(tester);

      await tester.tap(find.text('100 cm'));
      await tester.pump();
      expect(clipboard.copies.single.text, '100');

      final use = find.bySemanticsLabel('Use Foot');
      await tester.ensureVisible(use);
      await tester.pumpAndSettle();
      await tester.tap(use);
      await tester.pumpAndSettle();
      expect(find.text('Foot (ft)'), findsOneWidget);
      expect(shown(tester), '3.280839895 ft');
    });

    testWidgets('a unit with no value shows a dash and does not copy', (
      tester,
    ) async {
      final clipboard = FakeClipboardService();
      await tester.pumpWidget(app(fakeDependencies(clipboard: clipboard)));
      await tester.pumpAndSettle();
      await pick(tester, 'Category', 'Fuel economy');
      await pick(tester, 'From', 'Litres per 100 kilometres');
      await tester.enterText(valueField, '0');
      await tester.pump();
      await openAllUnits(tester);
      expect(find.text('—'), findsWidgets);
      await tester.tap(find.text('—').first);
      await tester.pump();
      expect(clipboard.copies, isEmpty);
    });

    testWidgets('invalid input: "Enter a number first", then back', (
      tester,
    ) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await input(tester, 'x');
      await openAllUnits(tester);
      expect(find.text('Enter a number first'), findsOneWidget);
      await tester.tap(find.text('Back to the converter'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a number first'), findsNothing);
    });
  });

  group('F10: mixed results', () {
    testWidgets('to = foot: "5 ft 10.9 in" under the result', (tester) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await pick(tester, 'To', 'Foot');
      await tester.enterText(valueField, '1.8');
      await tester.pump();
      expect(find.text('5 ft 10.9 in'), findsOneWidget);
    });

    testWidgets('to = pound in Spanish: "7 lb 4,4 oz"', (tester) async {
      await tester.pumpWidget(app(fakeDependencies(), 'es'));
      await tester.pumpAndSettle();
      await pick(tester, 'Category', 'Masa');
      await pick(tester, 'De', 'Kilogramo');
      await pick(tester, 'A', 'Libra');
      await tester.enterText(valueField, '3,3');
      await tester.pump();
      expect(find.text('7 lb 4,4 oz'), findsOneWidget);
    });

    testWidgets('carries: 11.96 in → 1 ft 0 in, never 12 in', (tester) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await pick(tester, 'From', 'Inch');
      await pick(tester, 'To', 'Inch');
      await tester.enterText(valueField, '11.96');
      await tester.pump();
      expect(find.text('1 ft 0 in'), findsOneWidget);
    });
  });
}
