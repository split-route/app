import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/core/widgets/dialogs.dart' show SprDialog;
import 'package:splitroute/domain/warp.dart' show WarpAccount;
import 'package:splitroute/features/more/warp_find.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/diagnosis.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/harness.dart';

/// `SHOTS=/tmp/shots` writes what the pages look like.
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

/// Lets go of the timers the app holds.
Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(() async {
    for (final (family, file) in [('Inter', 'Inter'), ('Vazirmatn', 'Vazirmatn-NL')]) {
      final f = File('assets/fonts/$file.ttf');
      if (f.existsSync()) await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  });

  Future<(Harness, ProviderContainer, Future<void> Function())> open(WidgetTester t, String lang, Size size, {Map<String, Object> prefs = const {}, bool warp = false}) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': lang, 'selectedServer': 's1', ...prefs}, warp: warp)) as Harness;
    h.service.latency['s1'] = 80;
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    Future<void> settle() async {
      for (var i = 0; i < 24; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    return (h, ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))), settle);
  }

  for (final (lang, size) in [('en', const Size(910, 652)), ('fa', const Size(390, 800))]) {
    testWidgets('the check names the first step that fails ($lang)', (t) async {
      final (h, c, settle) = await open(t, lang, size, prefs: {'vpnOn': true});
      final fa = lang == 'fa';
      c.read(navProvider.notifier).go(Destination.more);
      await settle();
      await _shot('more_$lang');
      final card = find.text(fa ? 'چرا کار نمی‌کند؟' : "Why isn't it working?");
      await Scrollable.ensureVisible(t.element(card), alignment: 0.5);
      await settle();
      await t.tap(card);
      await settle();
      await _shot('why_ok_$lang');
      final title = find.text(fa ? 'همه‌چیز کار می‌کند' : 'Everything works');
      expect(title, findsOneWidget);
      // The words are centered on the icon, and a longer sentence keeps the card's height.
      final header = find.ancestor(of: title, matching: find.byType(SprPanel)).first;
      final words = find.ancestor(of: title, matching: find.byType(Column)).first;
      final lines = [for (final e in find.descendant(of: words, matching: find.byType(Text)).evaluate()) t.getRect(find.byWidget(e.widget))];
      expect((lines.first.top + lines.last.bottom) / 2, closeTo(t.getCenter(find.descendant(of: header, matching: find.byType(Icon)).first).dy, 1));
      final height = t.getSize(header).height;
      expect(c.read(diagnosisProvider).checks.map((c) => '${c.step.name} ${c.mark.name}').join(', '),
          'service ok, internet ok, server ok, signIn ok, connection ok, warp skipped, websites ok, rules ok');

      h.service.latency['s1'] = null;
      final again = find.text(fa ? 'بررسی دوباره' : 'Check again');
      await t.tap(again);
      await settle();
      expect(find.textContaining(fa ? 'سرور شما پاسخ نمی‌دهد' : "Your server isn't answering"), findsOneWidget);
      expect(t.getSize(find.ancestor(of: find.textContaining(fa ? 'سرور شما پاسخ نمی‌دهد' : "Your server isn't answering"), matching: find.byType(SprPanel)).first).height, height);
      await _shot('why_fail_$lang');
      h.service.logLines = ['\x1B[36mINFO\x1B[0m[0005] inbound/tun[tun-in]: inbound connection to private.example:443', '\x1B[31mERROR\x1B[0m[0009] outbound/vless[${c.read(serversProvider).servers.first.name}]: timeout'];
      await t.tap(find.byTooltip(fa ? 'گزارش' : 'Report'));
      await settle();
      final text = t.widget<SelectableText>(find.byType(SelectableText)).data!;
      expect(text, contains('connection: fail (no_answer)'));
      expect(text, contains('Service log'));
      expect(text, contains('inbound connection to [hidden]'));
      expect(text, isNot(contains('private.example')));
      for (final s in c.read(serversProvider).servers) {
        expect(text, isNot(contains(s.name)));
      }
      await _shot('why_report_$lang');
      await t.tap(find.text(fa ? 'انصراف' : 'Cancel'));
      await settle();

      // A network that answers nothing, but the server does: that is a filter, not a fault.
      h.service.latency['s1'] = 80;
      h.service.network = pb.CheckNetworkResponse(network: true);
      await t.tap(again);
      await settle();
      expect(c.read(diagnosisProvider).finding?.why, 'filtered');
      // A call that breaks is a finding too, never "everything works".
      h.service.network = pb.CheckNetworkResponse(network: true, internet: true, dns: true);
      h.service.testError = GrpcError.unavailable('gone');
      await t.tap(again);
      await settle();
      expect(c.read(diagnosisProvider).finding?.why, 'service_error');
      h.service.network = pb.CheckNetworkResponse();
      await t.tap(again);
      await settle();
      expect((c.read(diagnosisProvider).finding?.why, c.read(diagnosisProvider).checks.last.mark), ('no_network', CheckMark.skipped));
      await _close(t);
    });

    testWidgets('a WARP address is searched for without the VPN, and used ($lang)', (t) async {
      final (h, c, settle) = await open(t, lang, size, prefs: {'vpnOn': true, 'warp': 'before'}, warp: true);
      final fa = lang == 'fa';
      await t.runAsync(() => c.read(secretsProvider).setWarpAccount(const WarpAccount(id: 'a', token: 'b', type: 'free', tunnel: 'masque', keys: [1])));
      final gate = StreamController<pb.WarpScanEvent>();
      addTearDown(gate.close);
      var vpnThen = true;
      h.service.scan = () {
        vpnThen = c.read(prefsProvider).get(D.vpnOn);
        return gate.stream;
      };
      late BuildContext context;
      late WidgetRef ref;
      c.read(navProvider.notifier).go(Destination.more);
      await settle();
      final overlay = t.state<NavigatorState>(find.byType(Navigator).first);
      unawaited(overlay.push(MaterialPageRoute<void>(builder: (_) => Consumer(builder: (ctx, r, _) {
        (context, ref) = (ctx, r);
        return const Material(child: SizedBox.expand());
      }))));
      await settle();
      final finished = findWarpAddress(context, ref);
      await settle();
      await _shot('find_ask_$lang');
      await t.tap(find.text(fa ? 'قطع اتصال و جستجو' : 'Disconnect and search'));
      await settle();
      expect(vpnThen, isFalse);
      gate
        ..add(pb.WarpScanEvent(done: 1, total: 40, protocol: 'h2', server: '162.159.198.2', port: 443))
        ..add(pb.WarpScanEvent(done: 2, total: 40, protocol: 'h2', server: '162.159.198.2', port: 8443, ms: 300))
        ..add(pb.WarpScanEvent(done: 3, total: 40, protocol: 'h3', server: '162.159.198.1', port: 500, ms: 120));
      await settle();
      final height = t.getSize(find.byType(SprDialog)).height;
      await _shot('find_$lang');
      await t.tap(find.text('162.159.198.2:8443'));
      await settle();
      expect(t.getSize(find.byType(SprDialog)).height, height);
      await t.tap(find.widgetWithText(SprButton, fa ? 'استفاده' : 'Use'));
      await settle();
      await finished;
      final p = c.read(prefsProvider);
      expect((p.get(K.warpProtocol), p.get(K.warpServer), p.get(K.warpPort), p.get(D.vpnOn)), ('h2', '162.159.198.2', 8443, true));

      // The service ends a search when the VPN comes up another way.
      h.service.scan = () => Stream.error(GrpcError.failedPrecondition('the search was stopped'));
      await c.read(prefsProvider.notifier).set(D.vpnOn, false);
      final second = findWarpAddress(context, ref);
      await settle();
      expect(find.text(fa ? 'جستجو متوقف شد. دوباره امتحان کنید.' : 'The search stopped. Try again.'), findsOneWidget);
      await t.tap(find.text(fa ? 'انصراف' : 'Cancel'));
      await settle();
      await second;
      expect(c.read(prefsProvider).get(D.vpnOn), isFalse, reason: 'it was off before');
      await _close(t);
    });

    testWidgets('the backup asks for a password twice ($lang)', (t) async {
      final (_, c, settle) = await open(t, lang, size);
      final fa = lang == 'fa';
      c.read(navProvider.notifier).go(Destination.general);
      await settle();
      final go = find.widgetWithText(SprButton, fa ? 'پشتیبان‌گیری' : 'Back up');
      await t.scrollUntilVisible(go, 200, scrollable: find.byType(Scrollable).last);
      await settle();
      await _shot('backup_section_$lang');
      await t.tap(go);
      await settle();
      await t.enterText(find.byType(EditableText).first, 'long enough');
      await t.tap(go.last);
      await settle();
      expect(find.text(fa ? 'گذرواژه‌ها یکسان نیستند.' : "The passwords don't match."), findsOneWidget);
      await _shot('backup_$lang');
      await _close(t);
    });
  }
}
