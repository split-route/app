import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/core/widgets/dialogs.dart';
import 'package:splitroute/domain/deep_link.dart';
import 'package:splitroute/domain/leak.dart';
import 'package:splitroute/features/more/check_page.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/link/daemon_link.dart' show lineTestApiRev;
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/deep_links.dart';
import 'package:splitroute/state/diagnosis.dart';
import 'package:splitroute/state/leak_test.dart';
import 'package:splitroute/state/leak_watch.dart';
import 'package:splitroute/state/prefs.dart';

import '../support/harness.dart';

const _own = '198.51.100.7', _exit = '185.1.2.3';

class _Probe extends LeakProbe {
  _Probe() : super(const OfflineFetcher());
  int tests = 0;

  /// What a call's server sees, test by test; the last stays.
  List<String> stunned = [_exit];
  @override
  Future<String> get(String url) async => switch (Uri.parse(url)) {
    Uri(host: 'api4.ipify.org') => '{"ip":"$_exit"}',
    Uri(path: '/id') => 'abcd1234',
    Uri(host: 'bash.ws') => '[{"ip":"192.0.2.9","country":"de","asn":"AS24940 Hetzner","type":"dns"}]',
    _ => throw const SocketException('unreachable'),
  };
  @override
  Future<void> lookup(String name) async {}
  @override
  Future<String?> stun(String host, int port) async => stunned[(tests++).clamp(0, stunned.length - 1)];
  @override
  Future<List<String>> ownIpv6() async => const [];
}

class _App {
  _App(this.t, this.native, this.probe);
  final WidgetTester t;
  final FakeNative native;
  final _Probe probe;
  late final ProviderContainer c = ProviderScope.containerOf(t.element(find.byType(Shell)));

  Future<void> wait(Duration d) async {
    for (var i = 0; i < d.inMilliseconds ~/ 500; i++) {
      await t.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> end() async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 2));
  }
}

