import 'package:flutter/widgets.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/converter/view_models/converter_view_model.dart';
import 'package:units/ui/core/unit_labels.dart';

/// Favorites then recents as [SerenityChip]s (F6, F7, §6.1): a `Wrap` of at
/// most two lines, never scrolling sideways (D28); chips that don't fit
/// collapse into "More (n)", which opens the whole list. From 1.5× text the
/// row is a column of up to three chips plus "More". Hidden when empty.
class ChipsRow extends StatelessWidget {
  const ChipsRow({
    required this.chips,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  final List<PairChip> chips;
  final ValueChanged<PairChip> onTap;
  final ValueChanged<PairChip> onRemove;

  /// Lines the wrap may use, and chips the column shows at large text.
  static const maxLines = 2;
  static const maxColumnChips = 3;

  @override
  Widget build(BuildContext context) {
    if (chips.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    Widget chip(PairChip c) => SerenityChip(
      label: l.pairChip(c.from.symbol, c.to.symbol),
      onTap: () => onTap(c),
      actions: [
        if (c.favorite)
          SerenityChipAction(
            label: l.removeFavorite,
            onSelected: () => onRemove(c),
          ),
      ],
      actionsLabel: c.favorite ? l.favoriteOptions : null,
      closeMenuLabel: l.closeMenu,
    );
    Widget more(int hidden) => SerenityChip(
      label: l.moreChips(hidden),
      onTap: () => _showAll(context),
    );
    final Widget row;
    if (scaler.scale(1) >= 1.5) {
      final shown = chips.take(maxColumnChips).toList();
      row = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final c in shown) chip(c),
          if (chips.length > shown.length) more(chips.length - shown.length),
        ],
      );
    } else {
      row = LayoutBuilder(
        builder: (context, constraints) {
          final fit = _fitting(context, constraints.maxWidth);
          return Wrap(
            spacing: SerenitySpacing.s,
            runSpacing: SerenitySpacing.xs,
            children: [
              for (final c in chips.take(fit)) chip(c),
              if (fit < chips.length) more(chips.length - fit),
            ],
          );
        },
      );
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l.chipsLabel,
      child: row,
    );
  }

  /// How many chips fit in [maxLines] of [width] with "More" after them.
  /// Chip widths are estimated from their labels and SerenityChip's padding
  /// and ⋮ button.
  int _fitting(BuildContext context, double width) {
    final l = AppLocalizations.of(context);
    final theme = SerenityTheme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double measure(String text, {required bool menu}) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: theme.typography.label),
        textScaler: scaler,
        textDirection: direction,
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w +
          2 * (SerenitySpacing.m - SerenitySpacing.xs) +
          2 * SerenityStroke.hairline +
          (menu ? serenityMinTouchTarget : 0);
    }

    final widths = [
      for (final c in chips)
        measure(l.pairChip(c.from.symbol, c.to.symbol), menu: c.favorite),
    ];
    int lines(Iterable<double> items) {
      var count = 1;
      var x = 0.0;
      for (final w in items) {
        final next = x == 0 ? w : x + SerenitySpacing.s + w;
        if (next > width && x > 0) {
          count++;
          x = w;
        } else {
          x = next;
        }
      }
      return count;
    }

    for (var k = chips.length; k > 0; k--) {
      final items = [
        ...widths.take(k),
        if (k < chips.length)
          measure(l.moreChips(chips.length - k), menu: false),
      ];
      if (lines(items) <= maxLines) return k;
    }
    return 0;
  }

  Future<void> _showAll(BuildContext context) async {
    final l = AppLocalizations.of(context);
    String names(PairChip c) =>
        '${unitName(l, c.from.id) ?? c.from.id.value} → '
        '${unitName(l, c.to.id) ?? c.to.id.value}';
    final favorites = chips.where((c) => c.favorite).toList();
    final recents = chips.where((c) => !c.favorite).toList();
    final picked = await SerenitySheet.show<PairChip>(
      context,
      title: l.chipsLabel,
      closeLabel: l.close,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (title, group) in [
            (l.favoritesTitle, favorites),
            (l.recentsTitle, recents),
          ])
            if (group.isNotEmpty) ...[
              SectionHeader(title: title),
              for (final c in group)
                SerenityListTile(
                  title: l.pairChip(c.from.symbol, c.to.symbol),
                  subtitle: names(c),
                  onTap: () => Navigator.of(context).pop(c),
                ),
            ],
        ],
      ),
    );
    if (picked != null) onTap(picked);
  }
}
