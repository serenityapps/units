import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/app.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/ui/core/unit_labels.dart';
import 'package:units/ui/core/unit_list.dart';
import 'package:units/ui/unit_picker/view_models/unit_picker_view_model.dart';

/// Lists the units of [category] with a search (F5, §6.2); pops with the
/// unit tapped, or null on back.
class UnitPickerScreen extends StatelessWidget {
  const UnitPickerScreen({
    required this.category,
    required this.selected,
    required this.from,
    super.key,
  });

  final UnitCategory category;
  final UnitId selected;

  /// Opened from the from unit (else the to unit): picks the title.
  final bool from;

  @override
  Widget build(BuildContext context) {
    return ViewModelHost<UnitPickerViewModel>(
      create: (context) => UnitPickerViewModel(
        catalog: AppScope.of<AppDependencies>(context).catalog,
        category: category,
        selected: selected,
        labels: AppUnitLabels(AppLocalizations.of(context)),
      ),
      builder: (context, vm) => _UnitPickerView(viewModel: vm, from: from),
    );
  }
}

class _UnitPickerView extends StatefulWidget {
  const _UnitPickerView({required this.viewModel, required this.from});

  final UnitPickerViewModel viewModel;
  final bool from;

  @override
  State<_UnitPickerView> createState() => _UnitPickerViewState();
}

class _UnitPickerViewState extends State<_UnitPickerView> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() {
    _query.clear();
    widget.viewModel.setQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final vm = widget.viewModel;
    return SerenityScaffold(
      title: widget.from ? l.fromUnitTitle : l.toUnitTitle,
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) => UnitList(
          header: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SerenitySpacing.m,
              ),
              child: SerenitySearchField(
                controller: _query,
                hint: l.searchInCategory(categoryNameOf(l, vm.category)),
                clearLabel: l.clearSearch,
                onChanged: vm.setQuery,
              ),
            ),
            SettingsRow.toggle(
              title: l.searchAllCategories,
              on: vm.allCategories,
              onChanged: vm.setAllCategories,
            ),
          ],
          groups: vm.groups,
          showHeaders: vm.allCategories,
          selected: vm.selected,
          emptyMessage: vm.noMatch ? l.noUnitMatches(vm.query.trim()) : null,
          onClear: _clear,
          onTap: (unit) => Navigator.of(context).pop<Unit>(unit),
        ),
      ),
    );
  }
}
