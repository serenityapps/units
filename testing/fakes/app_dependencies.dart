import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_core/testing.dart';
import 'package:serenity_time/testing.dart';
import 'package:units/app.dart';
import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/data/repositories/favorites_repository.dart';
import 'package:units/data/repositories/recents_repository.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/data/repositories/units_settings_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';

/// [AppDependencies] with fakes; pass any piece to replace it.
AppDependencies fakeDependencies({
  ConverterStateRepository? converterState,
  UnitsSettingsRepository? settings,
  FavoritesRepository? favorites,
  RecentsRepository? recents,
  ClipboardService? clipboard,
  Haptics? haptics,
  Clock? clock,
}) => AppDependencies(
  catalog: ConstUnitCatalogRepository(),
  engine: const ConversionEngine(),
  converterState: converterState ?? InMemoryConverterStateRepository(),
  settings: settings ?? InMemoryUnitsSettingsRepository(),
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
  clock: clock ?? FakeClock(),
);
