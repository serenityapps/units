import 'dart:io' show Platform;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:units/app.dart';

import '../testing/fakes/app_dependencies.dart';

/// The locale `integration-test.yml` runs this file with: en, pt, es and the
/// pseudo-locales en-XA and ar-XB (PLATFORM §4).
const localeTag = String.fromEnvironment(
  'SERENITY_LOCALE',
  defaultValue: 'en',
);

Locale parseTag(String tag) {
  final parts = tag.split('-');
  return parts.length > 1 ? Locale(parts[0], parts[1]) : Locale(parts[0]);
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('launches on the converter ($localeTag)', (tester) async {
    await tester.pumpWidget(
      UnitsApp(locale: parseTag(localeTag), dependencies: fakeDependencies()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(UnitsApp), findsOneWidget);

    if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();
    await binding.takeScreenshot('converter');
  });
}
