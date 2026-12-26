import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/app.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/core/unit_labels.dart';

/// Lists a category's units; tapping one returns it to the caller.
class UnitPickerScreen extends StatelessWidget {
  const UnitPickerScreen({super.key, required this.category});

  final UnitCategory category;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = SerenityTheme.of(context);
    final catalog = AppScope.of<AppDependencies>(context).catalog;
    return SerenityScaffold(
      title: l.chooseUnit,
      body: ListView(
        children: [
          for (final unit in catalog.unitsIn(category))
            SerenityListTile(
              title: unitName(l, unit.id) ?? unit.id.value,
              trailing: Text(
                unit.symbol,
                style: theme.typography.body.copyWith(
                  color: theme.colors.onSurfaceMuted,
                ),
              ),
              onTap: () => Navigator.of(context).pop(unit),
            ),
        ],
      ),
    );
  }
}
