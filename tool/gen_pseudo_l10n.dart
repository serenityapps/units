// Writes the pseudo-locale classes (D33):
// - testing/pseudo/pseudo_localizations.g.dart from the generated
//   lib/l10n/app_localizations.dart;
// - testing/pseudo/pseudo_core_localizations.g.dart from serenity_core's
//   CoreLocalizations at the pinned kit.
// Run after changing an ARB key or bumping the kit:
//   dart run tool/gen_pseudo_l10n.dart
// test/l10n/pseudo_localizations_test.dart fails while a file misses a key.

import 'dart:convert';
import 'dart:io';

import '../testing/pseudo/generate.dart';

Future<void> main() async {
  const appOut = 'testing/pseudo/pseudo_localizations.g.dart';
  const coreOut = 'testing/pseudo/pseudo_core_localizations.g.dart';
  final appSource = File('lib/l10n/app_localizations.dart').readAsStringSync();
  File(appOut).writeAsStringSync(generatePseudoLocalizations(appSource));
  File(coreOut)
      .writeAsStringSync(generatePseudoCoreLocalizations(await coreSource()));
  final format = await Process.run('dart', ['format', appOut, coreOut]);
  stdout.write(format.stdout);
  stderr.write(format.stderr);
  exitCode = format.exitCode;
}

/// serenity_core's abstract CoreLocalizations, at the kit the app pins
/// (found through `.dart_tool/package_config.json`, as `flutter pub get`
/// wrote it).
Future<String> coreSource() async {
  final configFile = File('.dart_tool/package_config.json');
  final config = jsonDecode(configFile.readAsStringSync()) as Map;
  final core = (config['packages'] as List)
      .cast<Map<Object?, Object?>>()
      .firstWhere((p) => p['name'] == 'serenity_core');
  final root = configFile.absolute.uri.resolve('${core['rootUri']}/');
  return File.fromUri(root.resolve('lib/src/l10n/core_localizations.dart'))
      .readAsStringSync();
}
