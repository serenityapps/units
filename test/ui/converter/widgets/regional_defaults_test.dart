import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/data/services/region_source.dart';
import 'package:units/ui/converter/widgets/converter_screen.dart';

import '../../../../testing/converter_helpers.dart';
import '../../../../testing/fakes/app_dependencies.dart';
import '../../../../testing/fakes/fake_region_source.dart';

void main() {
  group('F13: device-based defaults on first launch', () {
    for (final (region, from, to) in [
      ('US', 'Foot (ft)', 'Metre (m)'),
      ('BR', 'Metre (m)', 'Foot (ft)'),
      ('GB', 'Mile (mi)', 'Kilometre (km)'),
    ]) {
      testWidgets('region $region: $from → $to', (tester) async {
        await tester.pumpWidget(
          app(
            fakeDependencies(
              converterState: InMemoryConverterStateRepository(),
              region: FakeRegionSource(region),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Length'), findsOneWidget);
        expect(find.text(from), findsOneWidget);
        expect(find.text(to), findsOneWidget);
      });
    }

    testWidgets(
      "the device's number format when it speaks the app's language",
      (tester) async {
        await tester.pumpWidget(
          app(
            fakeDependencies(
              converterState: InMemoryConverterStateRepository(),
              region: FakeRegionSource('ZA', 'en-ZA'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(valueField, '1000000');
        await tester.pump();
        expect(shown(tester), '3\u00A0280\u00A0839,895 ft');
      },
    );

    testWidgets('numberLocale picks the device or the app locale', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('pt'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(numberLocale(context, 'pt-BR'), 'pt-BR');
      expect(numberLocale(context, 'en-US'), 'pt');
    });
  });

  testWidgets('PlatformRegionSource reads the device locale', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('en', 'GB');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    final source = PlatformRegionSource(tester.platformDispatcher);
    expect(source.region, 'GB');
    expect(source.localeTag, 'en-GB');
    expect(PlatformRegionSource().localeTag, isNotEmpty);
  });
}
