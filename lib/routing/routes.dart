import 'package:flutter/widgets.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/ui/category_picker/widgets/category_picker_screen.dart';
import 'package:units/ui/converter/widgets/converter_screen.dart';
import 'package:units/ui/settings/widgets/settings_screen.dart';
import 'package:units/ui/unit_picker/widgets/unit_picker_screen.dart';

/// Typed route factories (Navigator 1.0, ENGINEERING §8).
abstract final class Routes {
  /// The first screen: the converter, on the last conversion (F2).
  static Widget home() => const ConverterScreen();

  /// Pops with the picked category, or null when the user goes back.
  static Route<UnitCategory> categoryPicker({
    required List<UnitCategory> categories,
    required int Function(UnitCategory) unitCount,
    required UnitCategory selected,
  }) => SerenityPageRoute<UnitCategory>(
    builder: (_) => CategoryPickerScreen(
      categories: categories,
      unitCount: unitCount,
      selected: selected,
    ),
  );

  /// Pops with the picked unit, or null when the user goes back.
  static Route<Unit> unitPicker(List<Unit> units) => SerenityPageRoute<Unit>(
    builder: (_) => UnitPickerScreen(units: units),
  );

  static Route<void> settings() =>
      SerenityPageRoute<void>(builder: (_) => const SettingsScreen());
}
