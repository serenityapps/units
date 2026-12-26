import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';

import 'package:units/app.dart';
import 'package:units/data/repositories/converter_state_repository.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';

/// The preferences prefix: the last segment of the `serenity.yaml` id.
const appKey = 'units';

/// Composition root: opens the preferences, builds the dependencies and
/// starts the app. Preferences load before the first frame, so there is no
/// loading state (units.md §6).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installErrorHandlers();
  const clock = SystemClock();
  final converterState = switch (await KeyValueStoreOpener(now: clock.now)
      .open()) {
    Ok(:final value) => PrefsConverterStateRepository(
      Prefs(appKey: appKey, stores: value),
    ),
    // Already logged by the opener; the app still works, unsaved.
    Error() => InMemoryConverterStateRepository(),
  };
  runApp(
    UnitsApp(
      dependencies: AppDependencies(
        catalog: ConstUnitCatalogRepository(),
        engine: const ConversionEngine(),
        converterState: converterState,
        clipboard: SystemClipboardService(),
        clock: clock,
      ),
    ),
  );
}
