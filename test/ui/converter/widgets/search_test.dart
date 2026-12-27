import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:serenity_ui/serenity_ui.dart';

import '../../../../testing/converter_helpers.dart';
import '../../../../testing/fakes/app_dependencies.dart';

final Finder _searchField = find.descendant(
  of: find.byType(SerenitySearchField),
  matching: find.byType(EditableText),
);

void main() {
  group('F5: search all units from home', () {
    testWidgets('"psi" → Pressure · Pound per square inch first; tap uses it', (
      tester,
    ) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await tester.enterText(_searchField, 'psi');
      await tester.pump();
      expect(find.byType(BigReadout), findsNothing);
      final headers = tester.widgetList<SectionHeader>(
        find.byType(SectionHeader),
      );
      expect(headers.first.title, 'Pressure');
      final rows = tester.widgetList<SerenityListTile>(
        find.byType(SerenityListTile),
      );
      expect(rows.first.title, 'Pound per square inch');
      expect(rows.first.subtitle, 'psi');
      await expectAccessible(tester);

      await tester.tap(find.text('Pound per square inch'));
      await tester.pumpAndSettle();
      expect(find.text('Pressure'), findsOneWidget);
      expect(find.text('Pound per square inch (psi)'), findsOneWidget);
      expect(
        tester.widget<EditableText>(_searchField).controller.text,
        isEmpty,
      );
    });

    testWidgets('"polegada" in pt → Polegada', (tester) async {
      await tester.pumpWidget(app(fakeDependencies(), 'pt'));
      await tester.pumpAndSettle();
      await tester.enterText(_searchField, 'polegada');
      await tester.pump();
      expect(
        tester
            .widgetList<SerenityListTile>(find.byType(SerenityListTile))
            .first
            .title,
        'Polegada',
      );
    });

    testWidgets('"kph" → km/h, accent- and case-insensitive', (tester) async {
      await tester.pumpWidget(app(fakeDependencies(), 'es'));
      await tester.pumpAndSettle();
      await tester.enterText(_searchField, 'KILÓMETRO POR');
      await tester.pump();
      expect(find.text('Kilómetro por hora'), findsOneWidget);
      await tester.enterText(_searchField, 'kph');
      await tester.pump();
      expect(find.text('Kilómetro por hora'), findsOneWidget);
    });

    testWidgets('no match: a sentence and "Clear search"', (tester) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await tester.enterText(_searchField, 'xyz');
      await tester.pump();
      expect(find.text('No unit matches "xyz"'), findsOneWidget);
      await tester.tap(find.widgetWithText(SerenityButton, 'Clear search'));
      await tester.pumpAndSettle();
      expect(find.byType(BigReadout), findsOneWidget);
    });

    testWidgets('back with a query clears it; the next back leaves', (
      tester,
    ) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await tester.enterText(_searchField, 'bar');
      await tester.pump();
      final handled = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(handled, isTrue);
      expect(find.byType(BigReadout), findsOneWidget);
      expect(
        tester.widget<EditableText>(_searchField).controller.text,
        isEmpty,
      );
    });
  });

  group('unit picker', () {
    testWidgets('lists the category, marks the selected unit', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await tester.tap(choice('To'));
      await tester.pumpAndSettle();
      expect(find.text('Convert to'), findsOneWidget);
      expect(find.text('Search in Length'), findsOneWidget);
      expect(find.byType(SectionHeader), findsNothing);
      expect(
        tester.getSemantics(find.text('Kilometre')),
        isSemantics(isSelected: true, isButton: true),
      );
      await expectAccessible(tester);
      handle.dispose();
    });

    testWidgets('searches the category, or all of them, and picks', (
      tester,
    ) async {
      await tester.pumpWidget(app(fakeDependencies()));
      await tester.pumpAndSettle();
      await tester.tap(choice('From'));
      await tester.pumpAndSettle();
      expect(find.text('Convert from'), findsOneWidget);
      await tester.enterText(_searchField, 'inch');
      await tester.pump();
      expect(find.text('Square inch'), findsNothing);
      await tester.tap(find.text('Search all categories'));
      await tester.pump();
      expect(find.text('Area'), findsOneWidget);
      await tester.enterText(_searchField, 'xyz');
      await tester.pump();
      expect(find.text('No unit matches "xyz"'), findsOneWidget);
      await tester.tap(find.widgetWithText(SerenityButton, 'Clear search'));
      await tester.pump();
      await tester.scrollUntilVisible(
        find.text('Bar'),
        300,
        scrollable: listScrollable(),
      );
      await tester.tap(find.text('Bar'));
      await tester.pumpAndSettle();
      expect(find.text('Pressure'), findsOneWidget);
      expect(find.text('Bar (bar)'), findsOneWidget);
    });
  });
}
