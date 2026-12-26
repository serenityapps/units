import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';

import 'package:units/app.dart';

/// Composition root: opens the preferences, builds the dependencies and
/// starts the app. Preferences load before the first frame, so there is no
/// loading state (units.md §6).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  installErrorHandlers();
  const clock = SystemClock();
  final stores = switch (await KeyValueStoreOpener(now: clock.now).open()) {
    Ok(:final value) => value,
    // Already logged by the opener; the app still works, unsaved.
    Error() => null,
  };
  runApp(
    UnitsApp(
      dependencies: composeDependencies(
        stores: stores,
        clock: clock,
        supporterStore: InAppPurchaseSupporterStore(appId: appId),
      ),
    ),
  );
}
