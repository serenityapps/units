import 'dart:ui' show PlatformDispatcher;

/// Where the phone is set to (F13): a seam so tests can fake the region.
abstract interface class RegionSource {
  /// The device locale's region ("US", "BR"), or null when it has none.
  String? get region;

  /// The device locale as a BCP 47 tag ("en-US", "pt-BR").
  String get localeTag;
}

/// [RegionSource] over the platform's locale.
class PlatformRegionSource implements RegionSource {
  PlatformRegionSource([PlatformDispatcher? dispatcher])
    : _dispatcher = dispatcher ?? PlatformDispatcher.instance;

  final PlatformDispatcher _dispatcher;

  @override
  String? get region => _dispatcher.locale.countryCode;

  @override
  String get localeTag => _dispatcher.locale.toLanguageTag();
}
