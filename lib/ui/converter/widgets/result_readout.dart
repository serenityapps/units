import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/domain/models/unit.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/converter/view_models/converter_view_model.dart';

/// The result (F1, F8, F16): a [BigReadout] that announces each settled
/// value, wrapped in a [CopyableValue] (tap copies the number; long press or
/// ⋮ offers both copy forms).
class ResultReadout extends StatelessWidget {
  const ResultReadout({
    required this.viewModel,
    required this.unitName,
    required this.clock,
    required this.onCopy,
    required this.onCopyFromMenu,
    super.key,
  });

  final ConverterViewModel viewModel;
  final String Function(Unit unit) unitName;
  final Clock clock;
  final Future<void> Function() onCopy;
  final Future<void> Function({required bool withUnit}) onCopyFromMenu;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = viewModel;
    final to = vm.to;
    final (String text, String? unit, String spoken) = switch (vm.result) {
      ResultValue(:final text) => (
        text,
        to.symbol,
        l.resultSpoken(text, unitName(to)),
      ),
      ResultTooLarge() => (
        l.resultTooLarge,
        null,
        l.resultSpokenText(l.resultTooLarge),
      ),
      ResultZeroInReciprocal() => (
        l.zeroInReciprocal(vm.from.symbol),
        null,
        l.resultSpokenText(l.zeroInReciprocal(vm.from.symbol)),
      ),
      NoResult() => ('—', null, l.resultSpokenText(l.invalidNumber)),
    };
    final copyText = vm.copyText;
    final withUnit = vm.copyTextWithUnit;
    return BigReadout(
      text: text,
      unit: unit,
      spokenValue: spoken,
      announceLabel: l.announceResult,
      announceChanges: AnnounceChanges.always,
      settle: ConverterViewModel.settleDelay,
      clock: clock,
      decorate: (context, value) => CopyableValue(
        semanticLabel: spoken,
        copyHint: l.copyHint,
        copiedLabel: l.copiedValue(copyText ?? text),
        onCopy: copyText == null ? null : () => unawaited(onCopy()),
        moreActions: [
          if (copyText != null && withUnit != null) ...[
            (
              label: l.copyValue(copyText),
              onSelected: () => unawaited(onCopyFromMenu(withUnit: false)),
            ),
            (
              label: l.copyValue(withUnit),
              onSelected: () => unawaited(onCopyFromMenu(withUnit: true)),
            ),
          ],
        ],
        moreLabel: l.moreCopyOptions,
        closeMenuLabel: l.closeMenu,
        clock: clock,
        child: value,
      ),
    );
  }
}
