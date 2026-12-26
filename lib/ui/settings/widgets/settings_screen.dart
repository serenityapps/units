import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/app.dart';
import 'package:units/domain/models/conversion_pair.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/settings/view_models/settings_view_model.dart';

/// Settings (F14): core's shell with units' Conversion section first —
/// Precision, Remember recent conversions, Clear recents — then core's
/// Appearance, Haptics, Support and rate, Help and about. 7 rows (D15).
class UnitsSettingsScreen extends StatelessWidget {
  const UnitsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelHost<SettingsViewModel>(
      create: (context) {
        final deps = AppScope.of<AppDependencies>(context);
        return SettingsViewModel(
          settings: deps.settings,
          recents: deps.recents,
        );
      },
      builder: (context, viewModel) => SettingsView(viewModel: viewModel),
    );
  }
}

/// What core's shell screens need, from [AppDependencies] and the current
/// language: About, Help and tips (F17 lists the inline tip there, D04).
ShellServices shellServices(BuildContext context) {
  final deps = AppScope.of<AppDependencies>(context);
  final l = AppLocalizations.of(context);
  return ShellServices(
    about: aboutUnits(l),
    appearance: deps.appearance,
    haptics: deps.haptics,
    launcher: deps.launcher,
    clipboard: deps.clipboard,
    support: deps.supporter,
    tips: unitsTips(l),
    licences: deps.licences,
  );
}

/// Help and tips: the inline copy tip first (F17), then how to type a unit,
/// search and keep pairs.
List<HelpTip> unitsTips(AppLocalizations l) => [
  HelpTip(title: l.tipCopyTitle, body: l.tipCopyBody),
  HelpTip(title: l.tipTypeUnitTitle, body: l.tipTypeUnitBody),
  HelpTip(title: l.tipSearchTitle, body: l.tipSearchBody),
  HelpTip(title: l.tipFavoritesTitle, body: l.tipFavoritesBody),
];

/// The settings widgets; state is in [viewModel].
class SettingsView extends StatelessWidget {
  const SettingsView({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  void _toast(BuildContext context, String message, {VoidCallback? undo}) {
    final l = AppLocalizations.of(context);
    SerenityToast.show(
      context,
      message: message,
      closeLabel: l.close,
      actionLabel: undo == null ? null : l.undo,
      onAction: undo,
      announcement: undo == null ? null : l.undoAvailable(message),
      clock: AppScope.of<AppDependencies>(context).clock,
    );
  }

  /// Shows "Recents cleared" with Undo when [outcome] had pairs; a failed
  /// write says so instead.
  void _clearedToast(
    BuildContext context,
    (List<ConversionPair>, Result<void>) outcome,
  ) {
    final l = AppLocalizations.of(context);
    final (before, result) = outcome;
    if (result is Error<void>) {
      _toast(context, l.settingNotSaved);
      return;
    }
    if (before.isEmpty) return;
    _toast(
      context,
      l.recentsCleared,
      undo: () => unawaited(viewModel.restoreRecents(before)),
    );
  }

  Future<void> _pickPrecision(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final picked = await SerenitySheet.show<DigitPrecision>(
      context,
      title: l.precisionLabel,
      closeLabel: l.close,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in SettingsViewModel.precisionChoices)
            SerenityRadioRow(
              label: precisionLabel(l, p),
              checked: p == viewModel.precision,
              onTap: () => Navigator.of(context).pop(p),
            ),
        ],
      ),
    );
    if (picked == null) return;
    await viewModel.setPrecision.execute(picked);
    if (context.mounted && viewModel.setPrecision.error) {
      _toast(context, l.settingNotSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => SettingsScreen(
        services: shellServices(context),
        appSections: [
          SettingsSection(
            title: l.conversionSection,
            rows: [
              SettingsRow.choice(
                title: l.precisionLabel,
                value: precisionLabel(l, viewModel.precision),
                subtitle: viewModel.precision.isAuto
                    ? l.precisionAutoHint
                    : null,
                onTap: () => _pickPrecision(context),
              ),
              SettingsRow.toggle(
                title: l.rememberRecents,
                on: viewModel.rememberRecents,
                onChanged: (on) async {
                  final outcome = await viewModel.setRememberRecents(on);
                  if (context.mounted) _clearedToast(context, outcome);
                },
              ),
              SerenityListTile(
                title: l.clearRecents,
                onTap: viewModel.hasRecents
                    ? () async {
                        final outcome = await viewModel.clearRecents();
                        if (context.mounted) _clearedToast(context, outcome);
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Auto" or "2 decimals".
String precisionLabel(AppLocalizations l, DigitPrecision p) =>
    switch (p.decimals) {
      null => l.precisionAuto,
      final d => l.precisionDecimals(d),
    };
