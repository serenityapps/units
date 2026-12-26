import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/app.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/routing/routes.dart';
import 'package:units/ui/core/unit_labels.dart';

/// Home screen: one row per category.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final catalog = AppScope.of<AppDependencies>(context).catalog;
    return SerenityScaffold(
      title: l.appTitle,
      body: ListView(
        children: [
          for (final category in catalog.categories)
            SerenityListTile(
              title: categoryName(l, category),
              subtitle: l.unitCount(catalog.unitsIn(category).length),
              onTap: () =>
                  Navigator.of(context).push(Routes.converter(category)),
            ),
        ],
      ),
    );
  }
}
