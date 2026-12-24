import 'package:flutter_test/flutter_test.dart';
import 'package:units/conversion.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/src/ui/names.dart';

void main() {
  test('every unit has a name in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      for (final unit in allUnits) {
        expect(unitName(l, unit.id), isNotNull, reason: '${unit.id} $locale');
      }
    }
  });
}
