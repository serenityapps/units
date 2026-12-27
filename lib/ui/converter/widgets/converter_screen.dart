import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/app.dart';
import 'package:units/domain/conversion/mixed_unit_formatter.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/routing/routes.dart';
import 'package:units/ui/all_units/widgets/all_units_sheet.dart';
import 'package:units/ui/converter/view_models/converter_idle.dart';
import 'package:units/ui/converter/view_models/converter_view_model.dart';
import 'package:units/ui/converter/widgets/category_sheet.dart';
import 'package:units/ui/converter/widgets/chips_row.dart';
import 'package:units/ui/converter/widgets/choice_button.dart';
import 'package:units/ui/converter/widgets/gap_when_shown.dart';
import 'package:units/ui/converter/widgets/result_readout.dart';
import 'package:units/ui/core/unit_labels.dart';
import 'package:units/ui/core/unit_list.dart';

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
          favorites: deps.favorites,
          recents: deps.recents,
          clipboard: deps.clipboard,
          haptics: deps.haptics,
          clock: deps.clock,
          locale: numberLocale(context, deps.region.localeTag),
          region: deps.region.region,
        );
      },
      builder: (context, viewModel) => ConverterView(viewModel: viewModel),
    );
  }
}

/// The locale numbers are read and written in (F3, F13): the device's own
/// (its decimal mark and grouping) when it speaks the app's language, else
/// the app's.
String numberLocale(BuildContext context, String device) {
  final app = Localizations.localeOf(context);
  return device.split('-').first == app.languageCode
      ? device
      : app.toLanguageTag();
}

/// The widest the converter's column grows; wider screens centre it (§8.10).
const converterMaxWidth = 600.0;

