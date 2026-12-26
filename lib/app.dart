import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_ui/serenity_ui.dart';

import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/routing/routes.dart';

/// Everything the screens need, built once in `main` (or by a test) and
/// reached through `AppScope.of<AppDependencies>(context)`.
@immutable
class AppDependencies {
  const AppDependencies({
    required this.catalog,
    required this.engine,
    required this.converterState,
    required this.settings,
    required this.clipboard,
    required this.clock,
  });

  final UnitCatalogRepository catalog;
  final ConversionEngine engine;
  final ConverterStateRepository converterState;
  final UnitsSettingsRepository settings;
  final ClipboardService clipboard;
  final Clock clock;
}

/// The app: localization, theme and the first route.
class UnitsApp extends StatelessWidget {
  const UnitsApp({super.key, required this.dependencies, this.locale});

  final AppDependencies dependencies;

  /// Forces a locale (tests); null follows the device.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return AppScope<AppDependencies>(
      dependencies: dependencies,
      child: SerenityApp(
        title: 'Units',
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Routes.home(),
      ),
    );
  }
}
