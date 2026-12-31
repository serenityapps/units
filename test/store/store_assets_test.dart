// Store screenshots and the feature graphic, rendered from the real app with
// fakes (UNT-17, PLATFORM §7.6). Not a check: it writes files and runs only
// when asked:
//   SERENITY_STORE_ASSETS=1 flutter test test/store/store_assets_test.dart
// then `python3 tool/flatten_store_images.py` drops the alpha channel Google
// Play refuses. Output: store/screenshots/<locale>/*.png (1080 × 1920) and
// store/feature-graphic*.png (1024 × 500).
@Tags(['store'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:serenity_ui/serenity_ui.dart';
import 'package:units/app.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';

import '../../testing/fakes/app_dependencies.dart';
import '../../testing/fakes/fake_converter_state_repository.dart';

final _enabled = Platform.environment['SERENITY_STORE_ASSETS'] == '1';

/// Play's locale folders for the app's languages, with the words each scene
/// needs (the search term, the All units button, the feature graphic's lines).
const _locales =
    <
      ({
        Locale locale,
        Locale device,
        String dir,
        String search,
        String allUnits,
        String title,
        String tagline,
        String marathon,
        String height,
      })
    >[
      (
        locale: Locale('en'),
        device: Locale('en', 'US'),
        dir: 'en-US',
        search: 'inch',
        allUnits: 'All units',
        title: 'Unit Converter',
        tagline: 'Offline. No ads. No account.',
        marathon: '10',
        height: '1.8',
      ),
      (
        locale: Locale('pt'),
        device: Locale('pt', 'BR'),
        dir: 'pt-BR',
        search: 'polegada',
        allUnits: 'Todas as unidades',
        title: 'Conversor de Unidades',
        tagline: 'Offline. Sem anúncios. Sem conta.',
        marathon: '10',
        height: '1,8',
      ),
      (
        locale: Locale('es'),
        device: Locale('es', 'MX'),
        dir: 'es-419',
        search: 'pulgada',
        allUnits: 'Todas las unidades',
        title: 'Conversor de Unidades',
        tagline: 'Sin conexión. Sin anuncios. Sin cuenta.',
        marathon: '10',
        height: '1,8',
      ),
    ];

FakeConverterStateRepository _state(
  UnitCategory category,
  String from,
  String to,
  String text,
) => FakeConverterStateRepository(
  ConverterState(
    category: category,
    from: UnitId(from),
    to: UnitId(to),
    text: text,
  ),
);

/// A 1080 × 1920 phone: 360 × 640 logical pixels at 3×.
void _phone(
  WidgetTester tester,
  Locale device, {
  Brightness brightness = Brightness.light,
}) {
  tester.view
    ..physicalSize = const Size(1080, 1920)
    ..devicePixelRatio = 3;
  tester.platformDispatcher
    ..platformBrightnessTestValue = brightness
    ..textScaleFactorTestValue = 1
    // The phone's own language and region: units reads the decimal mark and the
    // measurement system from them (D03).
    ..localeTestValue = device
    ..localesTestValue = [device];
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

Future<void> _save(WidgetTester tester, String path, double ratio) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(goldenBoundaryKey),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: ratio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Future<void> _app(
  WidgetTester tester,
  Locale locale,
  AppDependencies dependencies,
) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: goldenBoundaryKey,
      child: UnitsApp(locale: locale, dependencies: dependencies),
    ),
  );
  await tester.pumpAndSettle();
}

Finder get _list => find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

void main() {
  setUpAll(loadSerenityFonts);

  for (final l in _locales) {
    final dir = 'store/screenshots/${l.dir}';

    // No favorites row: the test font has no "→", which the chips show and
    // phones draw from a system fallback font.
    testWidgets('${l.dir}: converter', (tester) async {
      _phone(tester, l.device);
      await _app(
        tester,
        l.locale,
        fakeDependencies(
          converterState: _state(
            UnitCategory.temperature,
            'celsius',
            'fahrenheit',
            '100',
          ),
        ),
      );
      await _save(tester, '$dir/1-converter.png', 3);
    }, skip: !_enabled);

    testWidgets('${l.dir}: search', (tester) async {
      _phone(tester, l.device);
      await _app(tester, l.locale, fakeDependencies());
      await tester.enterText(
        find.descendant(
          of: find.byType(SerenitySearchField),
          matching: find.byType(EditableText),
        ),
        l.search,
      );
      await tester.pumpAndSettle();
      await _save(tester, '$dir/2-search.png', 3);
    }, skip: !_enabled);

    testWidgets('${l.dir}: all units', (tester) async {
      _phone(tester, l.device);
      await _app(
        tester,
        l.locale,
        fakeDependencies(
          converterState: _state(
            UnitCategory.length,
            'kilometre',
            'mile',
            l.marathon,
          ),
        ),
      );
      final button = find.widgetWithText(SerenityButton, l.allUnits);
      await tester.scrollUntilVisible(button, 200, scrollable: _list);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      await _save(tester, '$dir/3-all-units.png', 3);
    }, skip: !_enabled);

    testWidgets('${l.dir}: feet and inches, dark theme', (tester) async {
      _phone(tester, l.device, brightness: Brightness.dark);
      await _app(
        tester,
        l.locale,
        fakeDependencies(
          converterState: _state(
            UnitCategory.length,
            'metre',
            'foot',
            l.height,
          ),
        ),
      );
      await _save(tester, '$dir/4-feet-inches-dark.png', 3);
    }, skip: !_enabled);

    testWidgets('${l.dir}: feature graphic', (tester) async {
      tester.view
        ..physicalSize = const Size(1024, 500)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final icon = MemoryImage(File('store/icon-512.png').readAsBytesSync());
      const blue = Color(0xFF2F5D7C);
      await tester.pumpWidget(
        RepaintBoundary(
          key: goldenBoundaryKey,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ColoredBox(
              color: blue,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 72),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(56),
                      child: Image(image: icon, width: 280, height: 280),
                    ),
                    const SizedBox(width: 56),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.title,
                            style: const TextStyle(
                              fontFamily: serenityTestFontFamily,
                              fontSize: 60,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                              color: Color(0xFFFFFFFF),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            l.tagline,
                            style: const TextStyle(
                              fontFamily: serenityTestFontFamily,
                              fontSize: 32,
                              height: 1.25,
                              color: Color(0xFFA9D1F0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        final element = tester.element(find.byType(Image));
        await precacheImage(icon, element);
      });
      await tester.pumpAndSettle();
      final suffix = l.dir == 'en-US' ? '' : '-${l.dir}';
      await _save(tester, 'store/feature-graphic$suffix.png', 1);
    }, skip: !_enabled);
  }
}
