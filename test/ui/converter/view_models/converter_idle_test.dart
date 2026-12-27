import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:units/ui/converter/view_models/converter_idle.dart';

void main() {
  late FakeClock clock;
  late ConverterIdle idle;
  late List<bool> heard;

  ConverterIdle make({Future<void> Function()? beforeIdle}) {
    final i = ConverterIdle(clock: clock, beforeIdle: beforeIdle);
    i.addListener(() => heard.add(i.value));
    return i;
  }

  setUp(() {
    clock = FakeClock();
    heard = [];
    idle = make();
  });

  tearDown(() => idle.dispose());

  test('idle once on screen and the result is 2 s old', () {
    expect(idle.value, isFalse);
    idle
      ..onScreen = true
      ..result = 'a';
    clock.elapse(const Duration(milliseconds: 1999));
    expect(idle.value, isFalse);
    clock.elapse(const Duration(milliseconds: 1));
    expect(idle.value, isTrue);
    expect(heard, [true]);
  });

  test('the same result again keeps the wait; a new one restarts it', () {
    idle
      ..onScreen = true
      ..result = 'a';
    clock.elapse(const Duration(seconds: 1));
    idle.result = 'a';
    clock.elapse(const Duration(seconds: 1));
    expect(idle.value, isTrue);
    idle.result = 'b';
    expect(idle.value, isFalse);
    clock.elapse(const Duration(seconds: 2));
    expect(idle.value, isTrue);
    idle.result = 'b';
    expect(idle.value, isTrue);
    expect(heard, [true, false, true]);
  });

  test('a focused field, the keyboard or another screen end it', () {
    idle
      ..onScreen = true
      ..result = 'a';
    clock.elapse(const Duration(seconds: 2));
    idle.fieldFocused = true;
    expect(idle.value, isFalse);
    idle
      ..fieldFocused = true
      ..fieldFocused = false;
    expect(idle.value, isTrue);
    idle.keyboardOpen = true;
    expect(idle.value, isFalse);
    idle
      ..keyboardOpen = true
      ..keyboardOpen = false;
    expect(idle.value, isTrue);
    idle.onScreen = false;
    expect(idle.value, isFalse);
    idle.onScreen = false;
    expect(heard, [true, false, true, false, true, false]);
  });

  test('beforeIdle runs first; an idle moment that ended meanwhile stays '
      'false', () async {
    final gate = Completer<void>();
    var calls = 0;
    idle.dispose();
    idle =
        make(
            beforeIdle: () {
              calls++;
              return gate.future;
            },
          )
          ..onScreen = true
          ..result = 'a';
    clock.elapse(const Duration(seconds: 2));
    expect(calls, 1);
    expect(idle.value, isFalse);
    idle.fieldFocused = true;
    gate.complete();
    await Future<void>.delayed(Duration.zero);
    expect(idle.value, isFalse);

    idle.fieldFocused = false;
    await Future<void>.delayed(Duration.zero);
    expect(calls, 2);
    expect(idle.value, isTrue);
  });

  test('nothing fires after dispose', () async {
    final gate = Completer<void>();
    final other = ConverterIdle(clock: clock, beforeIdle: () => gate.future)
      ..onScreen = true
      ..result = 'a';
    clock.elapse(const Duration(seconds: 2));
    other.dispose();
    gate.complete();
    await Future<void>.delayed(Duration.zero);
    expect(other.value, isFalse);

    ConverterIdle(clock: clock)
      ..result = 'a'
      ..dispose();
    expect(clock.pendingTimers, 0);
  });
}
