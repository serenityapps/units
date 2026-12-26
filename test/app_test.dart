import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:units/app.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';

Widget app(String locale) => UnitsApp(
  locale: Locale(locale),
  dependencies: AppDependencies(
    catalog: ConstUnitCatalogRepository(),
    engine: const ConversionEngine(),
  ),
);

void main() {
  testWidgets('converts 100 °C to °F end to end', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app('en'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.tap(find.text('Temperature'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('From'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Celsius'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('To'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fahrenheit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), '100');
    await tester.pump();
    expect(find.text('212 °F'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    await tester.tap(find.text('Swap units'));
    await tester.pump();
    expect(find.text('37.777778 °C'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('shows an error and no result for empty input', (tester) async {
    await tester.pumpWidget(app('en'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Length'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '');
    await tester.pump();
    expect(find.text('Enter a number'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('uses the decimal comma in Portuguese', (tester) async {
    await tester.pumpWidget(app('pt'));
    await tester.pumpAndSettle();
    expect(find.text('Comprimento'), findsOneWidget);
    await tester.tap(find.text('Comprimento'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '1,5');
    await tester.pump();
    // Default pair is metre -> kilometre.
    expect(find.text('0,0015 km'), findsOneWidget);
  });

  testWidgets('speaks Spanish', (tester) async {
    await tester.pumpWidget(app('es'));
    await tester.pumpAndSettle();
    expect(find.text('Longitud'), findsOneWidget);
  });
}
