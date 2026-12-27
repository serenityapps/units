import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:units/ui/converter/widgets/gap_when_shown.dart';

Widget _column(Widget child, {double gap = 8}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [GapWhenShown(key: const Key('gap'), gap: gap, child: child)],
  ),
);

void main() {
  testWidgets('an empty child takes no space, gap included', (tester) async {
    await tester.pumpWidget(_column(const SizedBox.shrink()));
    expect(tester.getSize(find.byKey(const Key('gap'))).height, 0);
  });

  testWidgets('a shown child gets the gap above it', (tester) async {
    const child = SizedBox(key: Key('child'), height: 20);
    await tester.pumpWidget(_column(child));
    expect(tester.getSize(find.byKey(const Key('gap'))).height, 28);
    expect(tester.getTopLeft(find.byKey(const Key('child'))).dy, 8);
    expect(tester.getSize(find.byKey(const Key('child'))).width, 800);

    await tester.pumpWidget(_column(child, gap: 4));
    expect(tester.getSize(find.byKey(const Key('gap'))).height, 24);
    await tester.pumpWidget(_column(child, gap: 4));
    expect(tester.getTopLeft(find.byKey(const Key('child'))).dy, 4);
  });
}
