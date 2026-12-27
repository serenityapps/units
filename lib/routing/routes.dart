import 'package:flutter/widgets.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/ui/converter/widgets/converter_screen.dart';
import 'package:units/ui/settings/widgets/settings_screen.dart';
import 'package:units/ui/unit_picker/widgets/unit_picker_screen.dart';

/// Typed route factories (Navigator 1.0, ENGINEERING §8).
abstract final class Routes {
  /// The first screen: the converter, on the last conversion (F2).
  static Widget home() => const ConverterScreen();

  /// The units of [category] with a search; pops with the picked unit, or
  /// null when the user goes back.
  static Route<Unit> unitPicker({
    required UnitCategory category,
    required UnitId selected,
    required bool from,
  }) => SerenityPageRoute<Unit>(
    builder: (_) =>
        UnitPickerScreen(category: category, selected: selected, from: from),
  );

  static Route<void> settings() =>
      SerenityPageRoute<void>(builder: (_) => const UnitsSettingsScreen());
}
