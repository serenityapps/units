import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';

import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/data/repositories/favorites_repository.dart';
import 'package:units/data/repositories/recents_repository.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/data/services/region_source.dart';
import 'package:units/data/services/unsaved_key_value_stores.dart';
import 'package:units/domain/conversion/conversion_engine.dart';
import 'package:units/l10n/app_localizations.dart';
import 'package:units/routing/routes.dart';

/// The preferences prefix: the last segment of the `serenity.yaml` id.
const appKey = 'units';

/// `serenity.yaml` `id` (also the Android package name).
const appId = 'org.serenityapps.units';

/// Where the source lives (Help and about → Source code).
final sourceUrl = Uri.https('github.com', '/serenityapps/units');

/// Everything the screens need, built once in `main` (or by a test) and
/// reached through `AppScope.of<AppDependencies>(context)`.
@immutable
class AppDependencies {
  const AppDependencies({
    required this.catalog,
    required this.engine,
    required this.converterState,
    required this.settings,
    required this.favorites,
    required this.recents,
    required this.clipboard,
    required this.haptics,
    required this.region,
    required this.clock,
    required this.appearance,
    required this.launcher,
    required this.supporter,
    this.licences = const LicenceSources(),
  });

  final UnitCatalogRepository catalog;
  final ConversionEngine engine;
  final ConverterStateRepository converterState;
  final UnitsSettingsRepository settings;
  final FavoritesRepository favorites;
  final RecentsRepository recents;
  final ClipboardService clipboard;
  final Haptics haptics;
  final RegionSource region;
  final Clock clock;

  /// Settings → Appearance; [UnitsApp] follows it.
  final AppearanceSettings appearance;

  /// The only way the app opens a link (source code, store pages).
  final SafeLauncher launcher;

  /// The supporter purchase, for Settings → Support and rate.
  final SupportActions supporter;

  /// Where Open-source licences reads from.
  final LicenceSources licences;
}

/// What core's shell screens say about units, in the current language.
AboutInfo aboutUnits(AppLocalizations l) =>
    AboutInfo(appName: l.appTitle, appId: appId, sourceUrl: sourceUrl);

/// The production dependencies over the opened [stores], as `main` builds
/// them; null [stores] (they didn't open, already logged) keeps everything in
/// memory, so the app still works, unsaved. Relaunch tests compose the app
/// through this too, with a fake [supporterStore] (`main` passes the store's
/// `InAppPurchaseSupporterStore`).
AppDependencies composeDependencies({
  required KeyValueStores? stores,
  required Clock clock,
  ClipboardService? clipboard,
  RegionSource? region,
  required SupporterStore supporterStore,
}) {
  final prefs = Prefs(
    appKey: appKey,
    stores: stores ?? unsavedKeyValueStores(),
  );
  return AppDependencies(
    catalog: ConstUnitCatalogRepository(),
    engine: const ConversionEngine(),
    converterState: PrefsConverterStateRepository(prefs),
    settings: PrefsUnitsSettingsRepository(prefs),
    favorites: PrefsFavoritesRepository(prefs),
    recents: PrefsRecentsRepository(prefs),
    clipboard: clipboard ?? SystemClipboardService(),
    // serenity.yaml `haptics: true`.
    haptics: SystemHaptics(available: true, prefs: prefs),
    region: region ?? PlatformRegionSource(),
    clock: clock,
    appearance: AppearanceSettings(prefs),
    launcher: SafeLauncher(),
    supporter: SupporterController(
      store: supporterStore,
      prefs: prefs,
      clock: clock,
    ),
  );
}

/// The app: localization, theme and the first route.
class UnitsApp extends StatelessWidget {
  const UnitsApp({
    super.key,
    required this.dependencies,
    this.locale,
    this.localizationsDelegates,
  });

  final AppDependencies dependencies;

  /// Forces a locale (tests); null follows the device.
  final Locale? locale;

  /// Replaces the app's delegates (tests: the pseudo-locales, D33); core's
  /// strings and the widgets localizations come after them.
  final List<LocalizationsDelegate<Object?>>? localizationsDelegates;

  @override
  Widget build(BuildContext context) {
    return AppScope<AppDependencies>(
      dependencies: dependencies,
      child: SerenityShell(
        title: 'Units',
        appearance: dependencies.appearance,
        locale: locale,
        localizationsDelegates:
            localizationsDelegates ?? const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Routes.home(),
      ),
    );
  }
}
