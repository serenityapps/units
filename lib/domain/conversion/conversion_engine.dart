import 'package:serenity_core/serenity_core.dart';

import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_converter.dart';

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

/// Zero in, or out of, a reciprocal unit: "0 L/100 km" has no km/L.
final class ZeroInReciprocal extends ConversionFailure {
  const ZeroInReciprocal();

  @override
  String toString() => 'ZeroInReciprocal';
}

/// Converts values between units of one category.
class ConversionEngine {
  const ConversionEngine();

  /// [value] in [from], expressed in [to].
  ///
  /// Returns [ZeroInReciprocal] when a reciprocal unit would divide by zero
  /// and [NonFiniteResult] when the answer is not a finite number.
  /// Throws [ArgumentError] when the units measure different quantities: the
  /// UI only offers units of one category, so that is a programming error.
  Result<double> convert(double value, Unit from, Unit to) {
    if (from.category != to.category) {
      throw ArgumentError(
        'Cannot convert ${from.category.name} to ${to.category.name}',
      );
    }
    if (from.id == to.id) {
      return value.isFinite
          ? Result.ok(value)
          : const Result.error(NonFiniteResult());
    }
    if (from.converter is Reciprocal && value == 0) {
      return const Result.error(ZeroInReciprocal());
    }
    final base = from.converter.toBase(value);
    if (to.converter is Reciprocal && base == 0) {
      return const Result.error(ZeroInReciprocal());
    }
    final result = to.converter.fromBase(base);
    if (!result.isFinite) return const Result.error(NonFiniteResult());
    return Result.ok(result);
  }
}
