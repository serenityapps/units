import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/app.dart';
import 'package:units/domain/conversion/number_format.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/routing/routes.dart';
import 'package:units/ui/core/unit_labels.dart';

/// Type a value, pick two units, read the result.
class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key, required this.category});

  final UnitCategory category;

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final _input = TextEditingController(text: '1');
  late Unit _from;
  late Unit _to;
  bool _pairSet = false;
  bool _copied = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pairSet) return;
    _pairSet = true;
    final units = AppScope.of<AppDependencies>(context).catalog
        .unitsIn(widget.category);
    _from = units[0];
    _to = units.length > 1 ? units[1] : units[0];
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool from}) async {
    final picked = await Navigator.of(context)
        .push(Routes.unitPicker(widget.category));
    if (picked == null || !mounted) return;
    setState(() => from ? _from = picked : _to = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = SerenityTheme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final engine = AppScope.of<AppDependencies>(context).engine;
    final from = _from;
    final to = _to;
    final value = parseUserNumber(_input.text);
    final converted = value == null ? null : engine.convert(value, from, to);
    final result = switch (converted) {
      Ok(:final value) => formatResult(value, locale),
      _ => null,
    };
    String nameOf(Unit u) => unitName(l, u.id) ?? u.id.value;

    return SerenityScaffold(
      title: categoryName(l, widget.category),
      body: ListView(
        padding: const EdgeInsets.all(SerenitySpacing.m),
        children: [
          SerenityNumberField(
            label: l.valueLabel,
            controller: _input,
            allowNegative: widget.category == UnitCategory.temperature,
            errorText: value == null ? l.invalidNumber : null,
            onChanged: (_) => setState(() => _copied = false),
          ),
          const SizedBox(height: SerenitySpacing.m),
          SerenityListTile(
            title: l.fromLabel,
            subtitle: '${nameOf(from)} (${from.symbol})',
            onTap: () => _pick(from: true),
          ),
          SerenityListTile(
            title: l.toLabel,
            subtitle: '${nameOf(to)} (${to.symbol})',
            onTap: () => _pick(from: false),
          ),
          const SizedBox(height: SerenitySpacing.s),
          SerenityButton(
            label: l.swapUnits,
            variant: SerenityButtonVariant.secondary,
            onPressed: () => setState(() {
              _from = to;
              _to = from;
            }),
          ),
          const SizedBox(height: SerenitySpacing.l),
          Semantics(
            container: true,
            liveRegion: true,
            label: result == null
                ? null
                : '${l.resultLabel}: $result ${nameOf(to)}',
            excludeSemantics: true,
            child: Text(
              result == null ? '—' : '$result ${to.symbol}',
              style: theme.typography.display.copyWith(
                color: theme.colors.onBackground,
              ),
            ),
          ),
          const SizedBox(height: SerenitySpacing.m),
          SerenityButton(
            label: _copied ? l.copied : l.copyResult,
            onPressed: result == null
                ? null
                : () async {
                    await Clipboard.setData(ClipboardData(text: result));
                    if (mounted) setState(() => _copied = true);
                  },
          ),
        ],
      ),
    );
  }
}
