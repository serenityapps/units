import 'package:flutter/foundation.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_core/testing.dart';
import 'package:serenity_time/testing.dart';
import 'package:units/app.dart';
import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/data/repositories/favorites_repository.dart';
import 'package:units/data/repositories/recents_repository.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/data/services/region_source.dart';
import 'package:units/domain/conversion/conversion_engine.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';

import 'fake_region_source.dart';

/// The state most widget tests open on.
const metreToKilometre = ConverterState(
  category: UnitCategory.length,
  from: UnitId('metre'),
  to: UnitId('kilometre'),
  text: '1',
);

/// [AppDependencies] with fakes; pass any piece to replace it.
AppDependencies fakeDependencies({
  ConverterStateRepository? converterState,
  UnitsSettingsRepository? settings,
  FavoritesRepository? favorites,
  RecentsRepository? recents,
  ClipboardService? clipboard,
  Haptics? haptics,
  RegionSource? region,
  Clock? clock,
  AppearanceSettings? appearance,
  UrlLauncherPort? launcher,
  SupportActions? supporter,
  SupportPromptPolicy? supportPolicy,
  LicenceSources? licences,
}) {
  final fakeClock = clock ?? FakeClock();
  final policy =
      supportPolicy ??
      SupportPromptPolicy(
        prefs: Prefs(appKey: 'units', stores: memoryKeyValueStores()),
        clock: fakeClock,
      );
  return AppDependencies(
    catalog: ConstUnitCatalogRepository(),
    engine: const ConversionEngine(),
    // Metre → kilometre, "1" unless a test passes its own (fresh launches pass
    // an empty InMemoryConverterStateRepository).
    converterState:
        converterState ??
        (InMemoryConverterStateRepository()..save(metreToKilometre).ignore()),
    // A returning user's: the copy tip (F17) is closed unless a test passes
    // fresh settings.
    settings:
        settings ??
        (InMemoryUnitsSettingsRepository()..closeCopyTip().ignore()),
    favorites:
        favorites ??
        PrefsFavoritesRepository(
          Prefs(appKey: 'units', stores: memoryKeyValueStores()),
        ),
    recents:
        recents ??
        PrefsRecentsRepository(
          Prefs(appKey: 'units', stores: memoryKeyValueStores()),
        ),
    clipboard: clipboard ?? FakeClipboardService(),
    haptics: haptics ?? FakeHaptics(),
    region: region ?? FakeRegionSource(),
    clock: fakeClock,
    appearance:
        appearance ??
        AppearanceSettings(
          Prefs(appKey: 'units', stores: memoryKeyValueStores()),
        ),
    launcher: SafeLauncher(port: launcher ?? FakeUrlLauncherPort()),
    supporter: supporter ?? FakeSupportActions(),
    supportPolicy: policy,
    usage: UsageTracker(policy, clock: fakeClock),
    licences: licences ?? noLicences,
  );
}

/// Licences without Flutter's registry or the asset bundle (fast, stable
/// goldens): one package.
final noLicences = LicenceSources(
  packages: () => Stream.value(
    const LicenseEntryWithLineBreaks(['units'], 'Apache License 2.0'),
  ),
  assets: () async => const [],
);
