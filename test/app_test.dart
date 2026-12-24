import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:units/main.dart';

void main() {
  testWidgets('lists categories and opens one', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const UnitsApp(locale: Locale('en')));
    await tester.pumpAndSettle();

    expect(find.text('Units'), findsOneWidget);
    expect(find.text('Temperature'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    await tester.tap(find.text('Temperature'));
    await tester.pumpAndSettle();
    expect(find.text('Celsius'), findsOneWidget);
    expect(find.text('°F'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('speaks Portuguese and Spanish', (tester) async {
    await tester.pumpWidget(const UnitsApp(locale: Locale('pt')));
    await tester.pumpAndSettle();
    expect(find.text('Comprimento'), findsOneWidget);

    await tester.pumpWidget(const UnitsApp(locale: Locale('es')));
    await tester.pumpAndSettle();
    expect(find.text('Longitud'), findsOneWidget);
  });
}
