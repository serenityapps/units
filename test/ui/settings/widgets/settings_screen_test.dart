import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_core/testing.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:units/app.dart';
import 'package:units/data/repositories/units_settings_repository.dart';

import '../../../../testing/converter_helpers.dart';
import '../../../../testing/fakes/app_dependencies.dart';

void main() {
  testWidgets('F11: Precision → 2 decimals applies to the result at once', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final settings = InMemoryUnitsSettingsRepository();
    await tester.pumpWidget(
      UnitsApp(
        locale: const Locale('en'),
        dependencies: fakeDependencies(settings: settings),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '1234.5678');
    await tester.pump();
    expect(shown(tester), '1.2345678 km');

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Precision'), findsOneWidget);
    expect(find.text('Up to 10 significant digits'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    await tester.tap(find.text('2 decimals'));
    await tester.pump();
    expect(settings.precision.value, const DigitPrecision.fixed(2));
    expect(
      tester.getSemantics(find.text('2 decimals')),
      isSemantics(isSelected: true, isButton: true),
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(shown(tester), '1.23 km');

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No decimals'));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(shown(tester), '1 km');
    handle.dispose();
  });

  testWidgets('a failed save says so and still applies', (tester) async {
    final store = MemoryKeyValueStore()..writeError = Exception('disk full');
    final settings = PrefsUnitsSettingsRepository(
      memoryPrefs(
        appKey: 'units',
        stores: KeyValueStores(
          backedUp: store,
          deviceLocal: MemoryKeyValueStore(),
          session: MemoryKeyValueStore(),
        ),
      ),
    );
    await tester.pumpWidget(
      UnitsApp(
        locale: const Locale('pt'),
        dependencies: fakeDependencies(settings: settings),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Configurações'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 casa decimal'));
    await tester.pump();
    expect(
      find.text(
        'Não foi possível salvar esta configuração; ela vale até o app fechar.',
      ),
      findsOneWidget,
    );
    expect(settings.precision.value, const DigitPrecision.fixed(1));
  });

  testWidgets('Spanish labels', (tester) async {
    await tester.pumpWidget(
      UnitsApp(locale: const Locale('es'), dependencies: fakeDependencies()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('Automática'), findsOneWidget);
    expect(find.text('Sin decimales'), findsOneWidget);
  });
}
