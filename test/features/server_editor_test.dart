import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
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

    // The tabs of a VLESS server, and its fields.
    // Only the chosen tab shows its name; the others are icons.
    expect(find.text('Connection'), findsWidgets);
    expect(find.byIcon(LucideIcons.route), findsOneWidget);
    expect(find.byIcon(LucideIcons.shield), findsWidgets);
    expect(find.byIcon(LucideIcons.braces), findsOneWidget);
    expect(find.text('UUID'), findsOneWidget);
    expect(find.text('Address'), findsOneWidget);

    // Type a new address, save: the importer saw it, the key the form does not show survived.
    final address = find.byWidgetPredicate((w) => w is EditableText && w.controller.text == 'a.example').first;
    await t.enterText(address, 'b.example');
    await t.pump();
    await t.tap(find.text('Save'));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(milliseconds: 500));
    final row = (await t.runAsync(repo.servers))!.first;
    expect(jsonDecode(row.options), isNot(contains('uuid')), reason: 'the credential is in the secure store, not the database');
    final saved = jsonDecode(repo.secrets.withCredentials(row.id, row.protocol, row.options)) as Map<String, dynamic>;
    expect(saved['server'], 'b.example');
    expect(saved['unshown_key'], {'keep': 1});
    expect(saved['uuid'], 'u-1');
    // The test that follows a save waits for the service to have the change, then for the connection it turns on.
    await t.pump(const Duration(seconds: 40));

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
  });
}