Future<_App> _connected(WidgetTester t, {List<String> stunned = const [_exit], Map<String, Object> prefs = const {}, Size size = const Size(1000, 760)}) async {
  final native = FakeNative(), probe = _Probe()..stunned = stunned;
  final h = await t.runAsync(() => harness(native: native, prefsValues: {'selectedServer': 's1', 'locale': 'en', 'onboarded': true, ...prefs})) as Harness;
  h.service.apiRev = lineTestApiRev;
  h.service.latency['s1'] = 80;
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(() => t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
  await t.pumpWidget(ProviderScope(overrides: [...h.overrides, leakProbeProvider.overrideWithValue(probe)], child: const SplitrouteApp()));
  await t.pump(const Duration(milliseconds: 400));
  final app = _App(t, native, probe);
  app.c.listen(leakWatchProvider, (_, _) {});
  app.c.read(connectionProvider.notifier).toggle();
  await app.wait(const Duration(seconds: 4));
  expect(app.c.read(connectionProvider).phase, Phase.on);
  return app;
}

void main() {
  final dialog = find.byType(SprDialog);

  testWidgets('a leak two tests agree on is told of once, and the dialog opens the page', (t) async {
    final app = await _connected(t, stunned: [_own]);
    expect(app.probe.tests, 0, reason: 'the connection settles first');
    await app.wait(const Duration(seconds: 20));
    expect(app.probe.tests, 2);
    expect(find.descendant(of: dialog, matching: find.textContaining('Block STUN')), findsOneWidget);
    expect(app.native.notices, isEmpty, reason: 'the app is on screen');
    await t.tap(find.text('Details'));
    await app.wait(const Duration(seconds: 2));
    expect(app.c.read(navProvider).page, Destination.check);
    expect(app.c.read(lastLeakProvider)!.verdict, LeakVerdict.leak);
    // What stops it is with the leak, and not a second time under the suggestions.
    expect(find.textContaining('Blocking it can stop calls'), findsNothing);
    await t.tap(find.text('Turn on Block STUN'));
    await app.wait(const Duration(seconds: 1));
    expect(app.c.read(prefsProvider).get(K.blockStun), isTrue);
    expect(find.text('Turn on Block STUN'), findsNothing);
    // An hour later it is still there: not told of again.
    await t.pump(const Duration(hours: 1));
    await app.wait(const Duration(seconds: 20));
    expect(app.probe.tests, 4);
    expect(dialog, findsNothing);
    expect(app.c.read(lastLeakProvider)!.verdict, LeakVerdict.leak);
    await app.end();
  });

  testWidgets('not on screen: a notification with the page, taken back when the leak is gone', (t) async {
    final app = await _connected(t, stunned: [_own, _own, _exit]);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await app.wait(const Duration(seconds: 20));
    expect(app.native.notices, hasLength(1));
    expect(app.native.noticeLinks, ['splitroute://open?page=leak-test']);
    await t.pump(const Duration(hours: 1));
    await app.wait(const Duration(seconds: 20));
    expect(app.native.cancelled, ['leak']);
    expect(app.native.notices, hasLength(1));
    await app.end();
  });

  testWidgets('one that a second test does not see is not told of, and a clean test is the last one too', (t) async {
    final app = await _connected(t, stunned: [_own, _exit]);
    await app.wait(const Duration(seconds: 20));
    expect(app.probe.tests, 2);
    expect(dialog, findsNothing);
    await t.pump(const Duration(hours: 1));
    await app.wait(const Duration(seconds: 5));
    expect(app.probe.tests, 3);
    expect(app.c.read(leakProvider).done, isTrue);
    expect(app.c.read(lastLeakProvider)!.verdict, LeakVerdict.safe, reason: 'the last one, with its time');
    await app.end();
  });

  testWidgets('another server is tested too; turned off, or in proxy mode, nothing is', (t) async {
    final app = await _connected(t);
    await app.wait(const Duration(seconds: 12));
    expect(app.probe.tests, 1);
    await app.c.read(prefsProvider.notifier).set(D.selectedServer, 's2');
    await app.wait(const Duration(seconds: 80));
    expect(app.probe.tests, 2);
    await app.c.read(prefsProvider.notifier).set(K.leakWatch, false);
    await t.pump(const Duration(hours: 2));
    await app.wait(const Duration(seconds: 12));
    expect(app.probe.tests, 2);
    await app.c.read(prefsProvider.notifier).set(D.proxyMode, true);
    await app.c.read(prefsProvider.notifier).set(K.leakWatch, true);
    await app.wait(const Duration(seconds: 80));
    expect(app.probe.tests, 2);
    await app.end();
  });

  testWidgets('the check runs the steps, then the leak test; opening the page only the steps; each notice is chosen by itself', (t) async {
    final app = await _connected(t, prefs: {'leakWatch': false});
    app.c.read(navProvider.notifier).go(Destination.check);
    await app.wait(const Duration(seconds: 3));
    expect(app.c.read(diagnosisProvider).done, isTrue);
    expect(app.probe.tests, 0, reason: 'nothing outside is asked before the button');
    await t.tap(find.text('Check again'));
    await app.wait(const Duration(seconds: 5));
    expect(app.probe.tests, 1);
    if (isMacOS) {
      List<bool> on() => [for (final k in [K.serverDownNotice, K.leakWatch, K.riskNotice]) app.c.read(prefsProvider).get(k)];
      expect(on(), [true, false, true]);
      await t.tap(find.text('Unsafe server'));
      await app.wait(const Duration(seconds: 1));
      expect(on(), [true, false, false]);
      await t.tap(find.text('Leaks'));
      await t.tap(find.text('Server down'));
      await app.wait(const Duration(seconds: 1));
      expect(on(), [false, true, false]);
    }
    await app.end();
  });

  for (final size in [const Size(1000, 760), const Size(393, 852)]) {
    testWidgets('a notification\'s link opens its page once, with its switch (${size.width.toInt()} wide)', (t) async {
      final app = await _connected(t, size: size, prefs: {'leakWatch': false});
      Future<void> tap(String page) async {
        app.c.read(linkCommandProvider.notifier).set(parseCommandLink('splitroute://open?page=$page')!);
        await app.wait(const Duration(seconds: 2));
      }

      await tap('leak-test');
      await tap('security');
      expect(find.byType(CheckPage, skipOffstage: false), findsOneWidget);
      if (isMacOS) expect(find.descendant(of: find.byType(SprCard).first, matching: find.text('Leaks')), findsOneWidget, reason: 'in the first card');
      await tap('why');
      await tap('why');
      expect(find.byType(CheckPage, skipOffstage: false), findsOneWidget);
      if (isMacOS) expect(find.descendant(of: find.byType(SprCard).first, matching: find.text('Server down')), findsOneWidget, reason: 'in the first card');
      await tap('nothing');
      expect(find.byType(CheckPage), findsOneWidget);
      await app.end();
    });
  }
}
