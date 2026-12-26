import 'package:flutter/widgets.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/domain/conversion/unit_search.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/core/unit_labels.dart';

/// Units in groups (search results on home, the unit picker): a
/// [SectionHeader] per category when [showHeaders], one row per unit with its
/// name and symbol, a check on [selected]; [emptyMessage] shows an
/// [EmptyState] with "Clear search" instead.
class UnitList extends StatelessWidget {
  const UnitList({
    required this.groups,
    required this.onTap,
    required this.onClear,
    this.header = const [],
    this.showHeaders = true,
    this.selected,
    this.emptyMessage,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final List<UnitSearchGroup> groups;
  final ValueChanged<Unit> onTap;
  final VoidCallback onClear;

  /// Rows above the list that scroll with it (the search field).
  final List<Widget> header;
  final bool showHeaders;
  final UnitId? selected;
  final String? emptyMessage;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = SerenityTheme.of(context);
    final empty = emptyMessage;
    return ListView(
      padding: padding,
      children: [
        ...header,
        if (empty != null)
          EmptyState(
            message: empty,
            actionLabel: l.clearSearch,
            onAction: onClear,
          )
        else
          for (final group in groups) ...[
            if (showHeaders)
              SectionHeader(title: categoryNameOf(l, group.category)),
            for (final unit in group.units)
              MergeSemantics(
                child: Semantics(
                  selected: unit.id == selected,
                  child: SerenityListTile(
                    title: unitName(l, unit.id) ?? unit.id.value,
                    subtitle: unit.symbol,
                    trailing: unit.id == selected
                        ? Icon(
                            SerenityIcons.check,
                            size: SerenityIconSize.m,
                            color: theme.colors.primary,
                          )
                        : null,
                    onTap: () => onTap(unit),
                  ),
                ),
              ),
          ],
      ],
    );
  }
}
