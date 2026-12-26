import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/core/widgets/controls.dart';
import 'package:splitroute/features/servers/server_editor.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())));
    await inter.load();
  });

  testWidgets('the server editor shows the protocol\'s fields, saves what was typed through the importer, and keeps the rest', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'selectedServer': 's1'}, seeded: false)) as Harness;
    final repo = ProviderContainer(overrides: [...h.overrides]).read(repoProvider);
    // A VLESS server with a key the form does not show.
    final opts = {'type': 'vless', 'server': 'a.example', 'server_port': 443, 'uuid': 'u-1', 'tls': {'enabled': true, 'server_name': 'a.example'}, 'unshown_key': {'keep': 1}};
    await t.runAsync(() => repo.addServer(name: 'Alpha', protocol: 'vless', options: jsonEncode(opts)));
    t.view.physicalSize = const Size(1100, 900);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
    await t.pump(const Duration(milliseconds: 500));
    final c = ProviderScope.containerOf(t.element(find.byType(Shell)));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 300));
    final server = c.read(serversProvider).servers.first;
    unawaited(showEditServer(t.element(find.byType(Shell)), server));
    for (var i = 0; i < 3; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await t.pump(const Duration(milliseconds: 300));
    }

    // Everything of a VLESS server is on one page.
    expect([for (final s in ['Server', 'Transport', 'Security', 'Network']) find.text(s).evaluate().isNotEmpty], everyElement(isTrue));
    // The network is a dropdown; a choice shows its own fields, and the JSON follows.
    final network = find.widgetWithText(SprSelect<String>, 'TCP');
    await t.ensureVisible(network);
    await t.pump();
    await t.tap(network);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('gRPC').last);
    await t.pump(const Duration(milliseconds: 300));
    await t.ensureVisible(find.text('Edit as JSON'));
    await t.pump();
    await t.tap(find.text('Edit as JSON'));
    await t.pump(const Duration(milliseconds: 300));
    final json = find.byWidgetPredicate((w) => w is EditableText && w.controller.text.contains('"grpc"'));
    expect(json, findsOneWidget);
    // Text that is not JSON keeps the editor on it; put right, what was typed is in the form.
    final text = t.widget<EditableText>(json).controller.text;
    await t.enterText(json, '{');
    await t.tap(find.text('Edit as form'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Edit as form'), findsOneWidget);
    await t.enterText(find.byWidgetPredicate((w) => w is EditableText && w.controller.text == '{'), text.replaceFirst('"u-1"', '"u-2"'));
    await t.tap(find.text('Edit as form'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('UUID'), findsOneWidget);
    expect(find.text('Address'), findsOneWidget);

    // A failed test says so on its button, and its reason is brought into sight.
    h.service.testError = const GrpcError.unavailable('connection refused');
    await t.tap(find.text('Latency test'));
    for (var i = 0; i < 4; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.widgetWithText(SprButton, 'Failed').hitTestable(), findsOneWidget);
    expect(find.text('connection refused').hitTestable(), findsOneWidget);
    h.service.testError = null;

    // Type a new address, save: the importer saw it, the key the form does not show survived.
    final address = find.byWidgetPredicate((w) => w is EditableText && w.controller.text == 'a.example').first;
    await t.enterText(address, 'b.example');
    await t.pump();
    await t.tap(find.text('Save'));
    // The save goes on only while the test pumps, so the store is asked once the dialog has closed.
    for (var i = 0; i < 40 && find.text('Edit as JSON').evaluate().isNotEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Edit as JSON'), findsNothing);
    final row = (await t.runAsync(repo.servers))!.first;
    expect(jsonDecode(row.options), isNot(contains('uuid')), reason: 'the credential is in the secure store, not the database');
    final saved = jsonDecode(repo.secrets.withCredentials(row.id, row.protocol, row.options)) as Map<String, dynamic>;
    expect(saved['server'], 'b.example');
    expect(saved['unshown_key'], {'keep': 1});
    expect((saved['uuid'], (saved['transport'] as Map)['type']), ('u-2', 'grpc'));
    // The test that follows a save waits for the service to have the change, then for the connection it turns on.
    await t.pump(const Duration(seconds: 40));

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
  });
}
