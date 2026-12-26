import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:units/app.dart';

import '../../testing/fakes/app_dependencies.dart';

void main() {
  // One smoke test per shipped locale (ENGINEERING §10): the converter opens
  // on the default pair, named in that language.
  const cases = [
    (Locale('en'), 'Length', 'Metre'),
    (Locale('en', 'US'), 'Length', 'Meter'),
    (Locale('pt'), 'Comprimento', 'Metro'),
    (Locale('es'), 'Longitud', 'Metro'),
  ];
  for (final (locale, category, metre) in cases) {
    testWidgets('opens in $locale', (tester) async {
      await tester.pumpWidget(
        UnitsApp(locale: locale, dependencies: fakeDependencies()),
      );
      await tester.pumpAndSettle();
      expect(find.text(category), findsOneWidget);
      expect(find.textContaining(metre), findsWidgets);
    });
  }
}
