import 'package:units/data/services/region_source.dart';

/// A fixed device region and locale (F13 tests).
class FakeRegionSource implements RegionSource {
  FakeRegionSource([this.region, String? localeTag])
    : localeTag = localeTag ?? (region == null ? 'en' : 'en-$region');

  @override
  final String? region;

  @override
  final String localeTag;
}
