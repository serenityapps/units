import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_text/serenity_text.dart';

/// Stores a [DigitPrecision] as `"auto"` or `"fixed:2"` (units.md §8.3).
final class PrecisionCodec implements PrefCodec<DigitPrecision> {
  const PrecisionCodec();

  static final _fixed = RegExp(r'^fixed:(\d{1,2})$');

  /// The string stored for [p].
  static String encode(DigitPrecision p) =>
      p.isAuto ? 'auto' : 'fixed:${p.decimals}';

  @override
  Result<DigitPrecision> decode(Object stored) {
    if (stored == 'auto') return const Result.ok(DigitPrecision.auto());
    if (stored is String) {
      final decimals = int.tryParse(_fixed.firstMatch(stored)?[1] ?? '');
      if (decimals != null && decimals <= 20) {
        return Result.ok(DigitPrecision.fixed(decimals));
      }
    }
    return const Result.error(FormatException('Not a precision'));
  }

  @override
  Future<Result<void>> write(
    KeyValueStore store,
    String key,
    DigitPrecision value,
  ) => store.setString(key, encode(value));
}
