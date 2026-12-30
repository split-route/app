import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/toast.dart';
import 'package:splitroute/domain/snapshot_builder.dart' show filesRev;
import 'package:splitroute/features/servers/add_flow.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/net/http.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/opened_files.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/harness.dart';
import 'ovpn_import_test.dart' show settle;

const _json = '{"outbounds":[{"tag":"Pasted","type":"vless","server":"a.example.net","server_port":443}]}';

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())));
    await inter.load();
  });

  Future<ProviderContainer> open(WidgetTester t, FakeNative native, {Fetcher? fetcher, void Function(FakeService)? service}) async {
    final h = await t.runAsync(() => harness(seeded: false, native: native, fetcher: fetcher)) as Harness;
    service?.call(h.service);
    t.view.physicalSize = const Size(1100, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
    await t.pump(const Duration(milliseconds: 500));
    return ProviderScope.containerOf(t.element(find.byType(Shell)));
  }

  Future<List<String>> names(WidgetTester t, ProviderContainer c) async =>
      [for (final r in (await t.runAsync(() => c.read(repoProvider).servers()))!) r.name];

  Future<void> close(WidgetTester t) async {
    await t.pump(const Duration(seconds: 40));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  }

  Future<void> paste(WidgetTester t) async {
    // The shell follows the theme's platform, which a test sets to Android.
    final mod = defaultTargetPlatformIsApple(t.element(find.byType(Shell))) ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;
    await t.sendKeyDownEvent(mod);
    await t.sendKeyEvent(LogicalKeyboardKey.keyV);
    await t.sendKeyUpEvent(mod);
    await settle(t);
  }

  void clipboard(WidgetTester t, String? text) {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async => call.method == 'Clipboard.getData' && text != null ? {'text': text} : null);
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  }

  testWidgets('several files: every valid one is added with no sign-in dialog, and the others are listed', (t) async {
    final c = await open(t, FakeNative());
    final dir = (await t.runAsync(() => Directory.systemTemp.createTemp('files')))!;
    addTearDown(() => dir.deleteSync(recursive: true));
    final paths = [
      (File('${dir.path}/office.ovpn')..writeAsStringSync('client\nremote vpn.example.net 1194\nauth-user-pass\n')).path,
      (File('${dir.path}/broken.conf')..writeAsStringSync('hello')).path,
      // OpenVPN's extension on Linux.
      (File('${dir.path}/home.conf')..writeAsStringSync('client\nremote home.example.net 1194\n')).path,
    ];
    c.read(openedFilesProvider.notifier).add(paths);
    await settle(t);
    expect(find.text('Import 3 files?'), findsOneWidget);
    expect(await names(t, c), isEmpty, reason: 'opened files are asked about first');
    await t.tap(find.text('Import'));
    await settle(t);
    await settle(t); // three files, each with its own file and database work
    expect(find.text('User name'), findsNothing);
    expect(await names(t, c), ['office', 'home']);
    expect((await t.runAsync(() => c.read(repoProvider).servers()))!.first.needsAuth, isTrue, reason: 'asked for when it connects');
    expect(find.text('2 servers added'), findsOneWidget);
    expect(find.textContaining('broken.conf: '), findsOneWidget);
    await close(t);
  });

  testWidgets('one OpenVPN file opened with the app shows its own dialog', (t) async {
    final c = await open(t, FakeNative());
    final dir = (await t.runAsync(() => Directory.systemTemp.createTemp('files')))!;
    addTearDown(() => dir.deleteSync(recursive: true));
    c.read(openedFilesProvider.notifier).add([(File('${dir.path}/office.ovpn')..writeAsStringSync('client\nremote vpn.example.net 1194\nauth-user-pass\n')).path]);
    await settle(t);
    expect(find.text('Import an OpenVPN profile'), findsOneWidget);
    expect(find.text('User name'), findsOneWidget);
    expect(await names(t, c), isEmpty);
    await close(t);
  });

  testWidgets("another VPN client's file asks for its password, shows what it holds, and is saved with its sign-in", (t) async {
    final c = await open(t, FakeNative(), service: (s) => s
      ..apiRev = filesRev
      ..files = {
        '': pb.Nodes(needsPassword: true),
        'right': pb.Nodes(
          signed: true,
          nodes: [
            pb.Node(name: 'Office', protocol: 'ikev1', server: 'vpn.example.net:500', options: utf8.encode('{"type":"ikev1-client","server":"vpn.example.net","pre_shared_key":"k"}'), username: 'ali', password: 'pw'),
            pb.Node(name: 'Lab', protocol: 'openvpn', server: 'lab.example.net:1194', options: utf8.encode('client\nremote lab.example.net 1194\nauth-user-pass\n')),
          ],
          skipped: [pb.Skipped(label: 'Old', reason: 'L2TP is not supported')],
        ),
      });
    final dir = (await t.runAsync(() => Directory.systemTemp.createTemp('files')))!;
    addTearDown(() => dir.deleteSync(recursive: true));
    c.read(openedFilesProvider.notifier).add([(File('${dir.path}/office.mobileconfig')..writeAsStringSync('<plist/>')).path]);
    await settle(t);
    expect(find.text('Certificate password'), findsOneWidget);
    Future<void> type(String password) async {
      await t.enterText(find.byType(EditableText).last, password);
      await t.pump();
      await t.tap(find.text('Open'));
      await settle(t);
    }

    await type('wrong');
    expect(find.text('the certificate password is wrong'), findsOneWidget);
    await type('right');
    expect(find.text('IKEv1 · vpn.example.net:500'), findsOneWidget);
    expect(find.text('Old: L2TP is not supported'), findsOneWidget);
    expect(find.textContaining('does not check who signed it'), findsOneWidget);
    expect(await names(t, c), isEmpty, reason: 'nothing is saved before the person agrees');
    await t.tap(find.text('Import'));
    // Two servers, each with its own database work: the dialog closes when both are saved.
    for (var i = 0; i < 10 && find.text('Import').evaluate().isNotEmpty; i++) {
      await settle(t);
    }
    expect(await names(t, c), ['Office', 'Lab']);
    final rows = (await t.runAsync(() => c.read(repoProvider).servers()))!;
    final s = c.read(secretsProvider).serverSecret(rows.first.id)!;
    expect((s.username, s.password, rows.first.needsAuth), ('ali', 'pw', true));
    expect(rows.first.options, isNot(contains('"k"')));
    await close(t);
  });

  testWidgets('paste imports the clipboard on the Servers page, but not from a text field or on another page', (t) async {
    final c = await open(t, FakeNative());
    clipboard(t, _json);
    c.read(navProvider.notifier).go(Destination.routing);
    await t.pump(const Duration(milliseconds: 500));
    await paste(t);
    expect(await names(t, c), isEmpty);

    c.read(navProvider.notifier).go(Destination.servers);
    await t.pump(const Duration(milliseconds: 500));
    await paste(t);
    expect(await names(t, c), ['Pasted']);
    expect(find.text('Imported from the clipboard.'), findsOneWidget);

    // The search field, there once a server is.
    await t.tap(find.byType(EditableText).first);
    await t.pump();
    await paste(t);
    expect(await names(t, c), ['Pasted'], reason: 'the field pastes');
    await close(t);
  });

  testWidgets('a QR image copied in Finder wins over its file name', skip: !canReadQrClipboard, (t) async {
    final native = FakeNative()..qr = [_json];
    final c = await open(t, native);
    clipboard(t, 'code.png');
    await paste(t);
    expect(await names(t, c), ['Pasted']);
    native.qr = const [];
    await paste(t);
    expect(find.text('No QR code was found in the image.'), findsOneWidget);
    expect(await names(t, c), ['Pasted']);
    await close(t);
  });

  testWidgets('a QR code selected on the screen is imported; without the permission the way to it is shown', skip: !canReadQrScreen, (t) async {
    final native = FakeNative()..screenDenied = true;
    final c = await open(t, native);
    Future<void> scan() async {
      unawaited(showAddFromQr(t.element(find.byType(Shell)), t.element(find.byType(Shell)) as WidgetRef));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.text('QR code on the screen'));
      await settle(t);
    }

    await scan();
    expect(find.text('Allow screen recording'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await settle(t);
    native
      ..screenDenied = false
      ..screenQr = [_json];
    await scan();
    expect(await names(t, c), ['Pasted']);
    expect(find.text('Added from the QR code.'), findsOneWidget);
    await close(t);
  });

  testWidgets('a toast with work behind it stays until the work ends, a failure too', (t) async {
    await open(t, FakeNative());
    final work = Completer<void>();
    showToast(t.element(find.byType(Shell)), 'Working', until: work.future);
    await t.pump(const Duration(seconds: 30));
    expect(find.text('Working'), findsOneWidget);
    work.completeError('no');
    await settle(t);
    expect(find.text('Working'), findsNothing);
    await close(t);
  });

  testWidgets('a pasted subscription link says it is being fetched until the answer comes; a failure opens its dialog', (t) async {
    final gate = Completer<void>();
    final c = await open(t, FakeNative(), fetcher: _SlowFetcher(gate.future));
    clipboard(t, 'https://sub.example.net/abc');
    c.read(navProvider.notifier).go(Destination.servers);
    await t.pump(const Duration(milliseconds: 500));
    await paste(t);
    await t.pump(const Duration(seconds: 5));
    expect(find.text('Fetching the subscription…'), findsOneWidget);
    gate.complete();
    await settle(t);
    expect(find.text('Fetching the subscription…'), findsNothing);
    expect(find.text('Imported from the clipboard.'), findsNothing);
    expect(find.text('https://sub.example.net/abc'), findsOneWidget, reason: 'the dialog has the address');
    await close(t);
  });
}

/// Answers 404, but only once [gate] is done.
class _SlowFetcher extends OfflineFetcher {
  const _SlowFetcher(this.gate);
  final Future<void> gate;
  @override
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress, bool allowHttp = false}) async {
    await gate;
    return super.get(url);
  }
}
