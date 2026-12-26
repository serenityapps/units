import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';

import '../../testing/pseudo/generate.dart';
import '../../testing/pseudo/pseudo.dart';
import '../../testing/pseudo/pseudo_core_localizations.g.dart';
import '../../testing/pseudo/pseudo_localizations.g.dart';
import '../../tool/gen_pseudo_l10n.dart' show coreSource;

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

  test('the core pseudo-locale overrides every core message', () async {
    final core = await coreSource();
    final committed = File('testing/pseudo/pseudo_core_localizations.g.dart')
        .readAsStringSync();
    final coreOverridden = RegExp(
      r'String (?:get )?(\w+)(?:\([^)]*\))? =>\s*pseudo',
      multiLine: true,
    );
    final want = _members(core, declared);
    expect(want, contains('supportOnce'));
    expect(
      _members(committed, coreOverridden),
      want,
      reason: 'run: dart run tool/gen_pseudo_l10n.dart',
    );
    expect(
      _members(generatePseudoCoreLocalizations(core), coreOverridden),
      want,
    );
    final en = await CoreLocalizations.delegate.load(const Locale('en'));
    expect(PseudoCoreLocalizations(en).back, pseudo('Back'));
    expect(
      PseudoCoreLocalizations(en).supportOnce(r'R$ 9'),
      pseudo(en.supportOnce(r'R$ 9')),
    );
  });

  testWidgets('delegatesForTag: pseudo for en-XA and ar-XB only', (
    tester,
  ) async {
    expect(delegatesForTag('en'), isNull);
    expect(delegatesForTag('pt'), isNull);
    expect(delegatesForTag('en-XA'), hasLength(3));
    expect(delegatesForTag('ar-XB'), hasLength(3));
    expect(localeOfTag('ar-XB'), const Locale('ar', 'XB'));
    expect(localeOfTag('es'), const Locale('es'));
    for (final tag in ['en-XA', 'ar-XB']) {
      late CoreLocalizations core;
      late TextDirection direction;
      await tester.pumpWidget(
        Localizations(
          locale: localeOfTag(tag),
          delegates: delegatesForTag(tag)!,
          child: Builder(
            builder: (context) {
              core = CoreLocalizations.of(context);
              direction = Directionality.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(core.back, startsWith('['));
      expect(direction, tag == 'ar-XB' ? TextDirection.rtl : TextDirection.ltr);
    }
  });
}
