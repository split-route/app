import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart' show SprSwitch;
import 'package:splitroute/core/widgets/dialogs.dart' show SprDialog;
import 'package:splitroute/core/widgets/page_scaffold.dart' show SprToggleRow;
import 'package:splitroute/domain/builtin_rules.dart';
import 'package:splitroute/features/home/home_widgets.dart' show HomeAlert;
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:splitroute/native/installed_apps.dart';
import 'package:splitroute/net/http.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/automation.dart';
import 'package:splitroute/state/background.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/state/threats.dart';
import 'package:splitroute/store/database.dart' show RulesCompanion;
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/harness.dart';

const _malware = '/Users/x/Downloads/Updater.app/Contents/MacOS/Updater';
const _chrome = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

/// With SHOTS=/some/dir and --update-goldens, what is on screen is saved there as NAME.png, for a look at it.
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

class _Sets implements Fetcher {
  final asked = <String>[];
  @override
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress, bool allowHttp = false}) async {
    asked.add('$url');
    return FetchResult(200, Uint8List.fromList([1]), const {});
  }
}

/// Fails until there is a [gate], then stands halfway through the first of the five lists until it opens.
class _Flaky implements Fetcher {
  int tries = 0;
  Completer<void>? gate;
  @override
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress, bool allowHttp = false}) async {
    if (!'$url'.contains('/sing-box/')) throw const FetchError('not a list');
    if (!'$url'.contains('/domain/malware')) return FetchResult(200, Uint8List.fromList([1]), const {});
    tries++;
    if (gate == null) throw const FetchError('offline');
    progress?.call(.5);
    await gate!.future;
    return FetchResult(200, Uint8List.fromList([1]), const {});
  }
}

class _App {
  _App(this.t, this.h, this.native);
  final WidgetTester t;
  final Harness h;
  final FakeNative native;
  late final ProviderContainer c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
  AppL10n get l => AppL10n.of(t.element(find.byType(Scaffold).first));

  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await t.pump(const Duration(milliseconds: 300));
    }
  }

  /// The service reports [app]'s request to [site].
  Future<void> blocked(String id, String site, {String app = _malware, int count = 1, String network = 'tcp', String protocol = 'tls', String address = '203.0.113.7', int port = 443}) async {
    final now = Int64(DateTime.now().millisecondsSinceEpoch);
    h.service.threats
      ..removeWhere((b) => b.id == id)
      ..add(pb.BlockedRequest(id: id, network: network, host: site, address: address, protocol: protocol, port: port, app: app, rule: 'list', list: 'Threat protection', count: Int64(count), firstMs: now, lastMs: now));
    await t.runAsync(() => c.read(syncProvider.notifier).sync.poll());
    await settle();
  }

  Future<void> end() async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  }
}

