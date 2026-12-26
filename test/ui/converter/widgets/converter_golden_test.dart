import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';

import '../../../../testing/fakes/app_dependencies.dart';
import '../../../../testing/fakes/fake_converter_state_repository.dart';
import '../../../../testing/goldens.dart';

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

void main() {
  testAppGoldens(
    'converter: normal',
    file: 'converter_normal',
    dependencies: () => fakeDependencies(converterState: _saved('100')),
  );

  testAppGoldens(
    'converter: invalid input',
    file: 'converter_invalid',
    dependencies: () => fakeDependencies(converterState: _saved('abc')),
    variants: ValueVariant({GoldenVariant.light}),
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
}
