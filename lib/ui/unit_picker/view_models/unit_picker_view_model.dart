import 'package:flutter/foundation.dart';

import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/domain/conversion/unit_search.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_labels.dart';

/// The unit list's state (§6.2): a search scoped to [category], or to every
/// category while [allCategories] is on.
class UnitPickerViewModel extends ChangeNotifier {
  UnitPickerViewModel({
    required UnitCatalogRepository catalog,
    required this.category,
    required this.selected,
    required UnitLabels labels,
  }) : _catalog = catalog,
       _search = UnitSearch([
         for (final c in catalog.categories) ...catalog.unitsIn(c),
       ], labels);

  final UnitCatalogRepository _catalog;
  final UnitSearch _search;

  /// The converter's category: the default scope.
  final UnitCategory category;

  /// The unit the list opened from; marked as selected.
  final UnitId selected;

  String _query = '';
  bool _allCategories = false;

  String get query => _query;
  bool get allCategories => _allCategories;

  void setQuery(String query) {
    if (query == _query) return;
    _query = query;
    notifyListeners();
  }

  void setAllCategories(bool on) {
    if (on == _allCategories) return;
    _allCategories = on;
    notifyListeners();
  }

  /// What the list shows: every unit in scope (catalog order) while the
  /// query is blank, else the matches, best first.
  List<UnitSearchGroup> get groups {
    if (_query.trim().isEmpty) {
      return [
        for (final c in _allCategories ? _catalog.categories : [category])
          UnitSearchGroup(c, _catalog.unitsIn(c)),
      ];
    }
    return _search.searchGrouped(
      _query,
      within: _allCategories ? null : category,
    );
  }

  /// The query found nothing ("No unit matches …").
  bool get noMatch => groups.isEmpty;
}
