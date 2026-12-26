import 'package:flutter/widgets.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/domain/models/unit.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/core/unit_labels.dart';

/// Lists units; tapping one pops it to the caller.
class UnitPickerScreen extends StatelessWidget {
  const UnitPickerScreen({required this.units, super.key});

  final List<Unit> units;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = SerenityTheme.of(context);
    return SerenityScaffold(
      title: l.chooseUnit,
      body: ListView(
        children: [
          for (final unit in units)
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