/// The converter's widgets (units.md §6.1). Show/hide, layout and
/// announcements only; everything else is in [viewModel].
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
  final _search = TextEditingController();
  final _searchFocus = FocusNode();

  /// The supporter card's idle moment (F15); made once the app's
  /// dependencies are reachable.
  ConverterIdle? _idle;

  ConverterViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onPause: () => unawaited(_vm.onPaused()));
    _vm
      ..addListener(_syncText)
      ..addListener(_syncResult);
    _vm.autoSwitch.addListener(_announceSwitch);
    FocusManager.instance.addListener(_syncFocus);
  }

  void _syncResult() => _idle?.result = (_vm.result, _vm.to.id);

  /// Whether a text field (value or search) has focus; read after the
  /// frame, when the focused element is settled in the tree.
  void _syncFocus() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        final focused = FocusManager.instance.primaryFocus?.context;
        if (!mounted) return;
        _idle?.fieldFocused =
            focused != null &&
            focused.mounted &&
            focused.findAncestorWidgetOfExactType<EditableText>() != null;
      })
      ..ensureVisualUpdate();
  }

  /// Before each idle moment: record this session's use so far, and ask
  /// the store for the price once the card's other rules pass (core's slot
  /// asks only when it is first built, which can be before this session
  /// was counted).
  Future<void> _beforeIdle(AppDependencies deps) async {
    await deps.usage.checkpoint();
    final supporter = deps.supporter;
    if (deps.supportPolicy.eligible &&
        !supporter.isSupporter &&
        supporter.availability != SupportAvailability.available) {
      await supporter.refresh();
    }
  }

  /// Route and keyboard state, read after the frame (they change while the
  /// tree builds, and the card's slot listens).
  void _syncScreen() {
    final idle = _idle;
    if (idle == null) return;
    final onScreen = ModalRoute.isCurrentOf(context) ?? true;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      idle
        ..onScreen = onScreen
        ..keyboardOpen = keyboard;
    });
  }

  /// The view model rewrote the text ("5 km" → "5"): show it, cursor at end.
  void _syncText() {
    if (_input.text == _vm.text) return;
    _input.value = TextEditingValue(
      text: _vm.text,
      selection: TextSelection.collapsed(offset: _vm.text.length),
    );
  }

  String _name(Unit unit) =>
      unitName(AppLocalizations.of(context), unit.id) ?? unit.id.value;

  void _announceSwitch() {
    final unit = _vm.autoSwitch.value;
    if (unit == null) return;
    final l = AppLocalizations.of(context);
    unawaited(
      announcePolitely(
        context,
        l.convertingFrom('${_name(unit)} (${unit.symbol})'),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vm
      ..setLocale(
        numberLocale(
          context,
          AppScope.of<AppDependencies>(context).region.localeTag,
        ),
      )
      ..setLabels(AppUnitLabels(AppLocalizations.of(context)));
    if (_idle == null) {
      final deps = AppScope.of<AppDependencies>(context);
      _idle = ConverterIdle(
        clock: deps.clock,
        beforeIdle: () => _beforeIdle(deps),
      );
      _syncResult();
      _syncFocus();
    }
    _syncScreen();
  }

  @override
  void dispose() {
    _vm
      ..removeListener(_syncText)
      ..removeListener(_syncResult)
      ..autoSwitch.removeListener(_announceSwitch);
    FocusManager.instance.removeListener(_syncFocus);
    _idle?.dispose();
    _lifecycle.dispose();
    _input.dispose();
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final picked = await showCategorySheet(
      context,
      categories: _vm.categories,
      selected: _vm.category,
      unitCount: (c) => _vm.unitsIn(c).length,
    );
    if (picked != null) _vm.setCategory(picked);
  }

  Future<void> _pickUnit({required bool from}) async {
    final picked = await Navigator.of(context).push(
      Routes.unitPicker(
        category: _vm.category,
        selected: from ? _vm.from.id : _vm.to.id,
        from: from,
      ),
    );
    if (picked == null) return;
    from ? _vm.pickFrom(picked) : _vm.pickTo(picked);
  }

  /// Empties the search and returns to the converter (also system back with
  /// text in the field, D38).
  void _clearSearch() {
    _search.clear();
    _vm.clearSearch();
    _searchFocus.unfocus();
  }

  void _useResult(Unit unit) {
    _search.clear();
    _searchFocus.unfocus();
    _vm.applySearchResult(unit);
  }

  /// Swaps and says the new pair (F4).
  void _swap() {
    _vm.swap();
    final l = AppLocalizations.of(context);
    unawaited(
      announcePolitely(context, l.unitsSwapped(_name(_vm.from), _name(_vm.to))),
    );
  }

  void _toast(String message, {VoidCallback? undo}) {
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

  Future<void> _toggleFavorite() async {
    await _vm.toggleFavorite.execute();
    if (mounted && _vm.toggleFavorite.error) {
      _toast(AppLocalizations.of(context).favoritesNotSaved);
    }
  }

  /// Removes a favorite chip, with Undo (F6).
  Future<void> _removeFavorite(PairChip chip) async {
    final (before, result) = await _vm.removeFavorite(chip.pair);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    if (result is Error<void>) {
      _toast(l.favoritesNotSaved);
      return;
    }
    _toast(
      l.favoriteRemoved(l.pairChip(chip.from.symbol, chip.to.symbol)),
      undo: () => unawaited(_vm.restoreFavorites(before)),
    );
  }

  /// One-tap copy: [CopyableValue] shows and announces "Copied 212" itself;
  /// only a failure needs a message.
  Future<void> _copyTapped() async {
    await _vm.copyResult.execute();
    if (mounted && _vm.copyResult.error) {
      _toast(AppLocalizations.of(context).copyFailed);
    }
  }

  /// A copy from the "More copy options" menu: the menu closes, so a toast
  /// confirms it (F8).
  Future<void> _copyFromMenu({required bool withUnit}) async {
    final command = withUnit ? _vm.copyResultWithUnit : _vm.copyResult;
    final text = withUnit ? _vm.copyTextWithUnit : _vm.copyText;
    await command.execute();
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    _toast(command.error ? l.copyFailed : l.copiedValue(text!));
  }

  Widget _converter(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = SerenityTheme.of(context);
    final from = _vm.from;
    final to = _vm.to;
    final categoryName = categoryNameOf(l, _vm.category);
    return ListView(
      padding: const EdgeInsets.all(SerenitySpacing.m),
      children: [
        if (_vm.chips.isNotEmpty) ...[
          ChipsRow(
            chips: _vm.chips,
            onTap: _vm.applyPair,
            onRemove: (c) => unawaited(_removeFavorite(c)),
          ),
          const SizedBox(height: SerenitySpacing.s),
        ],
        ChoiceButton(
          value: categoryName,
          header: true,
          semanticLabel: l.categoryButton(categoryName),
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
        if (_vm.hint case final hint?)
          Padding(
            padding: const EdgeInsets.only(top: SerenitySpacing.xs),
            child: Text(
              switch (hint) {
                ReadAs(:final number) => l.readAs(number),
                ReadAsIgnoring(:final number, :final suffix) => l.readAsIgnored(
                  number,
                  suffix,
                ),
              },
              style: theme.typography.caption.copyWith(
                color: theme.colors.onSurfaceMuted,
              ),
            ),
          ),
        const SizedBox(height: SerenitySpacing.s),
        ChoiceButton(
          caption: l.fromLabel,
          value: '${_name(from)} (${from.symbol})',
          semanticLabel: l.fromUnitButton(_name(from)),
          onTap: () => _pickUnit(from: true),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SerenityIconButton(
            icon: SerenityIcons.arrowUpDown,
            label: l.swapUnits,
            onPressed: _swap,
          ),
        ),
        ChoiceButton(
          caption: l.toLabel,
          value: '${_name(to)} (${to.symbol})',
          semanticLabel: l.toUnitButton(_name(to)),
          onTap: () => _pickUnit(from: false),
        ),
        const SizedBox(height: SerenitySpacing.l),
        ResultReadout(
          viewModel: _vm,
          unitName: _name,
          clock: AppScope.of<AppDependencies>(context).clock,
          onCopy: _copyTapped,
          onCopyFromMenu: _copyFromMenu,
        ),
        if (_vm.mixed case final mixed?)
          Text(
            switch (mixed.kind) {
              MixedKind.feetInches => l.mixedFeetInches(
                mixed.major,
                mixed.minor,
              ),
              MixedKind.poundsOunces => l.mixedPoundsOunces(
                mixed.major,
                mixed.minor,
              ),
            },
            style: theme.typography.body.copyWith(
              color: theme.colors.onSurfaceMuted,
            ),
          ),
        if (_vm.showCopyTip) ...[
          const SizedBox(height: SerenitySpacing.s),
          InlineTip(
            message: l.copyTip,
            closeLabel: l.closeTip,
            onClose: () => unawaited(_vm.closeCopyTip()),
          ),
        ],
        _supportSlot(context),
        const SizedBox(height: SerenitySpacing.s),
        Row(
          children: [
            SerenityIconButton(
              icon: SerenityIcons.star,
              label: l.favoriteToggle,
              selected: _vm.isFavorite,
              onPressed: _toggleFavorite,
            ),
            const SizedBox(width: SerenitySpacing.s),
            Flexible(
              child: SerenityButton(
                label: l.allUnits,
                variant: SerenityButtonVariant.secondary,
                onPressed: () => showAllUnitsSheet(
                  context,
                  viewModel: _vm,
                  clock: AppScope.of<AppDependencies>(context).clock,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The supporter card's place: below the result, in the flow, never over
  /// it (F15, units.md §8.6). Core decides whether it shows.
  Widget _supportSlot(BuildContext context) {
    final deps = AppScope.of<AppDependencies>(context);
    return GapWhenShown(
      // Keeps the slot's state when lines above it come and go.
      key: const ValueKey('supportSlot'),
      gap: SerenitySpacing.s,
      child: SupportPromptSlot(
        policy: deps.supportPolicy,
        supporter: deps.supporter,
        isIdle: _idle!,
        about: aboutUnits(AppLocalizations.of(context)),
        launcher: deps.launcher,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        return SerenityScaffold(
          title: l.appTitle,
          actions: [
            SettingsButton(
              onPressed: () => Navigator.of(context).push(Routes.settings()),
            ),
          ],
          body: PopScope(
            canPop: !_vm.searching,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _clearSearch();
            },
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: converterMaxWidth),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SerenitySpacing.m,
                      ),
                      child: SerenitySearchField(
                        controller: _search,
                        focusNode: _searchFocus,
                        hint: l.searchUnits,
                        clearLabel: l.clearSearch,
                        onChanged: _vm.setQuery,
                      ),
                    ),
                    Expanded(
                      child: _vm.searching
                          ? UnitList(
                              groups: _vm.searchResults,
                              padding: const EdgeInsets.symmetric(
                                vertical: SerenitySpacing.s,
                              ),
                              emptyMessage: _vm.searchResults.isEmpty
                                  ? l.noUnitMatches(_vm.query.trim())
                                  : null,
                              onClear: _clearSearch,
                              onTap: _useResult,
                            )
                          : _converter(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
