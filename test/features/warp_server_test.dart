import 'dart:io';

import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/core/widgets/dialogs.dart' show SprDialog;
import 'package:splitroute/domain/snapshot_builder.dart' show autoMembers;
import 'package:splitroute/features/servers/server_row.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/state/warp.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/harness.dart';

/// `SHOTS=/tmp/shots` writes what the dialogs look like (see shots_test.dart).
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/warp_server_$name.png'));
}

void main() {
  for (final (what, key, error) in [('its license key', 'aaaaaaaa-bbbbbbbb-cccccccc', null), ('no license key', '', null), ('a key that is refused', 'aaaaaaaa-bbbbbbbb-cccccccc', GrpcError.invalidArgument('no'))]) {
    testWidgets('a restored WARP with $what is set up by connecting, with nothing asked', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en', 'selectedServer': 's1', 'warp': 'after'}, warp: true)) as Harness;
      h.service
        ..apiRev = 48
        ..warpLicenseError = error;
      await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      Future<void> settle() async {
        for (var i = 0; i < 24; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      final secrets = c.read(secretsProvider);
      await t.runAsync(() => secrets.setOther('warp.license', key));
      c.read(connectionProvider.notifier).toggle();
      // Until it is done, however busy the computer is; what is expected says when it never is.
      for (var i = 0; i < 10 && (h.service.applied?.warp.keys.isEmpty ?? true); i++) {
        await settle();
      }
      expect((secrets.warpAccount?.license, secrets.all['warp.license']), (error == null ? key : '', null));
      expect(c.read(prefsProvider).get(D.vpnOn), isTrue);
      expect(h.service.applied!.warp.keys, isNotEmpty);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 1));
    });
  }

  testWidgets('WARP set around a server with no account can be left out', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'fa', 'selectedServer': 's1', 'warp': 'before'})) as Harness;
    t.view.physicalSize = const Size(390, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    Future<void> settle() async {
      for (var i = 0; i < 24; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    c.read(connectionProvider.notifier).toggle();
    await settle();
    expect(c.read(prefsProvider).get(D.vpnOn), isFalse, reason: 'never without WARP unless that is chosen');
    await t.tap(find.text('بدون WARP'));
    await settle();
    expect((c.read(prefsProvider).get(D.vpnOn), c.read(prefsProvider).get(K.warp)), (true, ''));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  });

  setUpAll(() async {
    for (final (family, file) in [('Inter', 'Inter'), ('Vazirmatn', 'Vazirmatn-NL')]) {
      final f = File('assets/fonts/$file.ttf');
      if (f.existsSync()) await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  });

  late Harness h;
  late ProviderContainer c;
  Future<Future<void> Function()> open(WidgetTester t, {Map<String, Object> prefs = const {}, bool seeded = false, bool warp = true, double width = 1100}) async {
    h = await t.runAsync(() => harness(prefsValues: prefs, seeded: seeded, warp: warp)) as Harness;
    h.service.apiRev = 48;
    t.view.physicalSize = Size(width, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    c.listen(warpTitleProvider, (_, _) {});
    Future<void> settle() async {
      for (var i = 0; i < 24; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    return settle;
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  }

  Finder button(String text) => find.descendant(of: find.byType(SprDialog), matching: find.widgetWithText(SprButton, text));

  for (final (lang, width) in [('en', 1100.0), ('fa', 390.0)]) {
    testWidgets('WARP as the only server: asked for an account once, the license names it WARP+ ($lang)', (t) async {
      final settle = await open(t, prefs: {'locale': lang}, width: width);
      final fa = lang == 'fa';
      final go = fa ? 'می‌پذیرم و ادامه' : 'Agree and continue', key = fa ? 'کلید مجوز' : 'License key';
      c.read(navProvider.notifier).go(Destination.servers);
      await settle();
      expect(find.byType(ServerRow), findsOneWidget);
      await _shot('page_$lang');

      c.read(connectionProvider.notifier).toggle();
      await settle();
      expect(find.byType(SprDialog), findsOneWidget);
      expect((c.read(prefsProvider).get(D.vpnOn), h.service.warpAsked.length), (false, 0));
      await _shot('setup_$lang');
      await t.tap(button(fa ? 'انصراف' : 'Cancel'));
      await settle();
      expect((find.byType(SprDialog).evaluate().length, c.read(prefsProvider).get(D.vpnOn)), (0, false));

      // A wrong key is not sent; one that is refused leaves the free account, and the next try makes no other.
      c.read(connectionProvider.notifier).toggle();
      await settle();
      await t.tap(find.text(key));
      await settle();
      await t.enterText(find.descendant(of: find.byType(SprDialog), matching: find.byType(TextField)), 'nonsense');
      await t.tap(button(go));
      await settle();
      expect(h.service.warpAsked, isEmpty);
      await _shot('wrong_$lang');
      await t.enterText(find.descendant(of: find.byType(SprDialog), matching: find.byType(TextField)), 'aaaaaaaa-bbbbbbbb-ccccWXYZ');
      await t.tap(button(go));
      await settle();
      // Until it is connected, however busy the computer is; what is expected says when it never is.
      for (var i = 0; i < 10 && c.read(connectionProvider).phase != Phase.on; i++) {
        await settle();
      }
      expect(h.service.warpAsked, ['//masque/', 'dev1/tok/masque/aaaaaaaa-bbbbbbbb-ccccWXYZ']);
      expect(c.read(connectionProvider).phase, Phase.on);
      expect((h.service.applied!.selected, h.service.applied!.tunnels.single.warp.keys.join(), h.service.applied!.hasWarp()), ('warp', '123', false));
      expect(h.service.applied!.tunnels.single.name, 'WARP+');
      expect(c.read(serversProvider).selected!.name, 'WARP+\u200E');

      // Its edit dialog is WARP's settings and account.
      fa ? await t.longPress(find.byType(ServerRow)) : await t.tap(find.byType(ServerRow), buttons: kSecondaryButton);
      await settle();
      expect(find.text(fa ? 'هم‌رسانی و خروجی' : 'Share & export'), findsNothing);
      await t.tap(find.text(fa ? 'ویرایش سرور' : 'Edit server').last);
      await settle();
      expect(find.descendant(of: find.byType(SprDialog), matching: find.textContaining('WXYZ')), findsOneWidget);
      await _shot('edit_$lang');
      final remove = find.widgetWithText(SprButton, fa ? 'حذف مجوز' : 'Remove license');
      await t.ensureVisible(remove);
      await t.tap(remove);
      await settle();
      await t.tap(remove.last);
      await settle();
      expect(c.read(serversProvider).selected!.name, 'WARP');
      await end(t);
    });
  }

  testWidgets('choosing WARP while another server is connected asks first, and Cancel keeps the server', (t) async {
    final settle = await open(t, seeded: true, prefs: {'selectedServer': 's1', 'vpnOn': true, 'warp': 'after'});
    expect(h.service.applied!.tunnels.map((x) => x.id), isNot(contains('warp')));
    await t.runAsync(() => c.read(serversProvider.notifier).select('warp'));
    await settle();
    await t.tap(button('Cancel'));
    await settle();
    expect(c.read(prefsProvider).get(D.selectedServer), 's1');

    h.service.warpError = const GrpcError.unavailable('x');
    await t.runAsync(() => c.read(serversProvider.notifier).select('warp'));
    await settle();
    await t.tap(button('Agree and continue'));
    await settle();
    expect(find.textContaining("Couldn't reach Cloudflare"), findsOneWidget);
    expect(c.read(prefsProvider).get(D.selectedServer), 's1');
    h.service.warpError = null;
    await t.tap(button('Agree and continue'));
    await settle();
    expect((h.service.applied!.selected, h.service.applied!.hasWarp()), ('warp', false), reason: 'WARP is not put around itself');

    // Back on another server WARP is around that one, and the WARP server is left out: one device, one connection.
    await t.runAsync(() => c.read(serversProvider.notifier).select('s1'));
    await settle();
    expect((h.service.applied!.selected, h.service.applied!.hasWarp()), ('s1', true));
    expect(h.service.applied!.tunnels.map((x) => x.id), isNot(contains('warp')));
    await end(t);
  });

  testWidgets('a new app has no server; a license key given on the WARP page adds WARP+', (t) async {
    final settle = await open(t, warp: false);
    c.read(navProvider.notifier).go(Destination.servers);
    await settle();
    expect(find.text('Add your first server'), findsOneWidget);
    c.read(navProvider.notifier).go(Destination.warp);
    await settle();
    final license = find.widgetWithText(SprButton, 'Use a license key');
    await t.tap(license);
    await settle();
    await _shot('license');
    await t.tap(button('Cancel'));
    await settle();
    expect((c.read(serversProvider).servers.length, h.service.warpAsked.length), (0, 0));
    await t.tap(license);
    await settle();
    await t.enterText(find.descendant(of: find.byType(SprDialog), matching: find.byType(TextField)), 'aaaaaaaa-bbbbbbbb-ccccWXYZ');
    await t.tap(button('Agree and continue'));
    // The account is saved to the disk, which takes as long as the computer needs.
    for (var i = 0; i < 20 && find.byType(SprDialog).evaluate().isNotEmpty; i++) {
      await settle();
    }
    await settle();
    expect(find.byType(SprDialog), findsNothing);
    expect((c.read(serversProvider).servers.single.name, c.read(prefsProvider).get(K.warp)), ('WARP+\u200E', ''));
    expect(license, findsNothing);
    await end(t);
  });

  for (final (name, lang, size) in [('window', 'en', const Size(910, 652)), ('smallest', 'fa', const Size(880, 640)), ('phone', 'fa', const Size(390, 844))]) {
    testWidgets('the welcome of the WARP page fits without scrolling, whichever place it shows ($name)', (t) async {
      final settle = await open(t, warp: false, prefs: {'locale': lang, 'theme': 'dark'});
      t.view.physicalSize = size;
      c.read(navProvider.notifier).go(Destination.warp);
      await settle();
      for (final (i, place) in (lang == 'fa' ? ['به‌تنهایی', 'بعد از سرور', 'قبل از سرور'] : ['On its own', 'After server', 'Before server']).indexed) {
        await t.tap(find.text(place).last);
        await settle();
        final page = t.stateList<ScrollableState>(find.byType(Scrollable)).where((s) => s.position.axis == Axis.vertical && find.descendant(of: find.byWidget(s.widget), matching: find.text(place)).evaluate().isNotEmpty);
        expect(page.map((s) => s.position.maxScrollExtent), everyElement(0));
        expect(page, isNotEmpty);
        await _shot('welcome_${name}_$i');
      }
      await end(t);
    });
  }

  testWidgets('keys WARP as the server is refused with are replaced', (t) async {
    final settle = await open(t);
    c.listen(warpRepairProvider, (_, _) {});
    await t.runAsync(() => c.read(warpProvider.notifier).create());
    c.read(connectionProvider.notifier).toggle();
    await settle();
    expect((c.read(connectionProvider).phase, h.service.warpAsked.length), (Phase.on, 1));
    h.service.measured = pb.LatencyStatus(tunnel: 'warp', down: true);
    await t.pump(const Duration(minutes: 1));
    await settle();
    expect(h.service.warpAsked, ['//masque/', 'dev1/tok/masque/']);
    await end(t);
  });

  test('another server is the one to begin with; WARP removed can be put back', () async {
    final h = await harness(seeded: false, warp: true);
    final c = ProviderContainer(overrides: h.overrides);
    addTearDown(c.dispose);
    c.listen(serversProvider, (_, _) {});
    final repo = c.read(repoProvider);
    await repo.addServer(name: 'Mine', protocol: 'vless', options: '{}');
    await pumpEventQueue();
    expect(c.read(serversProvider).selected!.name, 'Mine');
    expect(await c.read(serversProvider.notifier).remove('warp'), isNull);
    await pumpEventQueue();
    expect(c.read(serversProvider).servers.single.name, 'Mine');
    await repo.addWarp();
    await pumpEventQueue();
    expect([for (final s in c.read(serversProvider).servers) s.name], ['Mine', 'WARP']);
  });

  test('Auto starts from one of its own servers, never from WARP', () async {
    final h = await harness(warp: true, prefsValues: {'selectedServer': 'warp'});
    final c = ProviderContainer(overrides: h.overrides);
    addTearDown(c.dispose);
    await c.read(serversProvider.notifier).selectAuto(null);
    expect(c.read(prefsProvider).get(D.selectedServer), 'h1');
    expect(autoMembers(await c.read(repoProvider).servers(), null).map((s) => s.id), isNot(contains('warp')));
  });
}