Future<_App> _open(WidgetTester t, {Map<String, Object> prefs = const {}, Size size = const Size(1000, 800)}) async {
  final native = FakeNative();
  final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en', ...prefs}, native: native)) as Harness;
  // Its lists are there.
  await t.runAsync(() => (h.db.update(h.db.rules)..where((r) => r.builtin.equals('threats'))).write(RulesCompanion(fetchedAt: Value(DateTime.now()))));
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  addTearDown(() => t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
  await t.pumpWidget(ProviderScope(overrides: [
    ...h.overrides,
    trafficAppsProvider.overrideWith((ref) async => const []),
    signatureProvider.overrideWith((ref, path) async => (by: path == _chrome ? 'Google LLC (EQHXZ8M8AV)' : null)),
  ], child: const SplitrouteApp()));
  final app = _App(t, h, native);
  app.c.listen(threatWatchProvider, (_, _) {}); // main() holds it
  await app.settle();
  return app;
}

void main() {
  setUpAll(() async {
    if (Platform.environment['SHOTS'] == null) return;
    Future<void> font(String name, String file) => (FontLoader(name)..addFont(Future.value(ByteData.sublistView(File(file).readAsBytesSync())))).load();
    await font('Inter', 'assets/fonts/Inter.ttf');
    for (final f in Directory('assets/fonts').listSync().whereType<File>()) {
      if (f.path.contains('Vazirmatn')) await font('Vazirmatn', f.path);
    }
    for (final d in Directory('${Platform.environment['HOME']}/.pub-cache/hosted/pub.dev').listSync().whereType<Directory>().where((d) => d.path.contains('lucide_icons_flutter'))) {
      for (final ttf in Directory('${d.path}/assets').listSync(recursive: true).whereType<File>().where((x) => x.path.endsWith('lucide.ttf'))) {
        await font('packages/lucide_icons_flutter/Lucide', ttf.path);
      }
    }
  });

  for (final (locale, size) in [('en', const Size(1000, 800)), ('en', const Size(393, 852)), ('fa', const Size(393, 852))]) {
    testWidgets('in the app: a dialog names the program, and the page has it, $locale ${size.width.toInt()}', (t) async {
      final tag = '${locale}_${size.width.toInt()}';
      final app = await _open(t, prefs: {'locale': locale}, size: size);
      await app.blocked('1', 'bad.example', count: 3);
      final box = find.widgetWithText(SprDialog, app.l.threatAlertTitle);
      expect(box, findsOneWidget);
      expect(find.textContaining(app.l.threatAlert('Updater', 'bad.example')), findsOneWidget);
      expect(find.byType(HomeAlert), findsNothing);
      expect(app.native.notices, isEmpty, reason: 'the person is here');
      await _shot('threat_dialog_$tag');
      await t.tap(find.descendant(of: box, matching: find.text(app.l.details)));
      await app.settle();
      expect(find.text('Updater'), findsOneWidget);
      expect(find.textContaining(app.l.threatAttempts(3)), findsOneWidget);
      await _shot('threat_page_$tag');
      await t.ensureVisible(find.text('Updater'));
      await t.pump();
      await t.tap(find.text('Updater'));
      await app.settle();
      expect(find.text(_malware), findsOneWidget);
      if (Platform.isMacOS) expect(find.text(app.l.threatUnsigned), findsOneWidget);
      expect(find.text(app.l.threatAdviceProgram), findsOneWidget);
      await _shot('threat_details_$tag');
      await t.tap(find.text(app.l.threatAllow));
      await app.settle();
      expect(find.text(app.l.ruleAddTo), findsWidgets);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1));
      expect(app.h.service.applied, isNotNull);
    });
  }

  testWidgets('closed, the dialog stays away, and one that came meanwhile gets the next; off, there is none, now or when turned on', (t) async {
    final app = await _open(t);
    final box = find.widgetWithText(SprDialog, app.l.threatAlertTitle);
    await app.blocked('1', 'bad.example');
    await app.blocked('2', 'worse.example', app: '/tmp/other');
    expect(box, findsOneWidget, reason: 'one at a time');
    await t.tap(find.text(app.l.close));
    await app.settle();
    expect(find.textContaining(app.l.threatAlert('other', 'worse.example')), findsOneWidget);
    await t.tap(find.text(app.l.close));
    await app.settle();
    expect(box, findsNothing);
    await app.blocked('1', 'bad.example', count: 5);
    expect(box, findsNothing, reason: 'told of already');
    await app.c.read(prefsProvider.notifier).set(K.threatNotice, false);
    await app.blocked('3', 'bad.example', app: '/tmp/third');
    expect(box, findsNothing);
    expect(app.c.read(threatsProvider).value, hasLength(3));
    if (!Platform.isMacOS) return app.end(); // no notifications elsewhere, so no switch for them
    app.c.read(navProvider.notifier).go(Destination.threats);
    await app.settle();
    await t.tap(find.descendant(of: find.widgetWithText(SprToggleRow, app.l.threatsNotify), matching: find.byType(SprSwitch)));
    await app.settle();
    expect(app.c.read(prefsProvider).get(K.threatNotice), isTrue);
    expect(box, findsNothing);
    await app.end();
  });

  testWidgets('the details say how it was asked for, and a ping by what it is', (t) async {
    final app = await _open(t, prefs: {'threatNotice': false});
    await app.blocked('1', 'bad.example');
    await app.blocked('2', '', app: '', network: 'icmp', protocol: '', address: '203.0.113.9', port: 0);
    app.c.read(navProvider.notifier).go(Destination.threats);
    await app.settle();
    await t.tap(find.text('Updater'));
    await app.settle();
    expect(find.text('203.0.113.7'), findsOneWidget);
    expect(find.text('TCP · TLS'), findsOneWidget);
    await t.tap(find.text(app.l.close));
    await app.settle();
    await t.tap(find.text(app.l.connPing));
    await app.settle();
    expect(find.text(app.l.connPingApp), findsOneWidget);
    expect(find.text('ICMP · ${app.l.connPing}'), findsOneWidget);
    await app.end();
  });

  testWidgets('macOS starts the closed app for a threat only while the rule blocks and the person wants to be told', (t) async {
    if (!Platform.isMacOS) return;
    final app = await _open(t);
    expect(app.native.threatWake, isTrue);
    await t.runAsync(() => app.c.read(prefsProvider.notifier).set(K.threatNotice, false));
    await app.settle();
    expect(app.native.threatWake, isFalse);
    await t.runAsync(() => app.c.read(prefsProvider.notifier).set(K.threatNotice, true));
    await t.runAsync(() => app.c.read(rulesProvider.notifier).setEnabled(app.c.read(threatRuleProvider)!.id, false));
    await app.settle();
    expect(app.native.threatWake, isFalse);
    await app.end();
  });

  // On the real clock: what the app was started for waits for the service and the database.
  test('started for a threat, the app tells of it before it goes', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final native = FakeNative();
    final h = await harness(prefsValues: {'locale': 'en'}, native: native);
    final now = Int64(DateTime.now().millisecondsSinceEpoch);
    h.service.threats.add(pb.BlockedRequest(id: '1', network: 'tcp', host: 'bad.example', port: 443, app: _malware, rule: 'list', count: Int64(1), firstMs: now, lastMs: now));
    final c = ProviderContainer(overrides: [...h.overrides, backgroundProvider.overrideWith(() => BackgroundNotifier(true))]);
    addTearDown(c.dispose);
    int? told;
    native.onEnd = () => told = native.notices.where((n) => n.$2.contains('Updater')).length; // and one of a subscription that ends
    c.listen(threatWatchProvider, (_, _) {});
    c.listen(automationProvider, (_, _) {});
    await c.read(automationProvider.notifier).update();
    expect(told, 1, reason: 'the notice comes before the end');
  });

  testWidgets('cleared, it does not come back with what the service still has', (t) async {
    final app = await _open(t, prefs: {'threatNotice': false});
    await app.blocked('1', 'bad.example');
    app.c.read(navProvider.notifier).go(Destination.threats);
    await app.settle();
    await t.tap(find.text(app.l.testHistoryClear));
    await app.settle();
    await t.tap(find.text(app.l.delete));
    await app.settle();
    expect(find.text(app.l.testHistoryClear), findsNothing);
    await app.settle();
    // As after a restart of the app: nothing is remembered of what was saved.
    app.c.invalidate(threatWatchProvider);
    await app.settle();
    await t.runAsync(() => app.c.read(syncProvider.notifier).sync.poll());
    await app.settle();
    expect(app.c.read(threatsProvider).value, isEmpty);
    await app.blocked('1', 'bad.example', count: 2);
    expect(app.c.read(threatsProvider).value!.single.attempts, 2, reason: 'it goes on');
    await app.end();
  });

  testWidgets('out of the app: one notification for a program, however many sites, none for a browser or when they are off', (t) async {
    final app = await _open(t);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await app.blocked('0', 'link.example', app: _chrome);
    expect(app.native.notices, isEmpty);
    await app.blocked('1', 'bad.example');
    await app.blocked('2', 'worse.example');
    await app.blocked('1', 'bad.example', count: 9);
    expect(app.native.notices, [('Threat blocked', 'Blocked Updater from reaching bad.example, a known threat.')]);
    expect(app.c.read(threatsProvider).value, hasLength(3), reason: 'all are kept');
    await app.c.read(prefsProvider.notifier).set(K.threatNotice, false);
    await app.blocked('3', 'bad.example', app: '/tmp/other');
    expect(app.native.notices, hasLength(1));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await app.settle();
    await app.end();
  });

  testWidgets('a browser is only named in passing', (t) async {
    final app = await _open(t);
    await app.blocked('1', 'link.example', app: _chrome);
    expect(find.byType(SprDialog), findsNothing);
    expect(app.c.read(threatWatchProvider)?.site, 'link.example');
    await app.end();
  });

  testWidgets('the page says when its lists are not there yet', (t) async {
    final app = await _open(t);
    await t.runAsync(() => (app.h.db.update(app.h.db.rules)..where((r) => r.builtin.equals('threats'))).write(const RulesCompanion(fetchedAt: Value(null))));
    app.c.read(navProvider.notifier).go(Destination.threats);
    await app.settle();
    expect(find.text(app.l.threatsNoLists), findsOneWidget);
    await app.end();
  });

  testWidgets('a failed list is tried again after 30 seconds, then 2 minutes, and the page shows how far it is', (t) async {
    final fetcher = _Flaky();
    final h = await t.runAsync(() => harness(fetcher: fetcher, prefsValues: {'locale': 'en', 'onboarded': true})) as Harness;
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    final app = _App(t, h, FakeNative());
    await app.settle();
    app.c.read(navProvider.notifier).go(Destination.threats);
    await app.settle();
    unawaited(app.c.read(rulesProvider.notifier).setEnabled(app.c.read(threatRuleProvider)!.id, true));
    await app.settle();
    expect(fetcher.tries, 1);
    expect(find.textContaining(app.l.threatsRetrying), findsOneWidget);
    await t.pump(const Duration(seconds: 31));
    await app.settle();
    expect(fetcher.tries, 2);
    await t.pump(const Duration(seconds: 60));
    await app.settle();
    expect(fetcher.tries, 2);
    fetcher.gate = Completer();
    await t.pump(const Duration(seconds: 61));
    await app.settle();
    expect(fetcher.tries, 3);
    expect(find.textContaining(app.l.threatsRetrying), findsNothing);
    expect(find.text(app.l.threatsDownloading('10%')), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    fetcher.gate!.complete();
    await app.settle();
    expect(app.c.read(threatRuleProvider)!.fetchedAt, isNotNull);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await app.end();
  });

  for (final auto in [true, false]) {
    test('its lists are fetched ${auto ? 'with the other rules' : 'once with automatic updates off, and no other rule'}', () async {
      final fetcher = _Sets();
      final h = await harness(prefsValues: {'ruleAutoUpdate': auto}, fetcher: fetcher, seeded: false);
      final c = ProviderContainer(overrides: h.overrides);
      addTearDown(c.dispose);
      c.listen(rulesProvider, (_, _) {});
      for (var i = 0; i < 2; i++) {
        await c.read(automationProvider.notifier).tick();
      }
      expect(fetcher.asked, [...BuiltinRule.threats.ruleSets!, if (auto) ...countryRuleSets(defaultCountry)]);
    });
  }
}
