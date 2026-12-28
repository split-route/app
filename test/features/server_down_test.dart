import 'package:drift/drift.dart' show Value;
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/domain/snapshot_builder.dart' show autoMembers, autoMinServers;
import 'package:splitroute/features/home/home_widgets.dart' show HomeAlert;
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/notices.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/store/database.dart' show ServersCompanion;
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/harness.dart';

const _title = "Server isn't working";

class _App {
  _App(this.t, this.h, this.native);
  final WidgetTester t;
  final Harness h;
  final FakeNative native;
  late final ProviderContainer c = ProviderScope.containerOf(t.element(find.byType(Shell)));
  var _at = 0;

  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
  }

  /// The service's next measurement of [id].
  Future<void> measured(String id, {int ping = 0, bool down = false}) async {
    h.service.measured = pb.LatencyStatus(tunnel: id, sent: 3, pingMs: ping, down: down, atMs: Int64(++_at));
    await settle();
  }
}

/// The app, connected through a server whose group has Auto ([auto]) or not.
Future<(_App, String)> _connected(WidgetTester t, {required bool auto}) async {
  final native = FakeNative();
  final h = await t.runAsync(() => harness(native: native)) as Harness;
  final rows = await t.runAsync(() => h.db.select(h.db.servers).get());
  if (!auto) {
    // The first server alone, in no group: no Auto for it.
    final sub = rows!.firstWhere((r) => r.subscriptionId != null).subscriptionId;
    await t.runAsync(() async {
      for (final r in rows) {
        await (h.db.update(h.db.servers)..where((x) => x.id.equals(r.id))).write(ServersCompanion(subscriptionId: Value(r.id == rows.first.id ? null : sub)));
      }
    });
  }
  final id = auto ? rows!.firstWhere((r) => autoMembers(rows, r.subscriptionId).length >= autoMinServers).id : rows!.first.id;
  t.view.physicalSize = const Size(950, 640);
  t.view.devicePixelRatio = 1;
  addTearDown(() => t.view.resetPhysicalSize());
  addTearDown(() => t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
  await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
  await t.pump(const Duration(milliseconds: 400));
  final app = _App(t, h, native);
  await app.c.read(prefsProvider.notifier).set(D.selectedServer, id);
  app.c.read(connectionProvider.notifier).toggle();
  await app.settle();
  expect(app.c.read(connectionProvider).phase, Phase.on);
  return (app, id);
}

Future<void> _end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(minutes: 1));
}

void main() {
  final box = find.byType(HomeAlert);

  testWidgets('in the app, turned off: a box on Home and no dialog, gone when the server answers, and back at once when it stops again', (t) async {
    final (app, id) = await _connected(t, auto: true);
    await app.c.read(prefsProvider.notifier).set(K.serverDownNotice, false);
    await app.measured(id); // no answer, but the service does not blame the server (the network is down)
    expect(box, findsNothing);
    await app.measured(id, down: true);
    expect(box, findsOneWidget);
    expect(find.text(_title), findsNothing, reason: 'no dialog');
    expect(app.native.notices, isEmpty);
    await app.measured(id, ping: 80);
    expect(box, findsNothing);
    await app.measured(id, down: true);
    expect(box, findsOneWidget);
    await _end(t);
  });

  testWidgets('in the app: a dialog too, once, which opens the page that says why', (t) async {
    final (app, id) = await _connected(t, auto: true);
    await app.measured(id, down: true);
    expect(find.text(_title), findsOneWidget);
    expect(app.native.notices, isEmpty);
    await t.tap(find.text('Details'));
    await app.settle();
    expect(app.c.read(navProvider).page, Destination.diagnosis);
    await app.measured(id, ping: 80);
    await app.measured(id, down: true);
    expect(find.text(_title), findsNothing, reason: 'told a moment ago');
    await _end(t);
  });

  testWidgets('the button turns Auto on for the group of the server, and the box goes', (t) async {
    final (app, id) = await _connected(t, auto: true);
    await app.c.read(prefsProvider.notifier).set(K.serverDownNotice, false);
    await app.measured(id, down: true);
    await t.tap(find.text('Switch to Auto'));
    await app.settle();
    final group = app.c.read(serverRowsProvider).value!.firstWhere((r) => r.id == id).subscriptionId;
    expect(app.c.read(prefsProvider).get(D.autoGroup), group ?? '-');
    await app.measured(id, down: true);
    expect(box, findsNothing, reason: 'Auto looks after itself');
    await _end(t);
  });

  testWidgets('a group with no Auto: only the way to the servers', (t) async {
    final (app, id) = await _connected(t, auto: false);
    await app.c.read(prefsProvider.notifier).set(K.serverDownNotice, false);
    await app.measured(id, down: true);
    expect(box, findsOneWidget);
    expect(find.text('Switch to Auto'), findsNothing);
    await t.tap(find.descendant(of: box, matching: find.text('Go to Servers')));
    await app.settle();
    expect(app.c.read(navProvider).page, Destination.servers);
    await _end(t);
  });

  testWidgets('not in the app: no notification when it was turned off', (t) async {
    final (app, id) = await _connected(t, auto: true);
    await app.c.read(prefsProvider.notifier).set(K.serverDownNotice, false);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await app.measured(id, down: true);
    expect(app.native.notices, isEmpty);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await app.settle();
    expect(box, findsOneWidget);
    await _end(t);
  });

  testWidgets('not in the app: one notification with its page, taken back when the app is opened', (t) async {
    final (app, id) = await _connected(t, auto: true);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await app.measured(id, down: true);
    await app.measured(id, down: true);
    expect(app.native.notices.single.$1, _title);
    expect(app.native.notices.single.$2, contains('stopped answering'));
    expect(app.native.noticeLinks, ['splitroute://open?page=why']);
    expect(app.native.cancelled, isEmpty);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await app.settle();
    expect(app.native.cancelled, [Notice.serverDown.id]);
    expect(box, findsOneWidget);
    await _end(t);
  });

  testWidgets('it answered again before the return: the notification is taken back', (t) async {
    final (app, id) = await _connected(t, auto: true);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await app.measured(id, down: true);
    await app.measured(id, ping: 70);
    expect(app.native.cancelled, [Notice.serverDown.id]);
    await app.measured(id, down: true);
    expect(app.native.notices, hasLength(1), reason: 'told a moment ago');
    await app.measured(id, ping: 70);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await app.settle();
    expect(box, findsNothing);
    await _end(t);
  });
}
