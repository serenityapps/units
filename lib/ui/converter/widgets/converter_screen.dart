import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/app.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/routing/routes.dart';
import 'package:units/ui/converter/view_models/converter_view_model.dart';
import 'package:units/ui/core/unit_labels.dart';

/// Home: type a value, pick two units, read the result. Creates the
/// [ConverterViewModel] for [ConverterView].
class ConverterScreen extends StatelessWidget {
  const ConverterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelHost<ConverterViewModel>(
      create: (context) {
        final deps = AppScope.of<AppDependencies>(context);
        return ConverterViewModel(
          catalog: deps.catalog,
          engine: deps.engine,
          stateRepository: deps.converterState,
          settings: deps.settings,
          clipboard: deps.clipboard,
          clock: deps.clock,
          locale: Localizations.localeOf(context).toLanguageTag(),
        );
      },
      builder: (context, viewModel) => ConverterView(viewModel: viewModel),
    );
  }
}

/// The converter's widgets. Show/hide and layout only; everything else is
/// in [viewModel].
class ConverterView extends StatefulWidget {
  const ConverterView({required this.viewModel, super.key});

  final ConverterViewModel viewModel;

  @override
  State<ConverterView> createState() => _ConverterViewState();
}

class _ConverterViewState extends State<ConverterView> {
  late final TextEditingController _input = TextEditingController(
    text: widget.viewModel.text,
  );
  late final AppLifecycleListener _lifecycle;

  ConverterViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onPause: () => unawaited(_vm.onPaused()),
    );
    _vm.addListener(_syncText);
    _vm.autoSwitch.addListener(_announceSwitch);
  }

  /// The view model rewrote the text ("5 km" → "5"): show it, cursor at end.
  void _syncText() {
    if (_input.text == _vm.text) return;
    _input.value = TextEditingValue(
      text: _vm.text,
      selection: TextSelection.collapsed(offset: _vm.text.length),
    );
  }

  void _announceSwitch() {
    final unit = _vm.autoSwitch.value;
    if (unit == null) return;
    final l = AppLocalizations.of(context);
    final name = unitName(l, unit.id) ?? unit.id.value;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        l.convertingFrom('$name (${unit.symbol})'),
        Directionality.of(context),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vm
      ..setLocale(Localizations.localeOf(context).toLanguageTag())
      ..setLabels(AppUnitLabels(AppLocalizations.of(context)));
  }

  @override
  void dispose() {
    _vm
      ..removeListener(_syncText)
      ..autoSwitch.removeListener(_announceSwitch);
    _lifecycle.dispose();
    _input.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final picked = await Navigator.of(context).push(
      Routes.categoryPicker(
        categories: _vm.categories,
        unitCount: (c) => _vm.unitsIn(c).length,
        selected: _vm.category,
      ),
    );
    if (picked != null) _vm.setCategory(picked);
  }

  Future<void> _pickUnit({required bool from}) async {
    final picked = await Navigator.of(
      context,
    ).push(Routes.unitPicker(_vm.unitsInCategory));
    if (picked == null) return;
    from ? _vm.pickFrom(picked) : _vm.pickTo(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = SerenityTheme.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([_vm, _vm.copyResult]),
      builder: (context, _) {
        String nameOf(Unit u) => unitName(l, u.id) ?? u.id.value;
        final from = _vm.from;
        final to = _vm.to;
        final result = _vm.result;
        final shown = switch (result) {
          ResultValue(:final text) => '$text ${to.symbol}',
          ResultTooLarge() => l.resultTooLarge,
          ResultZeroInReciprocal() => l.zeroInReciprocal(from.symbol),
          NoResult() => '—',
        };
        return SerenityScaffold(
          title: l.appTitle,
          actions: [
            SerenityButton(
              label: l.settingsTitle,
              variant: SerenityButtonVariant.secondary,
              onPressed: () => Navigator.of(context).push(Routes.settings()),
            ),
          ],
          body: ListView(
            padding: const EdgeInsets.all(SerenitySpacing.m),
            children: [
              SerenityListTile(
                title: l.categoryLabel,
                subtitle: categoryNameOf(l, _vm.category),
                onTap: _pickCategory,
              ),
              const SizedBox(height: SerenitySpacing.s),
              SerenityNumberField(
                label: l.valueLabel,
                controller: _input,
                allowNegative: _vm.category == UnitCategory.temperature,
                errorText: _vm.inputInvalid ? l.invalidNumber : null,
                onChanged: _vm.setText,
              ),
              const SizedBox(height: SerenitySpacing.m),
              SerenityListTile(
                title: l.fromLabel,
                subtitle: '${nameOf(from)} (${from.symbol})',
                onTap: () => _pickUnit(from: true),
              ),
              SerenityListTile(
                title: l.toLabel,
                subtitle: '${nameOf(to)} (${to.symbol})',
                onTap: () => _pickUnit(from: false),
              ),
              const SizedBox(height: SerenitySpacing.s),
              SerenityButton(
                label: l.swapUnits,
                variant: SerenityButtonVariant.secondary,
                onPressed: _vm.swap,
              ),
              const SizedBox(height: SerenitySpacing.l),
              Semantics(
                container: true,
                liveRegion: true,
                label: switch (result) {
                  ResultValue(:final text) =>
                    '${l.resultLabel}: $text ${nameOf(to)}',
                  ResultTooLarge() => '${l.resultLabel}: ${l.resultTooLarge}',
                  ResultZeroInReciprocal() =>
                    '${l.resultLabel}: ${l.zeroInReciprocal(from.symbol)}',
                  NoResult() => null,
                },
                excludeSemantics: true,
                child: Text(
                  shown,
                  style: theme.typography.display.copyWith(
                    color: theme.colors.onBackground,
                  ),
                ),
              ),
              if (_vm.hint case final hint?)
                Text(
                  switch (hint) {
                    ReadAs(:final number) => l.readAs(number),
                    ReadAsIgnoring(:final number, :final suffix) =>
                      l.readAsIgnored(number, suffix),
                  },
                  style: theme.typography.body.copyWith(
                    color: theme.colors.onSurfaceMuted,
                  ),
                ),
              const SizedBox(height: SerenitySpacing.m),
              SerenityButton(
                label: _vm.copyResult.completed ? l.copied : l.copyResult,
                onPressed: _vm.canCopy ? _vm.copyResult.execute : null,
              ),
            ],
          ),
        );
      },
    );
  }
}
