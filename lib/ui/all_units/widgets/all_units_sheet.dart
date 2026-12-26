import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/converter/view_models/converter_view_model.dart';
import 'package:units/ui/core/unit_labels.dart';

/// "All units" (F9, §6.4): the value in every unit of the category, each
/// copyable, each with "Use" to make it the to unit. Uses the converter's
/// view model; it has none of its own.
Future<void> showAllUnitsSheet(
  BuildContext context, {
  required ConverterViewModel viewModel,
  required Clock clock,
}) {
  final l = AppLocalizations.of(context);
  return SerenitySheet.show<void>(
    context,
    title: l.allUnits,
    closeLabel: l.close,
    builder: (context) => ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => _AllUnits(viewModel: viewModel, clock: clock),
    ),
  );
}

class _AllUnits extends StatelessWidget {
  const _AllUnits({required this.viewModel, required this.clock});

  final ConverterViewModel viewModel;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = SerenityTheme.of(context);
    final c = theme.colors;
    final vm = viewModel;
    final fromText = vm.fromText;
    if (fromText == null) {
      return EmptyState(
        message: l.enterNumberFirst,
        icon: SerenityIcons.info,
        actionLabel: l.backToConverter,
        onAction: () => Navigator.of(context).pop(),
      );
    }
    String name(AllUnitsRow row) =>
        unitName(l, row.unit.id) ?? row.unit.id.value;
    return Padding(
      padding: const EdgeInsets.all(SerenitySpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$fromText ${vm.from.symbol}',
            style: theme.typography.title.copyWith(color: c.onSurface),
          ),
          const SizedBox(height: SerenitySpacing.s),
          for (final row in vm.allUnits)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: SerenitySpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ExcludeSemantics(
                          child: Text(
                            name(row),
                            style: theme.typography.caption.copyWith(
                              color: c.onSurfaceMuted,
                            ),
                          ),
                        ),
                        _value(context, row, name(row)),
                      ],
                    ),
                  ),
                  if (row.unit != vm.to)
                    SerenityButton(
                      label: l.useUnit,
                      semanticLabel: l.useUnitLabel(name(row)),
                      variant: SerenityButtonVariant.secondary,
                      onPressed: () {
                        vm.pickTo(row.unit);
                        Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _value(BuildContext context, AllUnitsRow row, String name) {
    final l = AppLocalizations.of(context);
    final theme = SerenityTheme.of(context);
    final text = row.text;
    final shown = text == null ? l.noValueInUnit : '$text ${row.unit.symbol}';
    final label = Text(
      shown,
      style: theme.typography.label.copyWith(color: theme.colors.onSurface),
    );
    return CopyableValue(
      semanticLabel: l.allUnitsRow(shown, name),
      copyHint: l.copyHint,
      copiedLabel: l.copiedValue(text ?? ''),
      onCopy: text == null
          ? null
          : () => unawaited(viewModel.copyValue.execute(text)),
      clock: clock,
      child: label,
    );
  }
}
