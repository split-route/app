import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/app_version.dart' show failureText;
import 'package:splitroute/core/responsive.dart' show kCardRowMin, kMediumMax;
import 'package:splitroute/core/theme/colors.dart';
import 'package:splitroute/core/theme/text_styles.dart';
import 'package:splitroute/core/theme/theme.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/core/widgets/flag_icon.dart';
import 'package:splitroute/domain/leak.dart';
import 'package:splitroute/features/more/check_page.dart' show CheckPage;
import 'package:splitroute/features/more/speed_widgets.dart';
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:splitroute/link/daemon_link.dart' show lineTestApiRev;
import 'package:splitroute/state/leak_test.dart';
import 'package:splitroute/state/navigation.dart';
import 'package:splitroute/state/prefs.dart' show sharedPrefsProvider;
import 'package:splitroute/state/services.dart' show repoProvider;
import 'package:splitroute/state/speed_test.dart';
import 'package:splitroute/state/test_history.dart' show maskAddress;
import 'package:splitroute/store/database.dart' show TrafficBucketsCompanion;
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'package:text_roller/text_roller.dart';

import '../support/harness.dart';

class _Probe extends LeakProbe {
  _Probe() : super(const OfflineFetcher());
  final names = <String>[];

  /// What is seen of the calls and of the resolvers.
  String stunned = '198.51.100.7', network = 'AS64500 Home Net';
  Completer<void>? gate;
  @override
  Future<String> get(String url) async {
    await gate?.future;
    return switch (Uri.parse(url)) {
    Uri(host: 'api4.ipify.org') => '{"ip":"185.1.2.3"}',
    Uri(path: '/id') => 'abcd1234',
    Uri(host: 'bash.ws') => '[{"ip":"192.0.2.9","country":"fi","asn":"$network","type":"dns"}]',
    _ => throw const SocketException('unreachable'),
    };
  }
  @override
  Future<void> lookup(String name) async => names.add(name);
  @override
  Future<String?> stun(String host, int port) async {
    await gate?.future;
    return stunned;
  }
  @override
  Future<List<String>> ownIpv6() async => const [];
}

pb.SpeedTestEvent _event(String phase, double progress, {double down = 0, double up = 0}) =>
    pb.SpeedTestEvent(phase: phase, progress: progress, pingMs: 21.4, jitterMs: 2.3, downPingMs: down > 0 ? 48.6 : 0, upPingMs: up > 0 ? 131.2 : 0, down: down, up: up, used: Int64(180000000), place: 'FRA', provider: 'apple', tunnel: 's1', lossPercent: 2);

/// `SHOTS=/tmp/shots` writes what the pages look like (see shots_test.dart).
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/line_$name.png'));
}

