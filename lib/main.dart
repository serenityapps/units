import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'l10n/app_localizations.dart';
import 'src/ui/categories_screen.dart';

void main() => runApp(const UnitsApp());

class UnitsApp extends StatelessWidget {
  const UnitsApp({super.key, this.locale});

  /// Forces a locale (tests); null follows the device.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return SerenityApp(
      title: 'Units',
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const CategoriesScreen(),
    );
  }
}
