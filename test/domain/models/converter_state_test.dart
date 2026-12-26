import 'package:flutter_test/flutter_test.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/converter_state.dart';
import 'package:units/domain/models/unit.dart';

void main() {
  const s = ConverterState(
    category: UnitCategory.length,
    from: UnitId('metre'),
    to: UnitId('foot'),
    text: '1,5',
  );

  test('equal by every field', () {
    expect(s, s.copyWith());
    expect(s.hashCode, s.copyWith().hashCode);
    expect(s, isNot(s.copyWith(category: UnitCategory.mass)));
    expect(s, isNot(s.copyWith(from: const UnitId('inch'))));
    expect(s, isNot(s.copyWith(to: const UnitId('inch'))));
    expect(s, isNot(s.copyWith(text: '2')));
  });

  test('toString names the pair, not the typed value', () {
    expect(s.toString(), 'ConverterState(length, metre → foot)');
  });
}