/// Scrolls the check's page from its top to where [what] is.
Future<void> _see(WidgetTester t, Finder what) async {
  final list = find.descendant(of: find.byType(CheckPage), matching: find.byType(Scrollable)).first;
  t.state<ScrollableState>(list).position.jumpTo(0);
  await t.pump();
  for (var i = 0; i < 30 && what.evaluate().isEmpty; i++) {
    await t.drag(list, const Offset(0, -150));
    await t.pump();
  }
  await Scrollable.ensureVisible(what.evaluate().first, alignment: .4);
  await t.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(() async {
    for (final (family, file) in [('Inter', 'Inter'), ('Vazirmatn', 'Vazirmatn-NL')]) {
      final f = File('assets/fonts/$file.ttf');
      if (f.existsSync()) await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  });

  test('the dial is even between its marks and ends at a gigabit', () {
    expect([0.0, 1.0, 7.5, 100.0, 1000.0, 5000.0].map(dialPosition), [0, 1 / 8, 2.5 / 8, 5 / 8, 1, 1]);
  });

  test('the lines lose their jitter, not their ends', () {
    final v = smooth([0, for (var i = 0; i < 20; i++) i.isEven ? 90.0 : 110.0, 100]);
    expect((v.first, v.last), (0, 100));
    expect(v.sublist(8, 14), everyElement(closeTo(100, 3)));
    expect(smooth(const []), isEmpty);
  });

  testWidgets('a number that changes fast is shown twice a second, ends at the last one, and does not wait in a new phase', (t) async {
    Future<String> show(String text, [int group = 0]) async {
      await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: PacedRoller(text, style: const TextStyle(fontSize: 10), group: group)));
      return t.widget<TextRoller>(find.byType(TextRoller)).text;
    }

    expect(await show('1'), '1');
    expect(await show('2'), '2');
    final seen = <String>{};
    for (var i = 3; i < 13; i++) {
      await t.pump(const Duration(milliseconds: 100));
      seen.add(await show('$i'));
    }
    expect(seen.length, lessThanOrEqualTo(3), reason: '$seen');
    await t.pump(const Duration(milliseconds: 500));
    expect(await show('12'), '12');
    expect(await show('13'), anyOf('12', '13'));
    expect(await show('14', 1), '14');
    await t.pumpWidget(const SizedBox());
  });

  test('a network is known by its name', () {
    for (final (name, key, shown) in [('CloudFlare Inc, DE', 'cloudflare', 'Cloudflare'), ('CLOUDFLARENET', 'cloudflare', 'Cloudflare'), ('Hetzner Online GmbH', 'hetzner', 'Hetzner'), ('Microsoft Corporation', 'azure', 'Microsoft Azure'), ('Home Net', '', '')]) {
      expect((networkKey(name), networkName(networkKey(name))), (key, shown));
    }
  });

  test('a test that starts over with another server keeps nothing of the first', () {
    var run = const SpeedRun();
    for (final e in [_event('ping', 1), _event('download', .5, down: 9), _event('ping', .1), _event('download', .1, down: 5)]) {
      run = run.next(e, 0);
    }
    expect(run.downs, [5]);
  });

  for (final (size, theme, locale) in [(const Size(1000, 760), 'light', 'en'), (const Size(1000, 760), 'dark', 'en'), (const Size(708, 900), 'dark', 'en'), (const Size(393, 852), 'dark', 'fa')]) {
    final tag = '${size.width.toInt()}_${theme}_$locale';
    testWidgets('speed test and leak test: $tag', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'theme': theme, 'locale': locale, 'selectedServer': 's1', 'vpnOn': true})) as Harness;
      h.service.apiRev = lineTestApiRev;
      h.service.latency['s1'] = 80;
    h.service.latency['s1'] = 80;
      final events = StreamController<pb.SpeedTestEvent>();
      h.service.speed = () => events.stream;
      h.service.route = pb.RouteResult(kind: 'default', action: 'direct');
      final probe = _Probe();
      final midnight = DateUtils.dateOnly(DateTime.now()).millisecondsSinceEpoch ~/ 300000;
      await t.runAsync(() async {
        for (var i = 0; i <= DateTime.now().hour; i++) {
          await h.db.into(h.db.trafficBuckets).insertOnConflictUpdate(TrafficBucketsCompanion(bucket: Value(midnight + i * 12), proxyDown: Value((i % 5 + 1) * 60000000), directDown: const Value(9000000), proxyUp: Value((i % 3 + 1) * 9000000), directUp: const Value(0), peakDown: const Value(6100000), peakUp: const Value(900000)));
        }
      });
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await t.pumpWidget(ProviderScope(overrides: [...h.overrides, leakProbeProvider.overrideWithValue(probe)], child: const SplitrouteApp()));
      await settle();
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      c.read(navProvider.notifier).go(Destination.more);
      await settle();
      await _shot('more_empty_$tag');

      c.read(navProvider.notifier).go(Destination.speedTest);
      await settle();
      await _shot('speed_idle_$tag');
      final alone = t.getRect(find.byType(SpeedDial));
      if (locale == 'en') expect(alone.center.dx, closeTo(((size.width < kMediumMax ? 100 : 266) + size.width) / 2, 20), reason: 'in the middle of the page');
      expect(find.byType(EvenRow), findsNothing);
      expect(t.getRect(find.text(locale == 'en' ? 'Start' : 'شروع')).expandToInclude(t.getRect(find.byIcon(LucideIcons.play))).center, within(distance: 2, from: alone.center), reason: 'the first time it is in the middle');
      await t.tap(find.text(locale == 'en' ? 'Start' : 'شروع'));
      await settle();
      final moved = t.getRect(find.byType(SpeedDial));
      expect(find.byWidgetPredicate((w) => w is TextRoller && RegExp(r'^0(\.0+)? [KMG]?B$').hasMatch(w.text)), findsOneWidget, reason: 'the data used is there from the start');
      await _shot('speed_started_$tag');
      final server = t.getRect(find.text('185.1.2.3').evaluate().isEmpty ? find.byWidgetPredicate((w) => w is TextRoller && w.text == '185.1.2.3') : find.text('185.1.2.3'));
      expect(locale == 'en' ? moved.center.dx < alone.center.dx && server.left > moved.right : moved.top < alone.top && server.top > moved.bottom, isTrue);
      events.add(_event('ping', 1));
      for (var i = 1; i < 50; i++) {
        events.add(_event('download', i / 50, down: 11.5e6 * (1 - 1 / (1 + i * .5)) * (i.isEven ? 1 : .93)));
      }
      await settle();
      expect(c.read(speedTestProvider).running, isTrue);
      await _shot('speed_running_$tag');
      events.add(_event('download', 1, down: 11.8e6));
      for (var i = 1; i < 50; i++) {
        events.add(_event('upload', i / 50, down: 11.8e6, up: 4.6e6 * (1 - 1 / (1 + i * .4)) * (i % 3 == 0 ? .9 : 1)));
      }
      events.add(_event('upload', 1, down: 11.8e6, up: 4.75e6));
      events.add(_event('done', 1, down: 11.8e6, up: 4.75e6));
      await t.runAsync(events.close);
      await settle();
      final run = c.read(speedTestProvider).run!;
      expect((c.read(speedTestProvider).running, run.phase, run.downs.length, run.ups.length), (false, SpeedPhase.done, 49, 49));
      final again = SpeedRun.fromJson(run.toJson())!;
      expect((again.down, again.up, again.ping, again.loss, again.place, again.provider, again.downs.length), (run.down, run.up, run.ping, 2, 'FRA', 'apple', 49));
      expect(SpeedRun.fromJson({'ping': 1}), isNull);
      expect(find.byWidgetPredicate((w) => w is TextRoller && w.text == '94.4'), findsNWidgets(2));
      expect(find.byWidgetPredicate((w) => w is TextRoller && w.text == '2'), findsOneWidget);
      expect(find.textContaining('UDP'), findsNothing);
      expect(find.text('Apple, FRA'), findsOneWidget);
      expect(run.address!.ip, '185.1.2.3', reason: 'looked up once it is over');
      await _shot('speed_done_$tag');

      c.read(navProvider.notifier).go(Destination.check);
      await settle();
      await t.tap(find.text(locale == 'en' ? 'Check again' : 'بررسی دوباره'));
      await settle();
      final leaks = c.read(leakProvider);
      expect(leaks.done, isTrue);
      expect({for (final e in leaks.answers.entries) e.key: e.value.verdict}, {
        LeakCheck.address: LeakVerdict.safe,
        LeakCheck.dns: LeakVerdict.byRule,
        LeakCheck.webrtc: LeakVerdict.byRule,
        LeakCheck.ipv6: LeakVerdict.safe,
      });
      expect(probe.names, contains('3.abcd1234.bash.ws'));
      await _shot('leak_$tag');

      // All that the page shows is there after a restart, from the database, where the person's own address is masked.
      final kept = LeakState.fromJson(jsonDecode((await t.runAsync(() => c.read(repoProvider).testRuns('leak_test')))!.single))!;
      expect((kept.done, kept.tunnel, kept.at > 0, kept.answers[LeakCheck.dns]!.rule!.kind), (true, 's1', true, 'default'));
      expect((kept.own!.ip, kept.exit!.ip, kept.exit!.provider, kept.answers[LeakCheck.webrtc]!.seen.single), ('198.51.*.*', '185.1.2.3', 'hetzner', '198.51.*.*'));
      expect([for (final a in ['203.0.113.9', '2a01:4f8::1', '203.0.*.*', '2a01:4f8:*', 'Home Net, FI']) maskAddress(a)], ['203.0.*.*', '2a01:4f8:*', '203.0.*.*', '2a01:4f8:*', 'Home Net, FI']);
      final direct = SpeedRun(phase: SpeedPhase.done, direct: true, at: 1, address: pb.ExitIpResponse(ip: '198.51.100.7'));
      expect(SpeedRun.fromJson(direct.toJson())!.address!.ip, '198.51.*.*');
      // One kept whole, by an earlier build, is masked where it is kept once it is read.
      final whole = {...leaks.toJson(), 'own': {'ip': '198.51.100.7', 'country': 'FI', 'provider': ''}};
      await t.runAsync(() => c.read(repoProvider).updateTestRun('leak_test', leaks.at, jsonEncode(whole)));
      final prefs = c.read(sharedPrefsProvider);
      expect('${prefs.getKeys().map(prefs.get)}', isNot(contains('198.51.100.7')));
      c.invalidate(leakHistoryProvider);
      c.invalidate(leakProvider);
      await settle();
      // The details are under what needs attention.
      await _see(t, find.text('198.51.*.*'));
      expect(find.text('198.51.*.*'), findsWidgets);
      expect((await t.runAsync(() => c.read(repoProvider).testRuns('leak_test')))!.single, isNot(contains('198.51.100.7')));
      expect(LeakState.fromJson({'at': 1}), isNull);

      h.service.route = pb.RouteResult(kind: 'default', action: 'tunnel');
      await t.runAsync(c.read(leakProvider.notifier).start);
      await settle();
      expect(c.read(leakProvider).verdict, LeakVerdict.leak, reason: 'the rules send it through the VPN, and it was seen outside');

      // The first one is opened from the history; deleting it there brings the last one back.
      final historyIcon = find.byIcon(LucideIcons.history);
      final allowed = locale == 'en' ? 'Visible only where your rules allow it' : 'فقط جایی دیده می‌شود که قانون‌های شما اجازه داده‌اند';
      await _see(t, historyIcon);
      await t.tap(historyIcon);
      await settle();
      await _shot('history_leak_$tag');
      expect(find.byIcon(LucideIcons.trash2), findsNWidgets(3), reason: 'one for each, and Clear');
      await t.tap(find.text(allowed).last);
      await settle();
      await _see(t, find.text(allowed));
      expect(find.text(allowed), findsOneWidget);
      expect(c.read(leakProvider).verdict, LeakVerdict.leak, reason: 'the last one is still the last');
      await _see(t, historyIcon);
      await t.tap(historyIcon);
      await settle();
      await t.tap(find.byIcon(LucideIcons.trash2).last);
      await settle();
      expect(c.read(leakHistoryProvider), hasLength(2), reason: 'asked first');
      await t.tap(find.text(locale == 'en' ? 'Delete' : 'حذف'));
      await settle();
      expect(c.read(leakHistoryProvider).map((r) => r.verdict), [LeakVerdict.leak]);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle();
      await _see(t, find.text(locale == 'en' ? 'Your own connection is visible' : 'اتصال خودتان دیده می‌شود'));
      expect(find.text(allowed), findsNothing);

      c.read(navProvider.notifier).go(Destination.more);
      await settle();
      await _shot('more_$tag');
      expect(find.byType(TestedWith), findsNothing, reason: 'the card has the speeds alone');
      if (size.width == 1000 && theme == 'dark') {
        // Beside each other the cards keep one height, whatever the width does to their labels.
        final heights = <double>{};
        for (var w = kCardRowMin + 148; w <= 1000; w += 7) {
          t.view.physicalSize = Size(w, size.height);
          await t.pump();
          await t.pump(const Duration(seconds: 1));
          heights.add(t.getSize(find.ancestor(of: find.text('Connection check'), matching: find.byType(IntrinsicHeight)).first).height);
        }
        expect(heights, hasLength(1));
        t.view.physicalSize = size;
        await t.pump(const Duration(seconds: 1));
      }
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1)); // the watch's last wait before it tries again, which grows with the test's length
    });
  }

  testWidgets('before a test the empty boxes fill their columns; a number does not', (t) async {
    t.view.physicalSize = const Size(300, 200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget page(SpeedRun? run) => MaterialApp(
      theme: buildTheme(Brightness.dark),
      localizationsDelegates: AppL10n.localizationsDelegates,
      home: Scaffold(body: Builder(builder: (context) => EvenRow(SpeedFigure.of(AppL10n.of(context), context.c, run, bytes: false, wide: true).$1, gap: 10))),
    );
    await t.pumpWidget(page(null));
    await t.pump(const Duration(seconds: 1));
    expect([for (final i in [0, 1]) t.getSize(find.byType(SpeedSkeleton).at(i)).width], [145, 145]);
    await t.pumpWidget(page(const SpeedRun(phase: SpeedPhase.done, progress: 1, down: 40, up: 8, at: 1)));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(SpeedSkeleton), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('a packet loss that could not be measured says so, and why when it is tapped', (t) async {
    const run = SpeedRun(phase: SpeedPhase.done, progress: 1, ping: 110, jitter: 3, down: 40, up: 8, at: 1);
    t.view.physicalSize = const Size(393, 600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget page(SpeedRun run) => MaterialApp(
      theme: buildTheme(Brightness.dark),
      localizationsDelegates: AppL10n.localizationsDelegates,
      home: Scaffold(body: Builder(builder: (context) => EvenRow(SpeedFigure.of(AppL10n.of(context), context.c, run, bytes: false, rest: context.t.heading).$2))),
    );
    await t.pumpWidget(page(run));
    await t.pump(const Duration(seconds: 1));
    await _shot('loss_failed');
    await t.tap(find.text('Failed'));
    await t.pumpAndSettle();
    expect(find.textContaining('No UDP answer'), findsOneWidget);
    await t.tap(find.text('Close'));
    await t.pumpAndSettle();
    expect(find.textContaining('No UDP answer'), findsNothing);
    // Still being measured: neither.
    await t.pumpWidget(page(const SpeedRun(ping: 110, jitter: 3)));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Failed'), findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('with the VPN off, the leak test says so where its results would be, and the check still runs', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en', 'theme': 'dark', 'selectedServer': 's1'})) as Harness;
    h.service.apiRev = lineTestApiRev;
    h.service.latency['s1'] = 80;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.view.physicalSize = const Size(393, 852);
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await settle();
    ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.more);
    await settle();
    await t.tap(find.text('Connection check'));
    await settle();
    await _shot('leak_phone_off');
    expect(t.getRect(find.widgetWithText(SprButton, 'Check again')).bottom, 852 - 12);
    await t.tap(find.text('Check again'));
    await settle();
    expect(find.textContaining("you're disconnected"), findsOneWidget);
    expect(ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(leakProvider).running, isFalse);
    await t.scrollUntilVisible(find.text('Turn on the VPN to test for leaks'), 200, scrollable: find.descendant(of: find.byType(CheckPage), matching: find.byType(Scrollable)).first);
    t.view.physicalSize = const Size(950, 700);
    await settle();
    expect(find.byType(CheckPage), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  for (final (locale, on) in [('en', true), ('fa', true), ('en', false)]) {
    testWidgets('beside the navigation, what starts the check is at the end of its card, $locale${on ? '' : ', VPN off'}', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': locale, 'selectedServer': 's1', 'vpnOn': on})) as Harness;
      h.service.apiRev = lineTestApiRev;
      h.service.latency['s1'] = 80;
    h.service.latency['s1'] = 80;
      t.view.physicalSize = const Size(950, 700);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(ProviderScope(overrides: [...h.overrides, leakProbeProvider.overrideWithValue(_Probe())], child: const SplitrouteApp()));
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.more);
      await settle();
      await t.tap(find.text(locale == 'fa' ? 'بررسی اتصال' : 'Connection check'));
      await settle();
      final page = find.byType(CheckPage);
      final card = t.getRect(find.descendant(of: page, matching: find.byType(SprPanel)).first);
      final start = t.getRect(find.descendant(of: page, matching: find.widgetWithText(SprButton, locale == 'fa' ? 'بررسی دوباره' : 'Check again')));
      if (locale == 'fa') {
        expect(start.left, closeTo(card.left + 16, 1));
      } else {
        expect(start.right, closeTo(card.right - 16, 1));
      }
      await _shot('leak_end_${locale}_$on');
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 6));
    });
  }

  testWidgets('a phone has the leak test button at the bottom, and checking again moves nothing', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en', 'theme': 'dark', 'selectedServer': 's1', 'vpnOn': true})) as Harness;
    h.service.apiRev = lineTestApiRev;
    h.service.latency['s1'] = 80;
    final probe = _Probe()
      ..stunned = '185.1.2.3'
      ..network = 'AS13335 CLOUDFLARENET';
    t.view.physicalSize = const Size(393, 852);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(ProviderScope(overrides: [...h.overrides, leakProbeProvider.overrideWithValue(probe)], child: const SplitrouteApp()));
    await settle();
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    c.read(navProvider.notifier).go(Destination.more);
    await settle();
    await t.tap(find.text('Connection check'));
    await settle();
    expect(t.getRect(find.widgetWithText(SprButton, 'Check again')).bottom, 852 - 12);
    await t.tap(find.text('Check again'));
    await settle();
    await settle();
    expect(c.read(leakProvider).verdict, LeakVerdict.safe);
    await _shot('leak_phone');
    expect(find.textContaining('ipify.org'), findsNothing);
    await _see(t, find.byIcon(LucideIcons.info));
    await t.tap(find.byIcon(LucideIcons.info).first);
    await settle();
    expect(find.textContaining('ipify.org'), findsOneWidget);
    await _shot('leak_phone_about');
    await t.tap(find.text('Close'));
    await settle();

    List<Rect> cards() => [for (final e in find.descendant(of: find.byType(CheckPage), matching: find.byType(SprPanel)).evaluate()) t.getRect(find.byWidget(e.widget))];
    await _see(t, find.text('Seen from outside'));
    final before = cards();
    expect(before, hasLength(greaterThanOrEqualTo(3)), reason: 'what could be safer, the two of what was seen, and the steps');
    probe.gate = Completer();
    await t.tap(find.text('Check again'));
    for (var i = 0; i < 20; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await t.pump(const Duration(milliseconds: 60));
      expect(cards(), before);
    }
    expect(c.read(leakProvider).running, isTrue);
    await _shot('leak_phone_again');
    probe.gate!.complete();
    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await t.pump(const Duration(milliseconds: 60));
      expect(cards(), before);
    }
    expect(c.read(leakProvider).done, isTrue);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  test('a test of the last day says how long ago it was, an older one its date', () async {
    await initializeDateFormatting();
    final l = lookupAppL10n(const Locale('en'));
    final now = DateTime.now();
    String text(DateTime t) => agoText(l, t.millisecondsSinceEpoch);
    expect(text(now.subtract(const Duration(hours: 23, minutes: 5))), '23 hours ago');
    final recent = now.subtract(const Duration(days: 40)), old = now.subtract(const Duration(days: 800));
    expect(text(recent), DateFormat('d MMMM HH:mm', 'en').format(recent));
    expect(text(DateTime(2023, 10, 2, 12, 29)), '2 Oct 2023 12:29');
    expect(text(old), contains('${old.year}'));
    expect(agoText(lookupAppL10n(const Locale('fa')), DateTime(2023, 10, 2, 12, 29).millisecondsSinceEpoch), '۲ اکتبر ۲۰۲۳ ۱۲:۲۹');
  });

  test('a time to come says how long until it, a later one its date', () async {
    await initializeDateFormatting();
    final l = lookupAppL10n(const Locale('en'));
    final now = DateTime.now();
    String text(Duration d) => agoText(l, now.add(d).millisecondsSinceEpoch);
    expect(text(const Duration(seconds: 10)), 'Soon');
    expect(text(const Duration(minutes: 5)), 'In 5 minutes');
    expect(text(const Duration(minutes: 61)), 'In 1 hour');
    expect(text(const Duration(hours: 5, minutes: 58)), 'In 6 hours');
    final later = now.add(const Duration(days: 3)), far = now.add(const Duration(days: 800));
    expect(text(const Duration(days: 3)), DateFormat('d MMMM HH:mm', 'en').format(later));
    expect(text(const Duration(days: 800)), DateFormat('d MMM y HH:mm', 'en').format(far));
  });

  testWidgets('the history keeps the last fifty, and Clear empties it, the store and the page', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en', 'selectedServer': 's1', 'vpnOn': true})) as Harness;
    h.service.apiRev = lineTestApiRev;
    h.service.latency['s1'] = 80;
    t.view.physicalSize = const Size(1000, 760);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await settle();
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    c.read(navProvider.notifier).go(Destination.speedTest);
    await settle();
    expect(find.byIcon(LucideIcons.history), findsNothing);
    final now = DateTime.now().millisecondsSinceEpoch;
    for (var i = 1; i <= 53; i++) {
      c.read(speedHistoryProvider.notifier).add(SpeedRun(phase: SpeedPhase.done, ping: 20, jitter: 1, down: i * 125000, up: 2e6, tunnel: 's1', address: pb.ExitIpResponse(ip: '203.0.113.$i', country: 'FI'), at: now - (53 - i) * 3600000));
    }
    await settle();
    expect(c.read(speedHistoryProvider).length, 50);
    final kept = (await t.runAsync(() => c.read(repoProvider).testRuns('speed_test')))!.map((r) => SpeedRun.fromJson(jsonDecode(r))!.address!.ip);
    expect((kept.length, kept.first, kept.last), (50, '203.0.113.53', '203.0.113.4'));
    expect(c.read(speedTestProvider).run!.down, 53 * 125000);
    await t.tap(find.byIcon(LucideIcons.history));
    await settle();
    await _shot('history_speed');
    await t.tap(find.text('51.0'));
    await settle();
    expect(find.byWidgetPredicate((w) => w is TextRoller && w.text == '51.0'), findsNWidgets(2));
    expect(find.text('203.0.113.51').evaluate().length + find.byWidgetPredicate((w) => w is TextRoller && w.text == '203.0.113.51').evaluate().length, 1, reason: 'its own address, not the one now');

    await t.tap(find.byIcon(LucideIcons.history));
    await settle();
    await t.tap(find.text('Clear history'));
    await settle();
    await t.tap(find.text('Delete'));
    await settle();
    expect(c.read(speedHistoryProvider), isEmpty);
    expect(await t.runAsync(() => c.read(repoProvider).testRuns('speed_test')), isEmpty);
    expect(find.text('Start'), findsOneWidget);
    expect(find.byIcon(LucideIcons.history), findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  testWidgets('Esc leaves a page opened from More, and a field being typed in first', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en'})) as Harness;
    h.service.apiRev = lineTestApiRev;
    h.service.latency['s1'] = 80;
    t.view.physicalSize = const Size(1000, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await settle();
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    Future<void> esc(Destination after) async {
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle();
      expect(c.read(navProvider).page, after);
    }

    c.read(navProvider.notifier).go(Destination.more);
    await settle();
    for (final (title, page) in [('Speed test', Destination.speedTest), ('Connection check', Destination.check), ('Live connections', Destination.connections)]) {
      await t.tap(find.text(title));
      await settle();
      expect(c.read(navProvider).page, page);
      await esc(Destination.more);
    }
    await esc(Destination.more); // not an inner page: it stays

    await t.tap(find.text('Live connections'));
    await settle();
    await t.tap(find.byType(TextField));
    await settle();
    await esc(Destination.connections);
    await esc(Destination.more);

    // A field that lost the focus on the way does not take the key with it.
    await t.tap(find.text('Live connections'));
    await settle();
    await t.tap(find.byType(TextField));
    await settle();
    primaryFocus!.unfocus();
    await settle();
    await esc(Destination.more);

    c.read(navProvider.notifier).go(Destination.statistics);
    await settle();
    c.read(navProvider.notifier).go(Destination.connections);
    await settle();
    await esc(Destination.statistics);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  testWidgets('an older service runs neither test, and a failed one says why', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en'})) as Harness;
    t.view.physicalSize = const Size(1000, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await t.pump(const Duration(seconds: 1));
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    for (final d in [Destination.speedTest, Destination.check]) {
      c.read(navProvider.notifier).go(d);
      await t.pump(const Duration(milliseconds: 500));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.textContaining('too old for this test'), findsOneWidget);
    }
    h.service.speed = () => Stream.error(StateError('the VPN was turned off'));
    c.read(speedTestProvider.notifier).start();
    await t.pump(const Duration(milliseconds: 100));
    expect(c.read(speedTestProvider).error, contains('the VPN was turned off'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('The test stopped before it finished.'), findsOneWidget, reason: 'a toast, on any page');
    expect((failureText('It failed.', 'why', develop: true), failureText('It failed.', 'why', develop: false), failureText('It failed.', null, develop: true)), ('It failed.\nwhy', 'It failed.', 'It failed.'));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1)); // the watch's last wait before it tries again, which grows with the test's length
  });
}
