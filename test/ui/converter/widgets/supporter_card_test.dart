import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serenity_core/serenity_core.dart';
import 'package:serenity_test/serenity_test.dart';
import 'package:serenity_ui/serenity_ui.dart';
import 'package:units/app.dart';

import '../../../../testing/converter_helpers.dart';

/// F15 with a fake clock and store: the platform's rules seen through
/// units' idle hook (no field focused, keyboard closed, converter on top,
/// result unchanged for 2 s) and slot (below the result).
void main() {
  late FakeSupporterStore store;
  late FakeClock clock;
  late AppDependencies deps;

  ComposeApp compose(WidgetTester tester) => (launch) {
    if (launch.number > 1) {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
    }
    return app(
      deps = composeDependencies(
        stores: launch.stores,
        clock: launch.clock,
        clipboard: FakeClipboardService(),
        supporterStore: store,
      ),
    );
  };

  final card = find.byType(SupportCard);

  /// Lets the idle hook settle (post-frame state, the 2 s wait, the usage
  /// checkpoint write, the slot's rebuild), then lets [wait] pass in all.
  /// Time is moved in two steps because a checkpoint, like the real one,
  /// restarts its timing only after its write.
  Future<void> settle(
    WidgetTester tester, [
    Duration wait = const Duration(seconds: 2),
  ]) async {
    const idleAfter = Duration(seconds: 2);
    await tester.pumpAndSettle();
    clock.elapse(wait < idleAfter ? wait : idleAfter);
    await tester.pumpAndSettle();
    if (wait > idleAfter) {
      clock.elapse(wait - idleAfter);
      await tester.pumpAndSettle();
    }
  }

  /// Launch 1 on install day, launch 2 a day later, launch 3 the same day:
  /// 11 minutes in all. Returns at the start of launch 3.
  Future<void> reachThirdSession(WidgetTester tester) async {
    clock = (await launchApp(tester, compose(tester))).clock;
    await tester.pumpAndSettle();
    await settle(tester, const Duration(minutes: 6));
    expect(card, findsNothing, reason: 'install day, 1st session');
    await relaunch(tester, advance: const Duration(days: 1));
    await settle(tester, const Duration(minutes: 5));
    expect(card, findsNothing, reason: '2nd session');
    await relaunch(tester);
    await tester.pumpAndSettle();
    expect(deps.supportPolicy.usage, const Duration(minutes: 11));
    expect(deps.supportPolicy.sessions, 3);
    expect(deps.supportPolicy.days, 2);
  }

  setUp(() => store = FakeSupporterStore());

  testWidgets('shows on the 3rd session, 2nd day, 10+ min, once idle; '
      'below the result, with the price and "once"', (tester) async {
    await reachThirdSession(tester);
    expect(card, findsNothing, reason: 'result changed under 2 s ago');
    clock.elapse(const Duration(milliseconds: 1999));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    await settle(tester, const Duration(milliseconds: 1));
    expect(card, findsOneWidget);
    expect(find.text('Support this app'), findsOneWidget);
    expect(find.text('Support · US\$ 2.99 once'), findsOneWidget);
    expect(find.text('Rate on Google Play'), findsOneWidget);
    expect(find.text('No thanks'), findsOneWidget);
    expect(
      tester.getTopLeft(card).dy,
      greaterThan(tester.getBottomLeft(find.byType(BigReadout)).dy),
    );
    await expectAccessible(tester);

    await tester.ensureVisible(find.text('No thanks'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No thanks'));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
  });

  testWidgets('never while the value field has focus', (tester) async {
    await reachThirdSession(tester);
    await tester.showKeyboard(valueField);
    await settle(tester, const Duration(minutes: 1));
    expect(card, findsNothing);
    FocusManager.instance.primaryFocus!.unfocus();
    await settle(tester);
    expect(card, findsOneWidget);
  });

  testWidgets('never while another screen is on top', (tester) async {
    await reachThirdSession(tester);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await settle(tester, const Duration(minutes: 1));
    expect(find.byType(SupportCard, skipOffstage: false), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(card, findsOneWidget, reason: 'the result is over 2 s old');

    await input(tester, '7');
    await tester.pumpAndSettle();
    expect(card, findsOneWidget, reason: 'once shown, it stays this visit');
  });

  testWidgets('ignored in one session = No thanks: never again', (
    tester,
  ) async {
    await reachThirdSession(tester);
    await settle(tester);
    expect(card, findsOneWidget);
    await relaunch(tester, advance: const Duration(days: 3));
    await settle(tester, const Duration(minutes: 30));
    expect(card, findsNothing);
  });

  testWidgets('never to a supporter', (tester) async {
    await reachThirdSession(tester);
    store.emit(PurchaseUpdate.restored);
    await settle(tester);
    expect(card, findsNothing);
  });

  testWidgets('waits while the store has no price', (tester) async {
    store.product = null;
    await reachThirdSession(tester);
    await settle(tester);
    expect(card, findsNothing);
  });

  testWidgets('Support buys through the store and closes the card', (
    tester,
  ) async {
    await reachThirdSession(tester);
    await settle(tester);
    await tester.ensureVisible(find.text('Support · US\$ 2.99 once'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Support · US\$ 2.99 once'));
    await tester.pumpAndSettle();
    expect(store.calls, contains('buy'));
    expect(card, findsNothing);
  });

  testWidgets('not before 10 minutes of use in all', (tester) async {
    clock = (await launchApp(tester, compose(tester))).clock;
    await settle(tester, const Duration(minutes: 4));
    await relaunch(tester, advance: const Duration(days: 1));
    await settle(tester, const Duration(minutes: 4));
    await relaunch(tester);
    await settle(tester, const Duration(minutes: 1));
    expect(deps.supportPolicy.sessions, 3);
    expect(card, findsNothing);
    clock.elapse(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(card, findsNothing, reason: 'time is counted at idle moments');
    await input(tester, '3');
    FocusManager.instance.primaryFocus!.unfocus();
    await settle(tester);
    expect(
      find.byType(SupportCard, skipOffstage: false),
      findsOneWidget,
      reason: 'the next idle moment counts 11 minutes',
    );
  });

  testWidgets('iOS: no Rate button on the card', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await reachThirdSession(tester);
    await settle(tester);
    expect(card, findsOneWidget);
    expect(find.text('Rate on Google Play'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });
}
