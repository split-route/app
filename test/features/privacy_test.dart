import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/dialogs.dart' show SprDialog;
import 'package:splitroute/features/servers/share_dialog.dart';
import 'package:splitroute/features/servers/unsafe_server.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/store/database.dart' show ServersCompanion;

import '../support/harness.dart';

/// With SHOTS=/some/dir and --update-goldens, what is on screen is saved there as NAME.png, for a look at it.
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await t.pump(const Duration(milliseconds: 200));
  }
}

Future<(ProviderContainer, FakeNative, AppL10n)> _open(WidgetTester t, {Size size = const Size(1000, 800), String locale = 'en'}) async {
  final native = FakeNative();
  final h = await t.runAsync(() => harness(prefsValues: {'locale': locale, 'selectedServer': 's4'}, native: native)) as Harness;
  await t.runAsync(() => (h.db.update(h.db.servers)..where((s) => s.id.equals('s4'))).write(const ServersCompanion(options: Value('{"type":"trojan","server":"a.example","server_port":443,"password":"pw"}'))));
  await t.runAsync(() => h.repo.secrets.saveSubscriptionUrl('nord', 'http://a.example/sub'));
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
  await _settle(t);
  return (ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))), native, AppL10n.of(t.element(find.byType(Scaffold).first)));
}

Future<void> _end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(minutes: 1));
}

void main() {
  setUpAll(() async {
    if (Platform.environment['SHOTS'] == null) return;
    Future<void> font(String name, String file) => (FontLoader(name)..addFont(Future.value(ByteData.sublistView(File(file).readAsBytesSync())))).load();
    await font('Inter', 'assets/fonts/Inter.ttf');
    for (final d in Directory('${Platform.environment['HOME']}/.pub-cache/hosted/pub.dev').listSync().whereType<Directory>().where((d) => d.path.contains('lucide_icons_flutter'))) {
      for (final ttf in Directory('${d.path}/assets').listSync(recursive: true).whereType<File>().where((x) => x.path.endsWith('lucide.ttf'))) {
        await font('packages/lucide_icons_flutter/Lucide', ttf.path);
      }
    }
  });

  for (final (size, locale) in [(const Size(1000, 800), 'en'), (const Size(393, 852), 'fa')]) {
    testWidgets('the badge says why, and connecting asks: ${size.width.toInt()} $locale', (t) async {
      final (c, _, l) = await _open(t, size: size, locale: locale);
      c.read(navProvider.notifier).go(Destination.servers);
      await _settle(t);
      await _shot('servers_$locale');
      expect(find.byType(RiskBadge), findsNWidgets(2), reason: 'the server and its subscription');
      await t.ensureVisible(find.byType(RiskBadge).last);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -120)); // clear of the bottom bar
      await _settle(t);
      await t.tap(find.byType(RiskBadge).last);
      await _settle(t);
      expect(find.text(l.riskPlain), findsOneWidget);
      await t.tap(find.text(l.close));
      await _settle(t);

      c.read(connectionProvider.notifier).toggle();
      await _settle(t);
      expect(find.text(l.riskAskTitle), findsOneWidget);
      await _shot('ask_$locale');
      expect(c.read(prefsProvider).get(D.vpnOn), isFalse);
      await t.tap(find.text(l.riskAskYes));
      await _settle(t);
      expect(c.read(prefsProvider).get(D.vpnOn), isTrue);
      expect(t.takeException(), isNull);
      await _end(t);
    });

    testWidgets('the security page names what is open and turns it on: ${size.width.toInt()} $locale', (t) async {
      final (c, _, l) = await _open(t, size: size, locale: locale);
      c.read(navProvider.notifier).go(Destination.security);
      await _settle(t);
      await _shot('security_$locale');
      expect(find.text(l.secServersBad(1)), findsOneWidget);
      expect(find.text(l.secSubsBad(1)), findsOneWidget);
      expect(find.text(l.secKillBad), findsOneWidget);
      await t.ensureVisible(find.text(l.secTurnOn).first);
      await _settle(t);
      await t.tap(find.text(l.secTurnOn).first, warnIfMissed: false);
      await _settle(t);
      expect(c.read(prefsProvider).get(K.killSwitch), isTrue);
      expect(find.text(l.secKillBad), findsNothing);
      c.read(navProvider.notifier).go(Destination.more);
      await _settle(t);
      await _shot('more_$locale');
      expect(t.takeException(), isNull);
      await _end(t);
    });
  }

  testWidgets('sharing waits for the owner; what it shows is kept out of screenshots, and what it copies out of histories', (t) async {
    final (c, native, _) = await _open(t);
    final server = c.read(serversProvider).servers.firstWhere((s) => s.id == 's4');
    final context = t.element(find.byType(Shell)), ref = context as WidgetRef;

    native.owner = false;
    await t.runAsync(() => showShareServer(context, ref, server));
    await _settle(t);
    expect(find.byType(SprDialog), findsNothing);
    expect(native.ownerAsked, 1);

    native.owner = true;
    showShareServer(context, ref, server).ignore();
    await _settle(t);
    expect(find.byType(SprDialog), findsOneWidget);
    expect(native.screenSecure, isTrue);
    await t.tap(find.byIcon(LucideIcons.copy));
    await _settle(t);
    expect(native.secretsCopied.single, startsWith('trojan://'));
    Navigator.of(t.element(find.byType(SprDialog))).pop();
    await _settle(t);
    expect(native.screenSecure, isFalse);
    await _end(t);
  });
}
