import 'package:flutter/widgets.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/domain/models/category.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/core/unit_labels.dart';

/// The 12 categories in a [SerenitySheet]; completes with the one tapped, or
/// null when closed.
Future<UnitCategory?> showCategorySheet(
  BuildContext context, {
  required List<UnitCategory> categories,
  required UnitCategory selected,
  required int Function(UnitCategory) unitCount,
}) {
  final l = AppLocalizations.of(context);
  return SerenitySheet.show<UnitCategory>(
    context,
    title: l.chooseCategory,
    closeLabel: l.close,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final category in categories)
          MergeSemantics(
            child: Semantics(
              selected: category == selected,
              inMutuallyExclusiveGroup: true,
              child: SerenityListTile(
                title: categoryNameOf(l, category),
                subtitle: l.unitCount(unitCount(category)),
                trailing: category == selected
                    ? Icon(
                        SerenityIcons.check,
                        size: SerenityIconSize.m,
                        color: SerenityTheme.of(context).colors.primary,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(category),
              ),
            ),
          ),
      ],
    ),
  );
}
