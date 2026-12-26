import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/format.dart' show bytesText;
import 'package:splitroute/core/theme/theme.dart';
import 'package:splitroute/core/widgets/basics.dart' show SprRowHighlight;
import 'package:splitroute/core/widgets/controls.dart' show SprSelect;
import 'package:splitroute/domain/usage.dart';
import 'package:splitroute/features/more/tool_page.dart' show ToolBack;
import 'package:splitroute/features/statistics/statistics_page.dart';
import 'package:splitroute/features/statistics/usage_card.dart';
import 'package:splitroute/features/statistics/usage_page.dart';
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:splitroute/link/daemon_link.dart' show usageApiRev;
import 'package:splitroute/models/models.dart' show StatsRange;
import 'package:splitroute/native/installed_apps.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'package:text_roller/text_roller.dart';

import '../support/harness.dart';

pb.UsageEntry _entry(int slot, {String app = '', String site = '', bool direct = false, bool pooled = false, String tunnel = '', int down = 0, int up = 0}) =>
    pb.UsageEntry(slot: Int64(slot), app: app, site: site, direct: direct, pooled: pooled, tunnel: tunnel, down: Int64(down), up: Int64(up));

void main() {
  test("an app's helper programs count as the app, and direct and Auto are not servers", () {
    final rows = usageRowsOf([
      _entry(1, app: '/Applications/Web.app/Contents/MacOS/Web', site: 'x.com', tunnel: 's1', down: 1),
      _entry(1, app: '/Applications/Web.app/Contents/Helpers/H.app/Contents/MacOS/H', site: 'x.com', tunnel: 's1', down: 2, up: 5),
      _entry(1, app: 'com.example.app', direct: true, down: 4),
      _entry(1, pooled: true, down: 8),
    ]);
    expect([for (final r in rows) (r.app, r.server, r.down, r.up)], [('/Applications/Web.app', 's1', 3, 5), ('com.example.app', usageDirect, 4, 0), ('', usageAuto, 8, 0)]);
  });

  testWidgets('the speed tests are a row of their own, which no rule can be made of', (t) async {
    final h = await t.runAsync(harness) as Harness;
    late UsageNames names;
    await t.pumpWidget(ProviderScope(
      overrides: h.overrides,
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        localizationsDelegates: AppL10n.localizationsDelegates,
        home: Consumer(
          builder: (context, ref, _) {
            names = UsageNames(AppL10n.of(context), ref);
            return const UsageDetails(UsageBy.app, UsageTotal(usageSpeedTests, up: 1, down: 2));
          },
        ),
      ),
    ));
    await t.pump(const Duration(milliseconds: 100));
    expect(names.name(UsageBy.app, usageSpeedTests), 'Speed tests');
    expect(find.text('Speed tests'), findsOneWidget);
    expect(find.byIcon(LucideIcons.gauge), findsOneWidget);
    expect(find.byIcon(LucideIcons.listPlus), findsNothing);
    expect(find.byIcon(LucideIcons.copy), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  test('Split Route has its name and icon among the apps of the traffic, not in the list rules choose from', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Future<List<InstalledApp>> apps(String? own) async {
      final c = ProviderContainer(
        overrides: [
          ownAppIdProvider.overrideWithValue(own),
          installedAppsProvider.overrideWith((ref) async => const [InstalledApp('com.example.app', 'Example', null)]),
        ],
      );
      addTearDown(c.dispose);
      c.listen(trafficAppsProvider, (_, _) {});
      return c.read(trafficAppsProvider.future);
    }

    final known = await apps('/Applications/Split Route.app');
    expect([for (final a in known) a.name], ['Split Route', 'Example']);
    expect(known.first.icon, isNotEmpty);
    expect(appOfProgram(known, '/Applications/Split Route.app/Contents/MacOS/Split Route')?.name, 'Split Route');
    expect(appOfProgram(known, '/usr/bin/curl'), isNull);
    expect([for (final a in await apps(null)) a.name], ['Example'], reason: 'run outside a bundle');
  });

  Future<(Harness, ProviderContainer)> start({Map<String, Object> prefs = const {}, int rev = usageApiRev}) async {
    final h = await harness(prefsValues: {'selectedServer': 's1', ...prefs});
    h.service.apiRev = rev;
    final c = ProviderContainer(overrides: [...h.overrides]);
    addTearDown(c.dispose);
    c.listen(syncProvider, (_, _) {});
    c.listen(trafficLogProvider, (_, _) {});
    for (var i = 0; i < 200 && c.read(syncProvider).status == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    return (h, c);
  }

  test('turned off, nothing is asked for or stored and the service is told; what was recorded stays', () async {
    final (h, c) = await start();
    final now = usageSlotOf(DateTime.now());
    Future<void> told(bool usage) async {
      for (var i = 0; i < 100 && h.service.applied?.usage != usage; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      expect(h.service.applied!.usage, usage);
    }

    final log = c.read(trafficLogProvider.notifier);
    h.service.usageEntries.add(_entry(now, app: 'a', site: 'x.com', tunnel: 's1', down: 9));
    await log.setRecording(K.usage, false); // what the service still held is fetched first
    await told(false);
    expect((await h.db.select(h.db.usageRows).get()).single.site, 'x.com');
    final asked = h.service.usageAsked.length;
    await log.pull();
    expect(h.service.usageAsked, hasLength(asked));

    await log.setRecording(K.usage, true);
    await told(true);
    await log.setRecording(K.statistics, false); // it covers both
    await told(false);
    final after = h.service.usageAsked.length;
    await log.pull();
    expect(h.service.usageAsked, hasLength(after));
  });

  test('with statistics off no traffic is stored, nor afterwards what the service counted meanwhile', () async {
    final (h, c) = await start();
    final log = c.read(trafficLogProvider.notifier);
    final bucket = DateTime.now().millisecondsSinceEpoch ~/ 300000;
    await log.setRecording(K.statistics, false);
    h.service.buckets.add(pb.TrafficBucket(bucket: Int64(bucket), proxyDown: Int64(5)));
    await log.pull();
    await log.setRecording(K.statistics, true);
    await log.pull();
    expect(await h.db.select(h.db.trafficBuckets).get(), isEmpty);
    h.service.buckets.add(pb.TrafficBucket(bucket: Int64(bucket + 1), proxyDown: Int64(7)));
    await log.pull();
    expect((await h.db.select(h.db.trafficBuckets).get()).single.proxyDown, 7);
  });

  test('what was deleted while the service was away does not come back', () async {
    final (h, c) = await start(prefs: {'usage': true});
    final now = usageSlotOf(DateTime.now());
    final log = c.read(trafficLogProvider.notifier);
    h.service.usageEntries.add(_entry(now, app: 'a', site: 'x.com', tunnel: 's1', down: 9));
    await log.pull();
    h.service.down = true;
    await log.reset();
    expect(await h.db.select(h.db.usageRows).get(), isEmpty);
    expect(c.read(prefsProvider).get(D.usageFrom), greaterThan(now));
    h.service.down = false;
    await log.pull();
    expect(await h.db.select(h.db.usageRows).get(), isEmpty);
    // From then on the slot counts again.
    expect(c.read(prefsProvider).get(D.usageFrom), 0);
    h.service.usageEntries.add(_entry(now, app: 'a', site: 'y.com', tunnel: 's1', down: 1));
    await log.pull();
    expect((await h.db.select(h.db.usageRows).get()).single.site, 'y.com');
  });

  testWidgets('the numbers are fetched when something shows them, every 5 seconds while it does, and not after', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'selectedServer': 's1'})) as Harness;
    h.service.apiRev = usageApiRev;
    final c = ProviderContainer(overrides: [...h.overrides]);
    c.listen(syncProvider, (_, _) {});
    c.listen(trafficLogProvider, (_, _) {});
    Future<int> askedIn(Duration d) async {
      final before = h.service.usageAsked.length;
      await t.pump(d);
      for (var i = 0; i < 10; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump();
      }
      return h.service.usageAsked.length - before;
    }

    await askedIn(const Duration(seconds: 2)); // connected
    expect(await askedIn(const Duration(seconds: 6)), 0);
    // A long range: once, and then every minute as always.
    final long = c.listen(statsLiveProvider(false), (_, _) {});
    expect(await askedIn(Duration.zero), 1);
    expect(await askedIn(const Duration(seconds: 20)), 0);
    long.close();
    final shown = c.listen(statsLiveProvider(true), (_, _) {});
    expect(await askedIn(Duration.zero), 1);
    expect(await askedIn(const Duration(seconds: 5)), 1);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(await askedIn(const Duration(seconds: 5)), 0);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await askedIn(Duration.zero);
    shown.close();
    await askedIn(Duration.zero);
    expect(await askedIn(const Duration(seconds: 5)), 0);
    c.dispose();
    await t.pump(const Duration(minutes: 2));
  });

  testWidgets("an app's numbers and bar move to what it used since, also when it changes places", (t) async {
    final h = await t.runAsync(harness) as Harness;
    Future<void> show(List<UsageTotal> rows) => t.pumpWidget(
      ProviderScope(
        overrides: [...h.overrides],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                final names = UsageNames(AppL10n.of(context), ref);
                return Column(children: [for (final r in rows) UsageTile(r, by: UsageBy.site, names: names, most: rows.first.total)]);
              },
            ),
          ),
        ),
      ),
    );
    double bar(String site) =>
        t.widget<FractionallySizedBox>(find.descendant(of: find.ancestor(of: find.text(site), matching: find.byType(UsageTile)), matching: find.byType(FractionallySizedBox))).widthFactor!;

    await show([UsageTotal('a.com', down: 1000, up: 0), UsageTotal('b.com', down: 200, up: 0)]);
    await t.pump(const Duration(seconds: 1));
    expect((bar('a.com'), bar('b.com')), (1, 0.2));

    await show([UsageTotal('b.com', down: 2000, up: 0), UsageTotal('a.com', down: 1000, up: 0)]);
    expect(find.byWidgetPredicate((w) => w is TextRoller && w.text == '2.00 KB'), findsOneWidget);
    expect((bar('a.com'), bar('b.com')), (1, 0.2), reason: 'each starts from its own');
    await t.pump(const Duration(milliseconds: 150));
    expect(bar('a.com'), inExclusiveRange(0.5, 1));
    expect(bar('b.com'), inExclusiveRange(0.2, 1));
    await t.pump(const Duration(seconds: 1));
    expect((bar('a.com'), bar('b.com')), (0.5, 1));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  testWidgets('the details of what used nothing in the chosen range say so, not what another range had', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'statsRange': StatsRange.week.name})) as Harness;
    final old = usageSlotOf(DateTime.now().subtract(const Duration(days: 3)));
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(
      ProviderScope(
        overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: Scaffold(body: UsageDetails(UsageBy.app, UsageTotal('org.example', down: 5000, up: 0))),
        ),
      ),
    );
    final c = ProviderScope.containerOf(t.element(find.byType(UsageDetails)));
    await t.runAsync(() => c.read(repoProvider).mergeUsage(usageRowsOf([_entry(old, app: 'org.example', site: 'a.com', tunnel: 's1', down: 5000)])));
    c.invalidate(usageProvider);
    c.invalidate(usageWithinProvider);
    c.invalidate(usageTotalProvider);
    await settle();
    expect(find.text('a.com'), findsOneWidget);
    await t.tap(find.byType(SprSelect<StatsRange>));
    await settle();
    await t.tap(find.text('Today').last);
    await settle();
    expect(find.text('a.com'), findsNothing);
    expect(find.byWidgetPredicate((w) => w is TextRoller && w.text == bytesText(0)), findsOneWidget);
    expect(c.read(statsRangeProvider), StatsRange.week, reason: "the page's own stays");
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 2));
  });

  testWidgets('a row of the details opens its own in the same dialog, with a way back to where it was', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'usage': true})) as Harness;
    final now = usageSlotOf(DateTime.now());
    await t.runAsync(() async {
      await h.db.batch((b) => b.insertAll(h.db.usageRows, usageRowsOf([
        _entry(now, app: 'org.one', site: 'a.com', tunnel: 's1', down: 5000),
        _entry(now, app: 'org.one', site: '192.0.2.7', tunnel: 's1', down: 900),
        _entry(now, app: 'org.two', site: 'a.com', tunnel: 's2', down: 3000),
      ])));
    });
    t.view.physicalSize = const Size(1000, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: const Scaffold(body: UsageDetails(UsageBy.app, UsageTotal('org.one', down: 5900, up: 0))),
        ),
      ),
    );
    Future<void> tap(Finder f) async {
      await t.tap(f);
      for (var i = 0; i < 10; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byTooltip('Back'), findsNothing);
    final tile = t.getRect(find.byType(UsageTile).first), list = t.getRect(find.descendant(of: find.byType(UsageDetails), matching: find.byType(ListView)));
    expect(list.left, lessThanOrEqualTo(tile.left - SprRowHighlight.reach), reason: "the highlight is not cut by the list's edge");
    expect(list.right, greaterThanOrEqualTo(tile.right + SprRowHighlight.reach));
    await tap(find.text('a.com'));
    expect(find.text('org.two'), findsOneWidget, reason: "the site's own details: everything that used it");
    expect(find.byType(UsageDetails), findsOneWidget);
    await tap(find.text('org.two'));
    await tap(find.byTooltip('Back'));
    expect(find.text('org.two'), findsOneWidget);
    await tap(find.text('org.one'));
    expect(find.byTooltip('Back'), findsNothing, reason: 'where it began, not a step further');
    await tap(find.text('192.0.2.7'));
    expect(find.byIcon(LucideIcons.listPlus), findsOneWidget, reason: 'an address can still go to a rule');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  for (final locale in ['en', 'fa']) {
    testWidgets('what has no name is one site, and opens on its addresses, $locale', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': locale, 'usage': true})) as Harness;
      h.service.apiRev = usageApiRev;
      final now = usageSlotOf(DateTime.now());
      h.service.usageEntries.addAll([
        _entry(now, app: 'org.telegram.messenger', site: '149.154.167.51', tunnel: 's1', down: 6000),
        _entry(now, app: 'org.telegram.messenger', site: '2001:67c:4e8::a', tunnel: 's1', down: 3000),
        _entry(now, app: 'org.telegram.messenger', site: 'telegram.org', tunnel: 's1', down: 1000),
      ]);
      t.view.physicalSize = const Size(393, 1500);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 10; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
      await settle();
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      c.read(navProvider.notifier).go(Destination.statistics);
      c.read(usageByProvider.notifier).choose(UsageBy.site);
      await settle();
      await t.runAsync(() => c.read(trafficLogProvider.notifier).pull());
      await settle();
      final l = AppL10n.of(t.element(find.byType(UsageCard)));
      expect(find.text('telegram.org'), findsOneWidget);
      expect(find.text('149.154.167.51'), findsNothing);
      await t.tap(find.text(l.usageNoName));
      await settle();
      expect(find.text(l.usageAddresses), findsOneWidget);
      expect(find.text('149.154.167.51'), findsOneWidget);
      expect(find.text('2001:67c:4e8::a'), findsOneWidget);
      expect(find.descendant(of: find.byType(UsageDetails), matching: find.text('telegram.org')), findsNothing);
      await _shot('addresses_$locale');
      // An address has a way to a rule in its own details.
      await t.tap(find.text('149.154.167.51'));
      await settle();
      await t.tap(find.byTooltip(l.ruleAddTo));
      await settle();
      expect(find.text(l.ruleAddTo), findsOneWidget);
      expect(find.text(l.ruleMatchAddress), findsOneWidget);
      await t.tap(find.text(l.cancel));
      await settle();
      await t.tap(find.text(l.close));
      await settle();
      await t.tap(find.text('telegram.org'));
      await settle();
      await _shot('details_rule_$locale');
      await t.tap(find.byIcon(LucideIcons.listPlus));
      await settle();
      expect(find.text(l.ruleMatchSite), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 2));
    });
  }

  testWidgets('the details and the page with the whole list stand still, and nothing is fetched behind them', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'usage': true, 'selectedServer': 's1'})) as Harness;
    h.service.apiRev = usageApiRev;
    final now = usageSlotOf(DateTime.now());
    void use(int down) {
      h.service.usageEntries
        ..clear()
        ..addAll([for (var i = 0; i < 6; i++) _entry(now, app: 'app$i', site: 'a.com', tunnel: 's1', down: down - i)]);
    }

    use(5000);
    t.view.physicalSize = const Size(393, 1500);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle([int steps = 10]) async {
      for (var i = 0; i < steps; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    Finder amount(Type of, int bytes) => find.descendant(of: find.byType(of), matching: find.byWidgetPredicate((w) => w is TextRoller && w.text == bytesText(bytes)));
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
    await settle();
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    c.read(navProvider.notifier).go(Destination.statistics);
    await settle();
    expect(amount(UsageCard, 5000), findsWidgets);

    Future<void> stands(Type opened) async {
      expect(amount(opened, 5000), findsWidgets);
      final asked = h.service.usageAsked.length;
      await settle(120); // 12 seconds
      expect(h.service.usageAsked.length, asked, reason: 'the card behind it does not ask');
      use(9000);
      await t.runAsync(() => c.read(trafficLogProvider.notifier).pull()); // the minute's own
      await settle();
      expect(amount(opened, 5000), findsWidgets);
      expect(amount(opened, 9000), findsNothing);
    }

    await t.tap(find.descendant(of: find.byType(UsageCard), matching: find.text('app0')));
    await settle();
    await stands(UsageDetails);
    await t.tap(find.descendant(of: find.byType(UsageDetails), matching: find.text('Close')));
    await settle();
    expect(amount(UsageCard, 9000), findsWidgets, reason: 'the card goes on');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 2));
  });

  testWidgets('turned off, Statistics says so with a way to turn it on, and what was recorded can still be seen', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'statistics': false})) as Harness;
    h.service.apiRev = usageApiRev;
    t.view.physicalSize = const Size(1000, 760);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
    await settle();
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    c.read(navProvider.notifier).go(Destination.statistics);
    await settle();
    expect(find.text('Recording stopped'), findsOneWidget);
    await _shot('stats_off');
    await t.tap(find.text('Month'));
    await settle();
    expect(c.read(statsRangeProvider), StatsRange.month);
    final tabs = find.text('Week');
    final open = t.getTopLeft(tabs).dy;
    await t.tap(find.text('Turn on'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    final between = t.getTopLeft(tabs).dy;
    await settle();
    expect(between, inExclusiveRange(t.getTopLeft(tabs).dy, open), reason: 'it slides away');
    expect(c.read(prefsProvider).get(K.statistics), isTrue);
    expect(find.text('Recording stopped'), findsNothing);
    await t.tap(find.text('Week'));
    await settle();
    expect(c.read(statsRangeProvider), StatsRange.week);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 2));
  });

  testWidgets('the page lists the most used, says so, and its search finds the others', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'usage': true})) as Harness;
    h.service.apiRev = usageApiRev;
    final now = usageSlotOf(DateTime.now());
    h.service.usageEntries.addAll([for (var i = 0; i < usageListMax + 10; i++) _entry(now, app: 'a', site: 's$i.com', tunnel: 's1', down: 100000 - i)]);
    t.view.physicalSize = const Size(393, 1500);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
    await settle();
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    c.read(navProvider.notifier).go(Destination.statistics);
    c.read(usageByProvider.notifier).choose(UsageBy.site);
    await settle();
    await t.runAsync(() => c.read(trafficLogProvider.notifier).pull());
    await settle();
    await t.tap(find.text('Show all ($usageListMax+)'));
    await settle();
    final page = find.byType(UsagePage);
    expect(find.descendant(of: page, matching: find.byType(UsageTile)).evaluate().length, lessThan(60), reason: 'only the rows in view');
    await t.enterText(find.descendant(of: page, matching: find.byType(EditableText)), 's${usageListMax + 9}.com');
    await settle();
    expect(find.descendant(of: page, matching: find.byType(UsageTile)), findsOneWidget);
    await t.enterText(find.descendant(of: page, matching: find.byType(EditableText)), '');
    await settle();
    final list = find.descendant(of: page, matching: find.byType(ListView)).hitTestable().first;
    final at = t.state<ScrollableState>(find.descendant(of: list, matching: find.byType(Scrollable)).first).position;
    at.jumpTo(at.maxScrollExtent);
    await t.pump();
    at.jumpTo(at.maxScrollExtent);
    await t.pump();
    expect(find.byType(UsageLimitNote), findsOneWidget);
    // It stays as it was opened.
    final asked = h.service.usageAsked.length;
    h.service.usageEntries.add(_entry(now, app: 'a', site: 'new.com', tunnel: 's1', down: 900000));
    for (var i = 0; i < 12; i++) {
      await settle();
    }
    expect(h.service.usageAsked.length, asked);
    await t.runAsync(() => c.read(trafficLogProvider.notifier).pull());
    at.jumpTo(0);
    await settle();
    expect(find.descendant(of: page, matching: find.text('s0.com')), findsOneWidget);
    expect(find.descendant(of: page, matching: find.text('new.com')), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 2));
  });

  test('an older service is not asked', () async {
    final (h, c) = await start(prefs: {'usage': true}, rev: usageApiRev - 1);
    await c.read(trafficLogProvider.notifier).pull();
    expect(h.service.usageAsked, isEmpty);
  });

  for (final (locale, theme, size, name) in const [('en', 'light', Size(393, 1500), 'phone'), ('fa', 'dark', Size(1100, 1300), 'desktop')]) {
    testWidgets('Statistics shows what used the data, $name', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': locale, 'theme': theme, 'usage': true})) as Harness;
      h.service.apiRev = usageApiRev;
      final now = usageSlotOf(DateTime.now());
      final sites = ['googlevideo.com', 'instagram.com', '', 'github.com', 'apple.com', 'telegram.org', 'divar.ir', usageOtherSites];
      h.service.usageEntries.addAll([
        for (final (i, s) in sites.indexed)
          _entry(now, app: i.isEven ? '/Applications/Safari.app/Contents/MacOS/Safari' : 'org.telegram.messenger', site: s, tunnel: i < 3 ? 's1' : (i == 3 ? 'gone' : ''), direct: i > 3 && i < 7, pooled: i == 7, down: 900000000 ~/ (i + 1), up: 30000000 ~/ (i + 1)),
      ]);
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 10; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
      await settle();
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      c.read(navProvider.notifier).go(Destination.statistics);
      await settle();
      await t.runAsync(() => c.read(trafficLogProvider.notifier).pull());
      await settle();
      final card = find.byType(UsageCard);
      Finder text(String s) => find.descendant(of: card, matching: find.text(s));
      expect(text('Safari'), findsOneWidget);

      // An app's details: where its data went, and its path to copy.
      await t.tap(text('Safari'));
      await settle();
      final details = find.byType(UsageDetails);
      Finder detail(String s) => find.descendant(of: details, matching: find.text(s));
      expect(detail('googlevideo.com'), findsOneWidget);
      expect(detail('instagram.com'), findsNothing, reason: "another app's");
      expect(detail('/Applications/Safari.app'), findsOneWidget);
      await _shot('details_$name');
      String? copied;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
        return null;
      });
      await t.tap(find.descendant(of: details, matching: find.byTooltip(locale == 'en' ? 'Copy' : 'کپی')));
      await settle();
      expect(copied, '/Applications/Safari.app');
      await t.tap(detail(locale == 'en' ? 'Servers' : 'سرورها'));
      await settle();
      expect(detail('googlevideo.com'), findsNothing);
      expect(find.descendant(of: details, matching: find.byType(UsageTile)), findsNWidgets(2));
      // Its own time filter.
      await t.tap(find.descendant(of: details, matching: find.byType(SprSelect<StatsRange>)));
      await settle();
      await t.tap(find.text(locale == 'en' ? 'Week' : 'هفته').last);
      await settle();
      expect(c.read(statsRangeProvider), StatsRange.today, reason: 'the page keeps its range');
      expect(find.descendant(of: details, matching: find.byType(UsageTile)), findsNWidgets(2));
      await t.tap(detail(locale == 'en' ? 'Close' : 'بستن'));
      await settle();
      expect(details, findsNothing);
      final l = locale == 'en' ? ('Sites', 'Servers', 'Show all (8)', 'Deleted server') : ('سایت‌ها', 'سرورها', 'نمایش همه (8)', 'سرور حذف‌شده');
      await t.tap(text(l.$1));
      await settle();
      expect(text('googlevideo.com'), findsOneWidget);
      expect(text('divar.ir'), findsNothing);
      await _shot('usage_$name');
      expect(find.descendant(of: card, matching: find.byType(UsageTile)), findsNWidgets(5));

      // All of them, on the tab that was open, by the same range.
      await t.tap(text(l.$3));
      await settle();
      final page = find.byType(UsagePage);
      Finder all(String s) => find.descendant(of: page, matching: find.text(s));
      expect(find.descendant(of: page, matching: find.byType(UsageTile)), findsNWidgets(8));
      await _shot('all_$name');
      await t.enterText(find.descendant(of: page, matching: find.byType(EditableText)), 'DIVAR');
      await settle();
      expect(find.descendant(of: page, matching: find.byType(UsageTile)), findsOneWidget);
      expect(all('divar.ir'), findsOneWidget);
      await t.tap(all(l.$2));
      await settle();
      expect(all(locale == 'en' ? 'No matches' : 'چیزی پیدا نشد'), findsOneWidget);
      await t.enterText(find.descendant(of: page, matching: find.byType(EditableText)), '');
      await settle();
      expect(all(l.$4), findsOneWidget);
      final filter = find.descendant(of: page, matching: find.byType(SprSelect<StatsRange>));
      await t.tap(filter);
      await settle();
      await t.tap(find.text(locale == 'en' ? 'Month' : 'ماه').last);
      await settle();
      expect(c.read(statsRangeProvider), StatsRange.month);
      expect(all(l.$4), findsOneWidget);
      await t.tap(find.descendant(of: page, matching: find.byType(ToolBack)));
      await settle();
      expect(page, findsNothing);
      expect(find.byType(StatisticsPage), findsOneWidget);
      expect(text(l.$4), findsOneWidget, reason: 'the tab chosen there');

      final (options, record, clear, delete) = locale == 'en'
          ? ('Statistics options', 'Record statistics', 'Delete all statistics', 'Delete')
          : ('گزینه‌های آمار', 'ثبت آمار', 'حذف همه آمار', 'حذف');
      await t.tap(find.byTooltip(options));
      await settle();
      await _shot('options_$name');
      await t.tap(find.text(record));
      await settle();
      expect(card, findsOneWidget);
      expect(text(l.$4), findsOneWidget, reason: 'what is recorded stays until it is deleted');
      await t.tap(find.text(clear));
      await settle();
      await t.tap(find.text(delete).last);
      await settle();
      expect(find.descendant(of: card, matching: find.byType(Text)), findsNothing);
      expect(await t.runAsync(() => h.db.select(h.db.usageRows).get()), isEmpty);
      // The snapshot that tells the service is sent after a moment: it is over before the end, whatever the machine is busy with.
      for (var i = 0; i < 100 && (h.service.applied?.usage ?? true); i++) {
        await settle();
      }
      expect(h.service.applied!.usage, isFalse);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 2)); // longer than the longest wait before the stream is tried again
    });
  }
}

/// With SHOTS set and --update-goldens.
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(SplitrouteApp), matchesGoldenFile(Uri.file('$dir/$name.png')));
}
