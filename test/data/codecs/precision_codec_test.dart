import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_core/testing.dart';
import 'package:serenity_text/serenity_text.dart';
import 'package:units/data/codecs/precision_codec.dart';

void main() {
  const codec = PrecisionCodec();

  test('auto and fixed round-trip as "auto" and "fixed:N"', () async {
    final store = MemoryKeyValueStore();
    for (final (p, raw) in const [
      (DigitPrecision.auto(), 'auto'),
      (DigitPrecision.fixed(0), 'fixed:0'),
      (DigitPrecision.fixed(2), 'fixed:2'),
      (DigitPrecision.fixed(20), 'fixed:20'),
    ]) {
      expect(await codec.write(store, 'k', p), isA<Ok<void>>());
      expect(store.values['k'], raw);
      expect((codec.decode(raw) as Ok<DigitPrecision>).value, p);
    }
  });

  test('anything else is a FormatException', () {
    for (final raw in <Object>[
      'fixed:',
      'fixed:21',
      'fixed:-1',
      'fixed:2.5',
      'Auto',
      'fixed:123',
      2,
      true,
    ]) {
      final r = codec.decode(raw);
      expect(r, isA<Error<DigitPrecision>>(), reason: '$raw');
      expect((r as Error<DigitPrecision>).error, isA<FormatException>());
    }
  });
}
