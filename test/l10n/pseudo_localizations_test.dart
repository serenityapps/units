import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../testing/pseudo/generate.dart';
import '../../testing/pseudo/pseudo.dart';
import '../../testing/pseudo/pseudo_localizations.g.dart';

Set<String> _members(String source, RegExp pattern) => {
  for (final m in pattern.allMatches(source)) m[1]!,
};

void main() {
  final abstract = File('lib/l10n/app_localizations.dart').readAsStringSync();
  final committed = File('testing/pseudo/pseudo_localizations.g.dart')
      .readAsStringSync();
  final declared = RegExp(r'^  String (?:get )?(\w+)[;(]', multiLine: true);
  final overridden = RegExp(
    r'String (?:get )?(\w+)(?:\([^)]*\))? =>\s*pseudo',
    multiLine: true,
  );

  test('the pseudo-locale overrides every shown message', () {
    final want = _members(abstract, declared)
      ..removeWhere((k) => k.startsWith('aliases_'));
    expect(
      _members(committed, overridden),
      want,
      reason: 'run: dart run tool/gen_pseudo_l10n.dart',
    );
    expect(_members(generatePseudoLocalizations(abstract), overridden), want);
  });

  test('pseudo text is accented, bracketed and about 40 % longer', () {
    expect(pseudo('Swap units'), '[Šŵáp ûñîţš ····]');
    expect(pseudo(''), '[]');
    expect(PseudoAppLocalizations().readAs('12'), '[Ŕéáď áš 12 ····]');
    expect(PseudoAppLocalizations().aliases_metre, isNotEmpty);
  });
}
