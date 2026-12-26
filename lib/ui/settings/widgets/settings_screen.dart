import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/app.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/settings/view_models/settings_view_model.dart';

/// Settings: the Precision choice (F11) for now.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelHost<SettingsViewModel>(
      create: (context) => SettingsViewModel(
        settings: AppScope.of<AppDependencies>(context).settings,
      ),
      builder: (context, viewModel) => SettingsView(viewModel: viewModel),
    );
  }
}

/// The settings widgets; state is in [viewModel].
class SettingsView extends StatelessWidget {
  const SettingsView({required this.viewModel, super.key});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = SerenityTheme.of(context);
    String label(DigitPrecision p) => switch (p.decimals) {
      null => l.precisionAuto,
      final d => l.precisionDecimals(d),
    };
    return ListenableBuilder(
      listenable: Listenable.merge([viewModel, viewModel.setPrecision]),
      builder: (context, _) => SerenityScaffold(
        title: l.settingsTitle,
        body: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(SerenitySpacing.m),
              child: Semantics(
                header: true,
                child: Text(
                  l.precisionLabel,
                  style: theme.typography.caption.copyWith(
                    color: theme.colors.onSurfaceMuted,
                  ),
                ),
              ),
            ),
            for (final p in SettingsViewModel.precisionChoices)
              MergeSemantics(
                child: Semantics(
                  selected: p == viewModel.precision,
                  inMutuallyExclusiveGroup: true,
                  child: SerenityListTile(
                    title: label(p),
                    subtitle: p.isAuto ? l.precisionAutoHint : null,
                    trailing: p == viewModel.precision
                        ? Text(
                            '✓',
                            style: theme.typography.body.copyWith(
                              color: theme.colors.onBackground,
                            ),
                          )
                        : null,
                    onTap: () => viewModel.setPrecision.execute(p),
                  ),
                ),
              ),
            if (viewModel.setPrecision.error)
              Padding(
                padding: const EdgeInsets.all(SerenitySpacing.m),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    l.settingNotSaved,
                    style: theme.typography.caption.copyWith(
                      color: theme.colors.danger,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
