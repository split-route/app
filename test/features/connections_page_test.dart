import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart' show SprEmptyState, SprRoundButton;
import 'package:splitroute/core/widgets/controls.dart' show SprSearchField;
import 'package:splitroute/features/connections/connections_page.dart';
import 'package:splitroute/link/daemon_link.dart' show connectionsApiRev;
import 'package:splitroute/models/models.dart' show RuleAction;
import 'package:splitroute/native/installed_apps.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/connections.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/harness.dart';

const _start = 1700000000000;

pb.Connection _conn(String id, {String host = '', String address = '', int port = 443, String app = '', String list = '', bool direct = false, int down = 0, int up = 0, int age = 0, int closed = 0}) => pb.Connection(
  id: id, host: host, address: address, port: port, network: 'tcp', protocol: 'tls', app: app,
  rule: list.isEmpty ? 'default' : 'list', list: list, direct: direct, tunnel: direct ? '' : 's1',
  down: Int64(down), up: Int64(up), startedMs: Int64(_start - age), closedMs: Int64(closed),
);

pb.ConnectionsResponse _answer(int second, List<pb.Connection> cs, {bool running = true, List<pb.BlockedRequest> blocked = const []}) =>
    pb.ConnectionsResponse(running: running, nowMs: Int64(_start + second * 1000), connections: cs, blocked: blocked);

pb.BlockedRequest _refused(String id, {String host = '', String address = '203.0.113.7', String rule = 'list', String list = '', int count = 1, int last = 0}) =>
    pb.BlockedRequest(id: id, network: 'tcp', host: host, address: address, port: 443, rule: rule, list: list, count: Int64(count), firstMs: Int64(_start), lastMs: Int64(_start + last));

