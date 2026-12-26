import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meta/meta.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:units/app.dart';

import 'fakes/app_dependencies.dart';

/// One golden per variant of the whole app, as a user sees it: [UnitsApp]
/// over [dependencies] (fakes by default) in [locale], after [act]. Images go
/// to `goldens/<file>.<variant>.png` next to the test. Uses serenity_test's
/// variants, fonts and boundary, so CI's Linux runner renders the same bytes.
@isTest
void testAppGoldens(
  String description, {
  required String file,
  AppDependencies Function()? dependencies,
  Locale locale = const Locale('en'),
  ValueVariant<GoldenVariant>? variants,
  Future<void> Function(WidgetTester tester)? act,
  List<LocalizationsDelegate<Object?>>? localizationsDelegates,
}) {
  final all = variants ?? goldenVariants();
  setUpAll(loadSerenityFonts);
  testWidgets(
    description,
    (tester) async {
      final variant = all.currentValue!;
      applyVariant(tester, variant);
      await tester.pumpWidget(
        RepaintBoundary(
          key: goldenBoundaryKey,
          child: UnitsApp(
            locale: locale,
            localizationsDelegates: localizationsDelegates,
            dependencies: (dependencies ?? fakeDependencies)(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await act?.call(tester);
      await tester.pumpAndSettle();
      await expectGolden(file, variant);
    },
    variant: all,
    tags: 'golden',
  );
}
