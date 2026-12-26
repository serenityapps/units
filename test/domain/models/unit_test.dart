import 'package:flutter_test/flutter_test.dart';
import 'package:units/domain/models/category.dart';
import 'package:units/domain/models/unit.dart';
import 'package:units/domain/models/unit_converter.dart';

void main() {
  const a = Unit(UnitId('metre'), 'm', UnitCategory.length, Affine(1));

  test('equal by every field', () {
    const same = Unit(UnitId('metre'), 'm', UnitCategory.length, Affine(1));
    expect(a, same);
    expect(a.hashCode, same.hashCode);
    for (final other in const [
      Unit(UnitId('meter'), 'm', UnitCategory.length, Affine(1)),
      Unit(UnitId('metre'), 'M', UnitCategory.length, Affine(1)),
      Unit(UnitId('metre'), 'm', UnitCategory.area, Affine(1)),
      Unit(UnitId('metre'), 'm', UnitCategory.length, Affine(2)),
    ]) {
      expect(a, isNot(other));
    }
  });

  test('toString names the id', () {
    expect(a.toString(), 'Unit(metre)');
  });
}
