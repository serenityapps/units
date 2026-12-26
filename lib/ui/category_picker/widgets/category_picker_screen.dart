import 'package:flutter/widgets.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/domain/models/category.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/core/unit_labels.dart';

/// One row per category; tapping one pops it to the caller.
class CategoryPickerScreen extends StatelessWidget {
  const CategoryPickerScreen({
    required this.categories,
    required this.unitCount,
    required this.selected,
    super.key,
  });

  final List<UnitCategory> categories;

  /// How many units a category has, for each row's subtitle.
  final int Function(UnitCategory) unitCount;

  final UnitCategory selected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SerenityScaffold(
      title: l.chooseCategory,
      body: ListView(
        children: [
          for (final category in categories)
            MergeSemantics(
              child: Semantics(
                selected: category == selected,
                inMutuallyExclusiveGroup: true,
                child: SerenityListTile(
                  title: categoryNameOf(l, category),
                  subtitle: l.unitCount(unitCount(category)),
                  onTap: () => Navigator.of(context).pop(category),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
