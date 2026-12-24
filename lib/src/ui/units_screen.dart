import 'package:flutter/widgets.dart';
import 'package:serenity_ui/serenity_ui.dart';

import '../../conversion.dart';
import '../../l10n/app_localizations.dart';
import 'names.dart';

/// Lists the units of one category. The converter lands here next.
class UnitsScreen extends StatelessWidget {
  const UnitsScreen({super.key, required this.category});

  final UnitCategory category;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = SerenityTheme.of(context);
    return SerenityScaffold(
      title: categoryName(l, category),
      body: ListView(
        children: [
          for (final unit in unitsIn(category))
            SerenityListTile(
              title: unitName(l, unit.id) ?? unit.id,
              trailing: Text(
                unit.symbol,
                style: theme.typography.body.copyWith(
                  color: theme.colors.onSurfaceMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