Future<void> _shot(WidgetTester t, String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

void main() {
  setUpAll(() async => (FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())))).load());

  test('a program is named after its application', () {
    for (final (path, want) in [
      ('/Applications/Google Chrome.app/Contents/Frameworks/X.framework/Helpers/Google Chrome Helper.app/Contents/MacOS/Google Chrome Helper', 'Google Chrome'),
      ('/usr/bin/curl', 'curl'),
      ('org.example.app', 'org.example.app'),
      (r'C:\Program Files\Mozilla Firefox\firefox.exe', 'firefox'),
    ]) {
      expect(programName(path), want);
    }
  });

  testWidgets('a new row opens, one that ends closes, and an amount glides to its new value', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en'}, seeded: false)) as Harness;
    h.service.apiRev = connectionsApiRev;
    t.view.physicalSize = const Size(1100, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> pumps(int n, [int ms = 50]) async {
      for (var i = 0; i < n; i++) {
        await t.pump(Duration(milliseconds: ms));
      }
    }

    h.service.live = _answer(0, [_conn('1', host: 'one.example', down: 1000000), _conn('2', host: 'two.example', age: 5)]);
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
    await pumps(10, 100);
    ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.connections);
    await pumps(10, 100);
    double height(String host) => t.getSize(find.ancestor(of: find.text(host), matching: find.byType(SizeTransition)).first).height;
    final full = height('two.example');

    // Until the next answer is drawn (its poll is up to a second away), then in the middle of the motion.
    h.service.live = _answer(1, [_conn('3', host: 'three.example', age: -5), _conn('1', host: 'one.example', down: 1000000)]);
    for (var i = 0; i < 40 && find.text('three.example').evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await pumps(2);
    expect(height('three.example'), inExclusiveRange(0, full));
    expect(height('two.example'), inExclusiveRange(0, full), reason: 'still there, closing');
    await pumps(8);
    expect(height('three.example'), full);
    expect(find.text('two.example'), findsNothing);

    // The amount carried, once the transfer rests: not at the new value at once, and there in the end.
    String amount() => t.widgetList<Text>(find.textContaining('↓')).map((x) => x.data!).firstWhere((s) => s.contains('MB'), orElse: () => '');
    expect(amount(), startsWith('↓ 1.00 MB'));
    final seen = <String>{};
    h.service.live = _answer(1000000, [_conn('3', host: 'three.example', age: -5), _conn('1', host: 'one.example', down: 1500000)]);
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 50));
      seen.add(amount());
    }
    expect(amount(), startsWith('↓ 1.50 MB'));
    expect(seen.length, greaterThan(2), reason: 'values in between: $seen');
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  testWidgets('each row says how long it lasted, and the longest can come first', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en'}, seeded: false)) as Harness;
    h.service.apiRev = connectionsApiRev;
    t.view.physicalSize = const Size(393, 852);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle([int n = 8]) async {
      for (var i = 0; i < n; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    final open = [_conn('1', host: 'new.example', age: 45000, app: 'com.google.android.gms', down: 1950, up: 2270), _conn('2', host: 'old.example', age: 3 * 3600000)];
    // It closed 10 minutes ago after 2 minutes: what counts is how long it lasted.
    final ended = _conn('3', host: 'ended.example', age: 12 * 60000, closed: _start - 10 * 60000);
    h.service.live = _answer(0, [...open, ended], blocked: [_refused('b', host: 'ads.example')]);
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
    await settle();
    ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.connections);
    await settle();
    expect(find.text('45s'), findsOneWidget);
    expect(find.text('3h'), findsOneWidget);
    double top(String host) => t.getTopLeft(find.text(host)).dy;
    expect(top('new.example'), lessThan(top('old.example')));
    final height = top('old.example') - top('new.example');
    await _shot(t, 'connections_duration');

    h.service.live = _answer(20, open);
    await settle(15);
    expect(find.text('1m'), findsOneWidget, reason: '65 seconds by the clock of the service');

    expect(t.getCenter(find.byTooltip('Newest')).dy, t.getCenter(find.byType(SprSearchField)).dy, reason: 'beside the search');
    await t.tap(find.byTooltip('Newest'));
    await settle();
    await t.tap(find.text('Longest'));
    await settle();
    expect(top('old.example'), lessThan(top('new.example')));

    await t.tap(find.text('Closed (1)'));
    await settle();
    expect(find.text('2m'), findsOneWidget);
    await t.tap(find.text('Blocked (1)'));
    await settle();
    expect(find.textContaining(RegExp(r'^\d+[smhd]$')), findsNothing);
    expect(height, closeTo(t.getSize(find.byType(SizeTransition).first).height, 0.5), reason: 'a row with a duration is as tall as one without');
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  for (final size in const [Size(393, 852), Size(950, 700)]) {
    testWidgets('Statistics has no button for it, More has the card: ${size.width.toInt()}', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en'}, seeded: false)) as Harness;
      h.service.apiRev = connectionsApiRev;
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
      await settle();
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      c.read(navProvider.notifier).go(Destination.statistics);
      await settle();
      expect(find.byTooltip('Statistics options'), findsOneWidget);
      expect(find.byTooltip('Live connections'), findsNothing);
      c.read(navProvider.notifier).go(Destination.more);
      await settle();
      expect(find.text('Live connections'), findsWidgets);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    });
  }

  for (final locale in ['en', 'fa']) {
    testWidgets('a phone swipes between the lists, and each keeps its place: $locale', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': locale}, seeded: false)) as Harness;
      h.service.apiRev = connectionsApiRev;
      t.view.physicalSize = const Size(393, 852);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final onError = FlutterError.onError;
      FlutterError.onError = (d) => '${d.exception}'.startsWith("Warning: This application's locale") ? null : onError!(d);
      addTearDown(() => FlutterError.onError = onError);
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      h.service.live = _answer(0, [
        for (var i = 0; i < 400; i++) _conn('o$i', host: 'open$i.example', age: i),
        for (var i = 0; i < 400; i++) _conn('c$i', host: 'closed$i.example', closed: _start - i),
      ], blocked: [_refused('b1', host: 'ads.example')]);
      await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
      await settle();
      ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.connections);
      await settle();
      // To the next list: the finger moves left, or right in a right-to-left layout.
      final next = locale == 'en' ? -1.0 : 1.0;
      Future<void> swipe(double way) async {
        await t.dragFrom(const Offset(196, 500), Offset(way * 200, 0));
        await settle();
      }

      // Shown whole, or gone: never left halfway.
      final outer = t.widget<NestedScrollView>(find.byType(NestedScrollView)).controller!;
      bool bar() {
        expect(outer.offset, anyOf(0, 106));
        return outer.offset == 0;
      }

      expect(bar(), isTrue);
      await t.tap(find.byType(SprSearchField));
      await settle();
      await t.drag(find.text('open3.example'), const Offset(0, -900));
      await settle();
      expect(bar(), isFalse, reason: 'scrolled down');
      expect(t.testTextInput.isVisible, isFalse, reason: 'nobody types in a hidden search');
      expect(find.byType(SprSearchField).hitTestable(), findsNothing);
      if (locale == 'en') await _shot(t, 'connections_scrolled');
      await t.dragFrom(const Offset(196, 400), const Offset(0, 60));
      await settle();
      expect(bar(), isTrue, reason: 'scrolled up, far from the start');
      if (locale == 'en') await _shot(t, 'connections_scrolled_up');
      await t.dragFrom(const Offset(196, 500), const Offset(0, -120));
      await settle();
      expect(bar(), isFalse);
      final row = t.widgetList<Text>(find.textContaining('open')).map((x) => x.data!).firstWhere((x) => x.startsWith('open'));
      double place() => Scrollable.of(t.element(find.textContaining(RegExp(r'^open\d+\.example')).first)).position.pixels;
      final at = place();

      // Halfway: both lists are there, and only the rows in view of either are built.
      final g = await t.startGesture(const Offset(196, 500));
      for (var i = 0; i < 6; i++) {
        await g.moveBy(Offset(next * 20, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(find.text('closed0.example'), findsOneWidget);
      expect(find.byType(SizeTransition).evaluate().length, lessThan(80));
      // Not far enough: it springs back.
      await t.pump(const Duration(milliseconds: 300));
      await g.moveBy(Offset(-next * 60, 0));
      await t.pump(const Duration(milliseconds: 300));
      await g.up();
      await settle();
      expect(find.text('closed0.example'), findsNothing);
      expect(place(), at);

      await swipe(next);
      expect(find.text('closed0.example'), findsOneWidget, reason: 'its own place, the top');
      expect(bar(), isTrue, reason: 'the tab changed');
      expect(find.text(row), findsNothing);
      await swipe(next);
      expect(find.text('ads.example'), findsOneWidget);
      await swipe(next); // the last one: nothing beyond
      expect(find.text('ads.example'), findsOneWidget);
      await swipe(-next);
      await swipe(-next);
      expect(place(), at, reason: 'where it was left');

      // The rows end while the bar is hidden: it is back, as nothing is left to scroll.
      await t.dragFrom(const Offset(196, 500), const Offset(0, -120));
      await settle();
      expect(bar(), isFalse);
      h.service.live = _answer(3, [_conn('o1', host: 'open1.example')]);
      for (var i = 0; i < 4; i++) {
        await settle();
      }
      expect(bar(), isTrue);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    });
  }

  test('the application a program is part of is its outermost bundle', () {
    expect(bundleOf('/Applications/Google Chrome.app/Contents/Helpers/Google Chrome Helper.app/Contents/MacOS/x'), '/Applications/Google Chrome.app');
    expect(bundleOf('/usr/bin/curl'), isNull);
  });

  testWidgets('a rule made from a connection is filled in, and goes ahead of the rule that decided', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en'}, seeded: false)) as Harness;
    h.service.apiRev = connectionsApiRev;
    t.view.physicalSize = const Size(1100, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    h.service.live = _answer(0, [
      _conn('1', host: 'www.example.com', app: '/Applications/Bank.app/Contents/MacOS/Bank', list: 'Bypass LAN', direct: true),
      _conn('2', address: '203.0.113.9', age: 1),
    ]);
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
    await settle();
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    c.read(navProvider.notifier).go(Destination.connections);
    await settle();
    List<String> names() => [for (final r in c.read(rulesProvider).rules) r.name];

    Future<void> create(String row, {String? choose}) async {
      await t.tap(find.text(row));
      await settle();
      await t.tap(find.byIcon(LucideIcons.listPlus));
      await settle();
      if (choose != null) {
        await t.tap(find.text(choose).last);
        await settle();
      }
      await t.tap(find.text('Create manually'));
      await settle();
    }

    Future<void> add() async {
      await t.tap(find.text('Add').last);
      await settle();
      await t.tap(find.text('Close').last); // the details, still open under it
      await settle();
    }

    await create('www.example.com', choose: 'example.com');
    expect(find.textContaining('above “Bypass LAN”'), findsOneWidget);
    await _shot(t, 'connections_rule');
    await add();
    final rules = c.read(rulesProvider).rules;
    final i = names().indexOf('example.com');
    expect(names()[i + 1], 'Bypass LAN');
    expect(rules[i].action, RuleAction.tunnel, reason: 'the other route than the direct one it took');
    expect((await c.read(rulesProvider.notifier).builderOf(rules[i].id))!.$1, {'domain_suffix': ['example.com']});

    await create('www.example.com', choose: 'Bank');
    await add();
    expect((await c.read(rulesProvider.notifier).builderOf(c.read(rulesProvider).rules.firstWhere((r) => r.name == 'Bank').id))!.$1, {'applications': ['/Applications/Bank.app']});

    // The default route decided: the rule goes last. Only the address is known, so nothing is asked.
    await create('203.0.113.9');
    expect(find.textContaining('right above'), findsNothing);
    await add();
    expect(names().last, '203.0.113.9');
    expect(c.read(rulesProvider).rules.last.action, RuleAction.direct);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  test('speeds come from two answers; a connection whose engine went away is closed; paused, nothing is asked', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final h = await harness();
    h.service.apiRev = connectionsApiRev;
    final c = ProviderContainer(overrides: [...h.overrides]);
    addTearDown(c.dispose);
    ConnectionsState state() => c.read(connectionsProvider);
    Future<void> next(pb.ConnectionsResponse r) async {
      h.service.live = r;
      final asked = h.service.connectionsAsked;
      while (h.service.connectionsAsked == asked) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    h.service.live = _answer(0, [_conn('a', host: 'a.example', down: 1000), _conn('old', closed: _start - 5)]);
    c.listen(connectionsProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((state().open.single.down, state().closed.single.info.id), (0, 'old'), reason: 'one answer has no speed');

    await next(_answer(2, [_conn('a', host: 'a.example', down: 5000), _conn('b', host: 'b.example', down: 900, age: -1000)]));
    expect([for (final x in state().open) (x.info.id, x.down)], [('b', 0), ('a', 2000)], reason: 'newest first');

    await next(_answer(3, const [], running: false));
    expect(state().open, isEmpty);
    expect({for (final x in state().closed) x.info.id}, {'a', 'b', 'old'});
    expect(state().running, isFalse);

    c.read(connectionsProvider.notifier).togglePause();
    final asked = h.service.connectionsAsked;
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(h.service.connectionsAsked, asked);
    expect(state().closed, hasLength(3), reason: 'what was listed stays');
  });

  for (final (size, theme) in [(const Size(950, 760), 'light'), (const Size(393, 852), 'dark')]) {
    testWidgets('blocked requests have their own tab, and a rule can let one through: ${size.width.toInt()}', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en', 'theme': theme}, seeded: false)) as Harness;
      h.service.apiRev = connectionsApiRev;
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      Future<void> settle([int n = 8]) async {
        for (var i = 0; i < n; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      final open = [_conn('1', host: 'www.example.com')];
      h.service.live = _answer(0, open, blocked: [
        _refused('b1', host: 'ads.example.com', list: 'Bypass LAN', count: 48, last: 5000),
        _refused('b2', address: '2001:db8::7', rule: 'ipv6', count: 900, last: 1000),
        _refused('b3', address: '192.0.2.4', rule: 'default', last: 3000),
      ]);
      await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
      await settle();
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      c.read(navProvider.notifier).go(Destination.more);
      await settle();
      await t.ensureVisible(find.text('Live connections'));
      await settle();
      await t.tap(find.text('Live connections'));
      await settle();
      expect(find.text('ads.example.com'), findsNothing);
      await t.tap(find.text('Blocked (3)'));
      await settle();
      expect(find.text('www.example.com'), findsNothing);
      double top(String text) => t.getTopLeft(find.text(text)).dy;
      expect(top('ads.example.com'), lessThan(top('192.0.2.4')));
      expect(top('192.0.2.4'), lessThan(top('2001:db8::7')), reason: 'the last tried is first');
      expect(find.textContaining('48× · '), findsOneWidget);
      expect(find.textContaining('Block IPv6'), findsOneWidget, reason: 'the setting that blocks it');
      await _shot(t, 'connections_blocked_${size.width.toInt()}');

      // Made again: the same row, counted up and on top. An answer has only what is new.
      h.service.live = _answer(9, open, blocked: [_refused('b3', address: '192.0.2.4', rule: 'default', count: 2, last: 9000)]);
      await settle(20);
      expect(find.text('Blocked (3)'), findsOneWidget);
      expect(find.textContaining('2× · '), findsOneWidget);
      expect(top('192.0.2.4'), lessThan(top('ads.example.com')));

      // No rule comes before the setting that blocks IPv6, so none is offered.
      await t.tap(find.text('2001:db8::7'));
      await settle();
      expect(find.byIcon(LucideIcons.listPlus), findsNothing);
      expect(find.text('Terminate'), findsNothing);
      await t.tap(find.text('Close').last);
      await settle();

      await t.tap(find.text('ads.example.com'));
      await settle();
      expect(find.text('Attempts'), findsOneWidget);
      await _shot(t, 'connections_blocked_details_${size.width.toInt()}');
      await t.tap(find.byIcon(LucideIcons.listPlus));
      await settle();
      expect(find.text('Only this address'), findsOneWidget);
      expect(find.text('This address and all its subdomains'), findsOneWidget);
      await _shot(t, 'connections_add_to_rule_${size.width.toInt()}');
      await t.tap(find.text('Create manually'));
      await settle();
      await t.tap(find.text('Add').last);
      await settle();
      final rules = c.read(rulesProvider).rules;
      final i = rules.indexWhere((r) => r.name == 'ads.example.com');
      expect(rules[i].action, RuleAction.tunnel);
      expect(rules[i + 1].name, 'Bypass LAN', reason: 'ahead of the rule that blocked it');
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    });
  }

  testWidgets('a ping says that it is one, and why no app is named; another connection with no app says nothing of it', (t) async {
    final h = await t.runAsync(harness) as Harness;
    h.service.apiRev = connectionsApiRev;
    h.service.live = _answer(0, [
      _conn('1', address: '203.0.113.7', port: 0)
        ..network = 'icmp'
        ..protocol = '',
      _conn('2', host: 'www.example.com'),
    ]);
    t.view.physicalSize = const Size(950, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await t.pump(const Duration(seconds: 1));
    ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.connections);
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    expect(find.text('Ping · Default route'), findsOneWidget);
    expect(find.text('Default route'), findsOneWidget);
    await t.tap(find.text('203.0.113.7'));
    await settle();
    expect(find.text('ICMP · Ping'), findsOneWidget);
    expect(find.textContaining('Unknown'), findsOneWidget);
    await _shot(t, 'ping');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  for (final (size, theme, locale) in [(const Size(950, 700), 'light', 'en'), (const Size(393, 852), 'dark', 'fa')]) {
    testWidgets('the page opens from More, is searched, and ends connections: ${size.width.toInt()} $locale', (t) async {
      final en = locale == 'en';
      final h = await t.runAsync(() => harness(prefsValues: {'locale': locale, 'theme': theme})) as Harness;
      h.service.apiRev = connectionsApiRev;
      h.service.live = _answer(0, [
        _conn('1', host: 'www.example.com', app: '/Applications/Bank.app/Contents/MacOS/Bank', down: 1250000, up: 34000),
        _conn('2', host: 'a-very-long-name-of-a-content-server.region-one.cdn.example.net', port: 8443, list: 'Bypass LAN', direct: true, down: 48000, age: 1000),
        _conn('3', address: '2001:db8::1', port: 853, app: '/usr/bin/curl', age: 2000),
        _conn('4', host: 'gone.example', closed: _start - 1),
      ]);
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      // The Persian warning is not an error of ours (see pages_test).
      final onError = FlutterError.onError;
      FlutterError.onError = (d) => '${d.exception}'.startsWith("Warning: This application's locale") ? null : onError!(d);
      addTearDown(() => FlutterError.onError = onError);
      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [InstalledApp('/Applications/Bank.app', 'My Bank', null)])], child: const SplitrouteApp()));
      await t.pump(const Duration(seconds: 1));
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      c.read(navProvider.notifier).go(Destination.more);
      await settle();
      expect(h.service.connectionsAsked, 0, reason: 'nothing is asked before the page is open');
      await t.ensureVisible(find.text(en ? 'Live connections' : 'اتصال‌های زنده'));
      await settle();
      await t.tap(find.text(en ? 'Live connections' : 'اتصال‌های زنده'));
      await settle();
      expect(find.byType(ConnectionsPage), findsOneWidget);
      expect(find.text('www.example.com'), findsOneWidget);
      expect(find.text('[2001:db8::1]:853'), findsOneWidget);
      expect(find.text('gone.example'), findsNothing);
      expect(find.textContaining('My Bank · '), findsOneWidget, reason: 'the installed application behind the path');
      expect(find.textContaining('curl · '), findsOneWidget);
      if (!en) expect(find.textContaining('Bypass LAN'), findsNothing, reason: 'a built-in rule has its translated name');
      await _shot(t, 'connections_${size.width.toInt()}');

      await t.tap(find.text('www.example.com'));
      await settle();
      expect(find.textContaining('/Applications/Bank.app/Contents/MacOS/Bank'), findsOneWidget);
      await _shot(t, 'connections_details_${size.width.toInt()}');
      final close = find.text(en ? 'Terminate' : 'پایان دادن');
      await t.tap(close);
      await settle();
      await t.tap(find.text(en ? 'Cancel' : 'انصراف'));
      await settle();
      expect(h.service.ended, isEmpty, reason: 'it asks first');
      await t.tap(close);
      await settle();
      await t.tap(close.last);
      await settle();
      expect(h.service.ended, ['1']);
      await t.tap(find.text(en ? 'Close' : 'بستن'));
      await settle();

      await t.enterText(find.descendant(of: find.byType(SprSearchField), matching: find.byType(TextField)), 'CURL');
      await settle();
      expect(find.text('www.example.com'), findsNothing);
      expect(find.text('[2001:db8::1]:853'), findsOneWidget);
      // Only what the search shows is ended.
      final closeAll = find.byTooltip(en ? 'Terminate listed connections' : 'پایان دادن به اتصال‌های فهرست');
      h.service.ended.clear();
      await t.tap(closeAll);
      await settle();
      await t.tap(find.text(en ? 'Terminate' : 'پایان دادن'));
      await settle();
      expect(h.service.ended, ['3']);
      // On a phone pausing is beside the search, after the sort icon.
      if (size.width < 600) {
        Offset at(IconData icon) => t.getCenter(find.byWidgetPredicate((w) => w is SprRoundButton && w.icon == icon));
        final (sort, pause) = (at(LucideIcons.arrowDownWideNarrow), at(LucideIcons.pause));
        expect(pause.dy, t.getCenter(find.byType(SprSearchField)).dy);
        expect(pause.dx, en ? greaterThan(sort.dx) : lessThan(sort.dx));
      }

      // With nothing to list, what the page says is in the middle of the room under the search field.
      final field = find.descendant(of: find.byType(SprSearchField), matching: find.byType(TextField));
      await t.enterText(field, 'no such site');
      await settle();
      final room = (t.getBottomLeft(find.byType(SprSearchField)).dy + size.height) / 2;
      expect(t.getCenter(find.byType(SprEmptyState)).dy, closeTo(room, 12));
      await _shot(t, 'connections_empty_${size.width.toInt()}');
      await t.enterText(field, '');

      SprRoundButton button(IconData icon) => t.widget(find.byWidgetPredicate((w) => w is SprRoundButton && w.icon == icon));
      expect(button(LucideIcons.pause).active, isFalse);
      await t.tap(find.byTooltip(en ? 'Pause updates' : 'توقف به‌روزرسانی'));
      await settle();
      expect(button(LucideIcons.play).active, isTrue);
      await _shot(t, 'connections_paused_${size.width.toInt()}');
      final asked = h.service.connectionsAsked;
      await t.pump(const Duration(seconds: 3));
      expect(h.service.connectionsAsked, asked);

      await t.tap(find.byWidgetPredicate((w) => w is SprRoundButton && w.icon == (en ? LucideIcons.chevronLeft : LucideIcons.chevronRight)).last);
      await settle();
      expect(find.byType(ConnectionsPage), findsNothing);
      expect(c.read(navProvider).page, Destination.more);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(milliseconds: 10));
    });
  }
}
