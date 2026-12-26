import 'package:flutter/widgets.dart';
import 'package:serenity_core/serenity_core.dart';

import 'package:units/app.dart';
import 'package:units/data/repositories/unit_catalog_repository.dart';
import 'package:units/domain/conversion/conversion_engine.dart';

/// Composition root: builds the dependencies and starts the app.
void main() {
  installErrorHandlers();
  runApp(
    UnitsApp(
      dependencies: AppDependencies(
        catalog: ConstUnitCatalogRepository(),
        engine: const ConversionEngine(),
      ),
    ),
  );
}
