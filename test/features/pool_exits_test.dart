import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/dialogs.dart' show SprDialog;
import 'package:splitroute/core/widgets/flag_icon.dart' show SprFlagIcon;
import 'package:splitroute/features/home/home_widgets.dart' show DetailRow;
import 'package:splitroute/store/database.dart' show ServersCompanion;
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'package:text_roller/text_roller.dart';

import '../support/harness.dart';

pb.ExitInfo _exit(String ip, String country) => pb.ExitInfo(ip: ip, country: country);

Future<Harness> _home(WidgetTester t, {Map<String, pb.ExitInfo> exits = const {}, List<String> pool = const ['s1', 's2', 's3'], Map<String, Object> prefs = const {}, String? rename, String strategy = 'sticky'}) async {
  final h = await t.runAsync(() async {
    final h = await harness(prefsValues: {'selectedServer': 's1', 'vpnOn': true, if (pool.isNotEmpty) 'autoGroup': 'nord', ...prefs});
    if (pool.isNotEmpty) {
      await h.repo.ensureAutoModes('nord');
      await h.repo.chooseAutoMode((await h.repo.autoModes()).firstWhere((m) => m.mode.strategy == strategy).mode.id);
    }
    if (rename != null) await (h.db.update(h.db.servers)..where((s) => s.id.equals('s1'))).write(ServersCompanion(name: Value(rename)));
    return h;
  }) as Harness;
  if (pool.isNotEmpty) {
    h.service
      ..autoCurrent = 's1'
      ..autoPool = pool;
  }
  h.service.exits.addAll(exits);
  t.view.physicalSize = const Size(1100, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
  await _settle(t);
  return h;
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 25; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(minutes: 1));
}

DetailRow _row(WidgetTester t, String label) => t.widgetList<DetailRow>(find.byType(DetailRow)).firstWhere((r) => r.label == label);

/// With SHOTS=/some/dir and --update-goldens, what is on screen is saved there as NAME.png, for a look at it.
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

void main() {
  setUpAll(() async => (FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())))).load());

  testWidgets('a pool that leaves from several countries shows their flags, and lists the addresses with their servers', (t) async {
    await _home(t, pool: ['s1', 's2', 's3', 's4'], exits: {'s1': _exit('192.0.2.1', 'DE'), 's2': _exit('192.0.2.1', 'DE'), 's3': _exit('192.0.2.3', 'NL'), 's5': _exit('192.0.2.5', 'FI')});
    final row = _row(t, 'Exit IP address');
    expect(row.value, '2 IPs');
    expect(row.flags, ['🇩🇪', '🇳🇱']);
    await _shot('home_pool');
    await t.tap(find.text('Exit IP address'));
    await _settle(t);
    await _shot('exits');
    final dialog = find.byType(SprDialog);
    Finder there(String s) => find.descendant(of: dialog, matching: find.text(s));
    for (final s in ['192.0.2.1', 'Frankfurt 01', 'Frankfurt 02', '192.0.2.3', 'Amsterdam 01', 'Not known yet', 'Stockholm 01', 'Auto Balanced', 'Connections are split by site: each site stays on one server.']) {
      expect(there(s), findsOneWidget, reason: s);
    }
    expect(there('192.0.2.5'), findsNothing, reason: 'not in the active set');
    await _end(t);
  });

  testWidgets('more than three countries show three flags and how many others there are', (t) async {
    const countries = ['DE', 'NL', 'FI', 'GB', 'FR'];
    final ids = [for (var i = 1; i <= countries.length; i++) 's$i'];
    await _home(t, pool: ids, exits: {for (final (i, id) in ids.indexed) id: _exit('192.0.2.${i + 1}', countries[i])});
    final row = find.byWidgetPredicate((w) => w is DetailRow && w.label == 'Exit IP address');
    expect(t.widget<DetailRow>(row).value, '5 IPs');
    expect(find.descendant(of: row, matching: find.byType(SprFlagIcon)), findsNWidgets(3));
    final hidden = find.descendant(of: row, matching: find.text('+2'));
    expect(hidden, findsOneWidget);
    final count = find.descendant(of: row, matching: find.byType(TextRoller));
    final flags = find.descendant(of: row, matching: find.byType(SprFlagIcon));
    expect(t.getTopRight(count).dx, lessThan(t.getTopLeft(flags.first).dx), reason: 'the count comes first');
    expect(t.getCenter(flags.last).dx, lessThan(t.getCenter(hidden).dx));
    await _shot('home_many_countries');
    await _end(t);
  });

  testWidgets('the list says when the servers take turns instead', (t) async {
    await _home(t, strategy: 'round_robin', exits: {'s1': _exit('192.0.2.1', 'DE'), 's3': _exit('192.0.2.3', 'NL')});
    await t.tap(find.text('Exit IP address'));
    await _settle(t);
    final dialog = find.byType(SprDialog);
    for (final s in ['Round Robin', 'Each new connection goes to the next server, so one site can use several.']) {
      expect(find.descendant(of: dialog, matching: find.text(s)), findsOneWidget, reason: s);
    }
    await _end(t);
  });

  testWidgets('several addresses in one country show one of them and how many more', (t) async {
    await _home(t, exits: {'s1': _exit('192.0.2.1', 'DE'), 's2': _exit('192.0.2.2', 'DE'), 's3': _exit('192.0.2.3', 'DE')});
    final row = _row(t, 'Exit IP address');
    expect((row.value, row.more), ('192.0.2.1', 2));
    expect(row.flags, isEmpty);
    expect(find.text('+2'), findsOneWidget);
    await _shot('home_one_country');
    await _end(t);
  });

  testWidgets('a pool whose servers share one address shows it, to copy', (t) async {
    await _home(t, exits: {for (final id in ['s1', 's2', 's3']) id: _exit('192.0.2.1', 'DE')});
    final row = _row(t, 'Exit IP address');
    expect((row.value, row.more, row.trailing), ('192.0.2.1', 0, null));
    String? copied;
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await t.tap(find.text('Exit IP address'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(SprDialog), findsNothing);
    expect(copied, '192.0.2.1');
    await _end(t);
  });

  testWidgets('a pool with no address known yet says that it varies; behind WARP it has the one of WARP', (t) async {
    await _home(t);
    expect(_row(t, 'Exit IP address').value, startsWith('Varies'));
    await _end(t);
    await _home(t, prefs: {'warp': 'after'}, exits: {'s1': _exit('192.0.2.1', 'DE')});
    expect(_row(t, 'Exit IP address').value, '185.1.2.3', reason: "not the server's own");
    await _end(t);
  });

  testWidgets('a server name that does not fit is cut, not made smaller', (t) async {
    const long = 'A very long server name that has no room in the card';
    await _home(t, pool: const [], rename: long);
    await _shot('home_long');
    final name = find.descendant(of: find.byType(DetailRow), matching: find.text(long));
    expect(t.widget<Text>(name).overflow, TextOverflow.ellipsis);
    final fitted = t.renderObject<RenderBox>(name);
    final shown = MatrixUtils.transformRect(fitted.getTransformTo(null), Offset.zero & fitted.size);
    expect(shown.height, moreOrLessEquals(fitted.size.height, epsilon: 0.5), reason: 'at its own size');
    expect(find.descendant(of: find.byType(DetailRow), matching: find.byType(TextRoller)), findsWidgets, reason: 'one that fits rolls');
    await _end(t);
  });
}
