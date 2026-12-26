import 'package:serenity_core/serenity_core.dart';

import 'package:units/domain/models/unit.dart';

/// Why a conversion has no answer to show.
sealed class ConversionFailure implements Exception {
  const ConversionFailure();
}

/// The result overflowed (or the input was not finite).
final class NonFiniteResult extends ConversionFailure {
  const NonFiniteResult();

  @override
  String toString() => 'NonFiniteResult';
}

/// Converts values between units of one category.
class ConversionEngine {
  const ConversionEngine();

  /// [value] in [from], expressed in [to].
  ///
  /// Returns [NonFiniteResult] when the answer is not a finite number.
  /// Throws [ArgumentError] when the units measure different quantities: the
  /// UI only offers units of one category, so that is a programming error.
  Result<double> convert(double value, Unit from, Unit to) {
    if (from.category != to.category) {
      throw ArgumentError(
        'Cannot convert ${from.category.name} to ${to.category.name}',
      );
    }
    final result = from.id == to.id
        ? value
        : to.converter.fromBase(from.converter.toBase(value));
    if (!result.isFinite) return const Result.error(NonFiniteResult());
    return Result.ok(result);
  }
}
