import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:serenity_ui/serenity_ui.dart';
import 'package:units/app.dart';
import 'package:units/data/repositories/favorites_repository.dart';
import 'package:units/data/repositories/recents_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/conversion_pair.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/ui/converter/widgets/choice_button.dart';

import '../../../../testing/converter_helpers.dart';
import '../../../../testing/fakes/app_dependencies.dart';
import '../../../../testing/fakes/fake_converter_state_repository.dart';
import '../../../../testing/goldens.dart';
import '../../../../testing/pseudo/pseudo.dart';

/// Opens on 100 °C → °F (F1's example).
FakeConverterStateRepository _saved(String text) =>
    FakeConverterStateRepository(
      ConverterState(
        category: UnitCategory.temperature,
        from: const UnitId('celsius'),
        to: const UnitId('fahrenheit'),
        text: text,
      ),
    );

AppDependencies _withChips() {
  final prefs = Prefs(appKey: 'units', stores: memoryKeyValueStores());
  final favorites = PrefsFavoritesRepository(prefs);
  final recents = PrefsRecentsRepository(prefs);
  ConversionPair p(String a, String b) => ConversionPair(UnitId(a), UnitId(b));
  unawaited(
    favorites.replaceAll([
      p('celsius', 'fahrenheit'),
      p('psi', 'bar'),
      p('metre', 'foot'),
    ]),
  );
  unawaited(
    recents.replaceAll([
      p('kilogram', 'pound'),
      p('kilometre', 'mile'),
      p('litre', 'usGallon'),
      p('hectare', 'acre'),
    ]),
  );
  return fakeDependencies(
    converterState: _saved('100'),
    favorites: favorites,
    recents: recents,
  );
}

void main() {
  testAppGoldens(
    'converter: normal',
    file: 'converter_normal',
    dependencies: () => fakeDependencies(converterState: _saved('100')),
  );

  testAppGoldens(
    'converter: first visit, with the copy tip (F17)',
    file: 'converter_tip',
    dependencies: () => fakeDependencies(
      converterState: _saved('100'),
      settings: InMemoryUnitsSettingsRepository(),
    ),
    variants: ValueVariant({GoldenVariant.light}),
  );

  testAppGoldens(
    'converter: invalid input',
    file: 'converter_invalid',
    dependencies: () => fakeDependencies(converterState: _saved('abc')),
  );

  testAppGoldens(
    'converter: tablet',
    file: 'converter_normal',
    dependencies: () => fakeDependencies(converterState: _saved('100')),
    variants: tabletVariant(),
  );

  testAppGoldens(
    'converter: category sheet',
    file: 'converter_category_sheet',
    dependencies: () => fakeDependencies(converterState: _saved('100')),
    variants: ValueVariant({GoldenVariant.light}),
    act: (tester) async {
      await tester.tap(find.bySemanticsLabel(RegExp('^Category: ')));
    },
  );

  testAppGoldens(
    'converter: search results',
    file: 'converter_search',
    act: (tester) async {
      await tester.enterText(
        find.descendant(
          of: find.byType(SerenitySearchField),
          matching: find.byType(EditableText),
        ),
        'inch',
      );
    },
  );

  testAppGoldens(
    'converter: search, no match',
    file: 'converter_search_empty',
    variants: ValueVariant({GoldenVariant.light}),
    act: (tester) async {
      await tester.enterText(
        find.descendant(
          of: find.byType(SerenitySearchField),
          matching: find.byType(EditableText),
        ),
        'fathom',
      );
    },
  );

  testAppGoldens(
    'unit picker',
    file: 'unit_picker',
    act: (tester) async {
      await tester.tap(find.bySemanticsLabel(RegExp('^To unit: ')));
    },
  );

  testAppGoldens(
    'converter: favorites and recents row',
    file: 'converter_chips',
    dependencies: _withChips,
    variants: ValueVariant({
      GoldenVariant.light,
      GoldenVariant.dark,
      GoldenVariant.light2x,
      GoldenVariant.highContrastDark,
    }),
  );

  testAppGoldens(
    'converter: mixed result',
    file: 'converter_mixed',
    dependencies: () => fakeDependencies(
      converterState: FakeConverterStateRepository(
        const ConverterState(
          category: UnitCategory.length,
          from: UnitId('metre'),
          to: UnitId('foot'),
          text: '1.8',
        ),
      ),
    ),
  );

  testAppGoldens(
    'all units sheet',
    file: 'all_units',
    dependencies: () => fakeDependencies(converterState: _saved('100')),
    act: openAllUnits,
  );

  testAppGoldens(
    'all units sheet: invalid input',
    file: 'all_units_invalid',
    dependencies: () => fakeDependencies(converterState: _saved('abc')),
    variants: ValueVariant({GoldenVariant.light}),
    act: openAllUnits,
  );

  testAppGoldens(
    'settings',
    file: 'settings',
    act: (tester) async {
      await tester.tap(find.bySemanticsLabel('Settings'));
    },
  );

  testAppGoldens(
    'converter: pseudo-locale en-XA (D33)',
    file: 'converter_pseudo',
    dependencies: () => fakeDependencies(converterState: _saved('100')),
    localizationsDelegates: pseudoDelegates(rtl: false),
    variants: ValueVariant({GoldenVariant.light, GoldenVariant.light2x}),
  );

  testAppGoldens(
    'converter: pseudo-RTL ar-XB (D33)',
    file: 'converter_pseudo_rtl',
    dependencies: () => fakeDependencies(converterState: _saved('100')),
    localizationsDelegates: pseudoDelegates(rtl: true),
    variants: ValueVariant({GoldenVariant.light}),
  );

  testAppGoldens(
    'unit picker: pseudo-RTL ar-XB',
    file: 'unit_picker_pseudo_rtl',
    localizationsDelegates: pseudoDelegates(rtl: true),
    variants: ValueVariant({GoldenVariant.light}),
    act: (tester) async {
      await tester.tap(find.byType(ChoiceButton).at(2));
    },
  );
}
