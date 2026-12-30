import 'dart:async';
import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/core/widgets/dialogs.dart' show SprDialog;
import 'package:splitroute/core/widgets/page_scaffold.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/state/warp.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/harness.dart';

/// `SHOTS=/tmp/shots` writes what the page looks like (see shots_test.dart).
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/warp_$name.png'));
}

void main() {
  setUpAll(() async {
    for (final (family, file) in [('Inter', 'Inter'), ('Vazirmatn', 'Vazirmatn-NL')]) {
      final f = File('assets/fonts/$file.ttf');
      if (f.existsSync()) await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  });

  for (final (lang, width) in [('en', 1100.0), ('fa', 390.0)]) {
    testWidgets('WARP begins with its welcome, has the settings of its place, and reaches the service ($lang)', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': lang, 'selectedServer': 's1', 'vpnOn': true})) as Harness;
      h.service.apiRev = 48;
      t.view.physicalSize = Size(width, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      Future<void> settle() async {
        for (var i = 0; i < 12; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      // What writes the account to the disk takes as long as the computer needs. Only settle() lets it finish: awaiting it would hang.
      Future<void> until(bool Function() done) async {
        await settle();
        for (var i = 0; i < 20 && !done(); i++) {
          await settle();
        }
        expect(done(), isTrue, reason: 'it never ended');
      }

      await settle();
      final fa = lang == 'fa';
      c.read(navProvider.notifier).go(Destination.more);
      await settle();
      await _shot('more_$lang');
      c.read(navProvider.notifier).go(Destination.warp);
      await settle();
      await _shot('off_$lang');
      final after = find.text(fa ? 'بعد از سرور' : 'After server'), before = find.text(fa ? 'قبل از سرور' : 'Before server');
      final port = find.text(fa ? 'پورت' : 'Port');
      String pref() => c.read(prefsProvider).get(K.warp);

      // Before there is an account: what WARP is for, and the ways to begin.
      expect((after.evaluate().length, find.text(fa ? 'خاموش' : 'Off').evaluate().length), (1, 0));
      await t.ensureVisible(find.widgetWithText(SprButton, fa ? 'ساخت حساب رایگان' : 'Create free account'));
      await t.pump();
      expect(h.service.warpAsked, isEmpty, reason: 'nothing is made before the person agrees');
      await t.tap(find.widgetWithText(SprButton, fa ? 'ساخت حساب رایگان' : 'Create free account'));
      await until(() => c.read(serversProvider).servers.any((s) => s.id == 'warp'));
      expect((pref(), c.read(serversProvider).servers.any((s) => s.id == 'warp')), ('', true));
      await _shot('ready_$lang');
      await t.tap(after);
      await settle();
      expect((pref(), h.service.warpAsked.join(' ')), ('after', '//masque/'));
      expect(port, findsNothing);
      expect(h.service.applied?.warp.after, isTrue);
      await _shot('after_$lang');

      await t.tap(before);
      await settle();
      expect((pref(), h.service.warpAsked.length), ('before', 1), reason: 'the same account');
      expect(port, findsOneWidget);
      expect(h.service.applied?.warp.after, isFalse);
      await _shot('before_$lang');

      // The other tunnel needs other keys. What Cloudflare refuses changes nothing.
      final warp = c.read(warpProvider.notifier);
      Future<(WarpFailure, String)?> run(Future<(WarpFailure, String)?> change) async {
        var over = false;
        change.whenComplete(() => over = true).ignore();
        await until(() => over);
        return change;
      }

      h.service.warpError = const GrpcError.unavailable('x');
      expect((await run(warp.setProtocol('wireguard')))?.$1, WarpFailure.unreachable);
      expect(c.read(prefsProvider).get(K.warpProtocol), 'h2');
      h.service.warpError = const GrpcError.invalidArgument('x');
      expect((await run(warp.setLicense('bad')))?.$1, WarpFailure.license);
      h.service.warpError = null;
      expect(await run(warp.setProtocol('wireguard')), isNull);
      await settle();
      expect(h.service.warpAsked.last, 'dev1/tok/wireguard/');
      expect((h.service.applied?.warp.protocol, c.read(secretsProvider).warpAccount?.tunnel), ('wireguard', 'wireguard'));
      expect(await run(warp.setLicense('good')), isNull);
      await settle();
      expect(find.text('WARP+\u200E'), findsNothing, reason: "Cloudflare's word goes before what was kept");
      h.service.warpSays = pb.WarpInfoResponse(type: 'limited', quota: Int64(24600000000), used: Int64(1500000000), devices: 3, createdMs: Int64(1798100000000));
      expect(await run(warp.setLicense('aaaaaaaa-bbbbbbbb-ccccWXYZ')), isNull);
      await settle();
      expect(find.text('WARP+\u200E'), findsOneWidget);
      for (final s in ['24.6 GB', '1.50 GB', fa ? '3 دستگاه' : '3 devices']) {
        expect(find.textContaining(s), findsOneWidget);
      }
      expect(find.textContaining('WXYZ'), findsOneWidget);
      expect(find.textContaining('ccccWXYZ'), findsNothing);
      expect(find.text(fa ? 'حساب جدید' : 'New account'), findsNothing);
      await _shot('license_$lang');

      // Opened again, the page has what was said last at once, and then the new answer.
      final late = h.service.warpInfoGate = Completer();
      c.read(navProvider.notifier).go(Destination.more);
      await settle();
      c.read(navProvider.notifier).go(Destination.warp);
      await settle();
      expect((c.read(warpInfoProvider).isLoading, find.textContaining(fa ? '3 دستگاه' : '3 devices').evaluate().length, find.textContaining('24.6 GB').evaluate().length), (true, 1, 1));
      late.complete(h.service.warpSays.deepCopy()..devices = 4);
      h.service.warpInfoGate = null;
      await settle();
      expect(find.textContaining(fa ? '4 دستگاه' : '4 devices'), findsOneWidget);

      // Without the key: a new free account, and the key gets this device's place back.
      final remove = find.widgetWithText(SprButton, fa ? 'حذف مجوز' : 'Remove license');
      await t.ensureVisible(remove);
      await settle();
      await t.tap(remove);
      await settle();
      h.service.warpSays = pb.WarpInfoResponse(type: 'free', devices: 1, createdMs: Int64(1798100000000));
      await t.tap(find.descendant(of: find.byType(SprDialog), matching: remove));
      await until(() => h.service.warpRemoved.isNotEmpty);
      expect((h.service.warpAsked.last, h.service.warpRemoved.join()), ('//wireguard/', 'dev1/tok'));
      expect((c.read(secretsProvider).warpAccount?.license, find.text('WARP+\u200E').evaluate().length), ('', 0));
      expect(c.read(savedWarpInfoProvider)?.type, 'free', reason: 'nothing of the old account is kept');
      expect(find.text(fa ? 'حساب جدید' : 'New account'), findsOneWidget);
      expect(find.text(fa ? 'دادهٔ WARP+\u200E' : 'WARP+ data'), findsNothing, reason: 'a free account has none');
      await _shot('free_$lang');

      // Progress is on the control that asked, not in the card at the top.
      for (final (label, change) in [(fa ? 'حساب جدید' : 'New account', warp.renew), ('WireGuard', () => warp.setProtocol('h2'))]) {
        final gate = h.service.warpGate = Completer<void>();
        final going = change();
        await settle();
        if (label == 'WireGuard') {
          expect(t.widget<SprButton>(find.widgetWithText(SprButton, label)).busy, isTrue);
        } else {
          final row = find.ancestor(of: find.text(label), matching: find.byType(SprFormRow));
          expect(find.descendant(of: row, matching: find.byType(CircularProgressIndicator)), findsOneWidget);
          expect(t.widget<SprFormRow>(row).onTap, isNull, reason: 'one at a time');
        }
        expect(find.textContaining(fa ? 'در حال پرسیدن' : 'Asking'), findsNothing);
        await _shot('busy_${label == 'WireGuard' ? 'protocol' : 'renew'}_$lang');
        gate.complete();
        expect(await run(going), isNull);
      }
      expect(find.byWidgetPredicate((w) => w is SprButton && w.busy), findsNothing);

      await t.tap(find.text(fa ? 'خاموش' : 'Off').first);
      await settle();
      expect((pref(), h.service.applied?.hasWarp()), ('', false));

      // Its server was deleted: it can be put back. Removing WARP takes everything, and starts over.
      await t.runAsync(() => c.read(repoProvider).removeServer('warp'));
      await settle();
      await t.ensureVisible(find.widgetWithText(SprButton, fa ? 'افزودن' : 'Add').last);
      await t.pump();
      await _shot('missing_$lang');
      await t.tap(find.widgetWithText(SprButton, fa ? 'افزودن' : 'Add').last);
      await settle();
      expect(c.read(serversProvider).servers.any((s) => s.id == 'warp'), isTrue);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1));
    });
  }

  testWidgets('a service without WARP is not asked to use it', (t) async {
    final h = await t.runAsync(harness) as Harness;
    h.service.apiRev = 47;
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await t.pump(const Duration(seconds: 1));
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    c.read(navProvider.notifier).go(Destination.warp);
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    await t.ensureVisible(find.text('Create free account'));
    await t.pump();
    await t.tap(find.text('Create free account'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byType(SprDialog), findsNothing);
    expect(find.textContaining('newer service'), findsOneWidget);
    expect(h.service.warpAsked, isEmpty);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });
}
