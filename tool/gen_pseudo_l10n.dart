// Writes testing/pseudo/pseudo_localizations.g.dart from the generated
// lib/l10n/app_localizations.dart. Run after changing an ARB key:
//   dart run tool/gen_pseudo_l10n.dart
// test/l10n/pseudo_localizations_test.dart fails while the file misses a key.

import 'dart:io';

import '../testing/pseudo/generate.dart';

Future<void> main() async {
  const out = 'testing/pseudo/pseudo_localizations.g.dart';
  final source = File('lib/l10n/app_localizations.dart').readAsStringSync();
  File(out).writeAsStringSync(generatePseudoLocalizations(source));
  final format = await Process.run('dart', ['format', out]);
  stdout.write(format.stdout);
  stderr.write(format.stderr);
  exitCode = format.exitCode;
}
