import 'package:flutter/widgets.dart';
import 'package:serenity_ui/serenity_ui.dart';

import '../../conversion.dart';
import '../../l10n/app_localizations.dart';
import 'converter_screen.dart';
import 'names.dart';

/// Home screen: one row per category.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SerenityScaffold(
      title: l.appTitle,
      body: ListView(
        children: [
          for (final category in UnitCategory.values)
            SerenityListTile(
              title: categoryName(l, category),
              subtitle: l.unitCount(unitsIn(category).length),
              onTap: () => Navigator.of(context).push(
                SerenityPageRoute<void>(
                  builder: (_) => ConverterScreen(category: category),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
