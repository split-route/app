import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/state/automation.dart';
import 'package:splitroute/state/background.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/store/database.dart' show RulesCompanion, SubscriptionsCompanion;

import '../support/harness.dart';

const _title = 'Subscription running out';

void main() {
  Future<(Harness, FakeNative, ProviderContainer)> open(WidgetTester t, {bool background = false}) async {
    final native = FakeNative();
    final h = await t.runAsync(() => harness(native: native)) as Harness;
    // Nothing due, one of them nearly out of data and with two days left.
    await t.runAsync(() async {
      await h.db.update(h.db.subscriptions).write(SubscriptionsCompanion(updatedAt: Value(DateTime.now()), lastError: const Value(''), usedBytes: const Value(null), expiresAt: const Value(null)));
      await h.db.update(h.db.rules).write(RulesCompanion(fetchedAt: Value(DateTime.now()), checkedAt: Value(DateTime.now())));
      final id = (await h.db.select(h.db.subscriptions).get()).first.id;
      await (h.db.update(h.db.subscriptions)..where((s) => s.id.equals(id))).write(SubscriptionsCompanion(
          usedBytes: const Value(98000000000), totalBytes: const Value(100000000000), expiresAt: Value(DateTime.now().add(const Duration(days: 2, hours: 1)))));
    });
    t.view.physicalSize = const Size(950, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(() => t.view.resetPhysicalSize());
    addTearDown(() => t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides, if (background) backgroundProvider.overrideWith(() => BackgroundNotifier(true))], child: const SplitrouteApp()));
    await t.pump(const Duration(milliseconds: 400));
    final c = ProviderScope.containerOf(t.element(find.byType(Shell)));
    return (h, native, c);
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  }

  testWidgets('in the app: a dialog, once, with what is left', (t) async {
    final (_, native, c) = await open(t);
    await t.runAsync(() => c.read(automationProvider.notifier).tick());
    await t.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 5));
    expect(find.text(_title), findsOneWidget);
    expect(find.textContaining('2.00 GB of data left, 2 days left'), findsOneWidget);
    expect(native.notices, isEmpty);
    expect(native.backgroundUpdates, isTrue);
    expect(c.read(prefsProvider).get(D.subDue), greaterThan(DateTime.now().millisecondsSinceEpoch));
    await t.tap(find.text('Close'));
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(() => c.read(automationProvider.notifier).tick());
    await t.pump(const Duration(seconds: 1));
    expect(find.text(_title), findsNothing);
    await end(t);
  });

  testWidgets('with the app closed: a notification, the VPN stays off, and the app ends', (t) async {
    final (_, native, c) = await open(t, background: true);
    await t.runAsync(() => c.read(prefsProvider.notifier).set(K.alwaysOn, true));
    await t.runAsync(() => c.read(automationProvider.notifier).update());
    await t.pump(const Duration(seconds: 1));
    expect(native.notices.single.$1, _title);
    expect(native.backgroundEnds, 1);
    expect(c.read(prefsProvider).get(D.vpnOn), isFalse);
    expect(find.text(_title), findsNothing);
    await end(t);
  });
}
