// Every page at the sizes and text scales the app is used at (pages_test.dart has the usual ones), what a finger can tap, and what the
// keyboard can reach. `SHOTS=/some/dir` with `--update-goldens` also draws the pages.
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/theme/colors.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/core/widgets/dialogs.dart';
import 'package:splitroute/core/widgets/swipe_actions.dart';
import 'package:splitroute/features/routing/rule_dialogs.dart' show showAddRule;
import 'package:splitroute/features/servers/file_import.dart' show showFileImport;
import 'package:splitroute/features/servers/server_dialogs.dart' show showAddManually;
import 'package:splitroute/features/servers/server_form_view.dart' show ServerFormController, ServerFormView;
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/fonts.dart';
import '../support/harness.dart';

const _mainPages = [Destination.home, Destination.servers, Destination.routing, Destination.statistics, Destination.more, Destination.general, Destination.advanced, Destination.about];

/// Another VPN client's file with all that its dialog can show.
Future<void> _importFile(BuildContext context) => showFileImport(context, '/tmp/office.mobileconfig', const [], pb.Nodes(
      signed: true,
      nodes: [
        pb.Node(name: 'Office', protocol: 'ikev1', server: 'vpn.example.net:500', warning: 'The server offers only old ciphers, which can be broken.'),
        pb.Node(name: 'A laboratory with a name that is longer than its row', protocol: 'openvpn', server: 'laboratory.example.net:1194'),
      ],
      skipped: [pb.Skipped(label: 'Old', reason: 'L2TP is not supported')],
    ));

Future<void> _importLocked(BuildContext context) => showFileImport(context, '/tmp/office.mobileconfig', const [], pb.Nodes(needsPassword: true));

Future<void> _deprecatedType(BuildContext context) {
  final form = ServerFormController('ikev1', const {});
  return showAppDialog<void>(context, (_) => SprDialog(title: 'IKEv1', width: 520, actions: const [], child: ServerFormView(controller: form)));
}

void main() {
  setUpAll(loadAppFonts);

  Future<ProviderContainer> open(WidgetTester t, Size size, {String locale = 'en', String theme = 'dark', double scale = 1}) async {
    final onError = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!'${d.exception}'.startsWith("Warning: This application's locale")) onError!(d);
    };
    addTearDown(() => FlutterError.onError = onError);
    final h = await t.runAsync(() => harness(prefsValues: {'theme': theme, 'locale': locale, 'selectedServer': 's1', 'vpnOn': true, 'killSwitch': true})) as Harness;
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    return ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
  }

  Future<void> settle(WidgetTester t, [int n = 5]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 4)));
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> end(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  }

  Future<void> shot(String name) async {
    if (Platform.environment['SHOTS'] case final dir?) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
  }

  for (final (size, scale, theme) in const [
    (Size(360, 740), 1.0, 'light'),
    (Size(852, 393), 1.0, 'dark'),
    (Size(800, 1280), 1.0, 'light'),
    (Size(1280, 800), 1.0, 'dark'),
    (Size(1600, 1000), 1.0, 'light'),
    (Size(393, 852), 1.3, 'dark'),
    (Size(393, 852), 2.0, 'dark'),
    (Size(950, 640), 1.3, 'light'),
  ]) {
    for (final locale in ['en', 'fa']) {
      final name = '${locale}_${size.width.toInt()}x${size.height.toInt()}_$scale';
      testWidgets('every page fits: $name', (t) async {
        final c = await open(t, size, locale: locale, theme: theme, scale: scale);
        await settle(t, 10);
        final wrong = <String>[];
        for (final page in Destination.values) {
          c.read(navProvider.notifier).go(page);
          await settle(t);
          if (t.takeException() case final e?) wrong.add('${page.name}: ${'$e'.split('\n').first}');
          await shot('${name}_${page.name}');
        }
        c.read(navProvider.notifier).go(Destination.routing);
        for (final (what, dialog) in [('add_rule', showAddRule), ('add_server', showAddManually), ('import_file', _importFile), ('import_locked', _importLocked), ('deprecated_type', _deprecatedType)]) {
          unawaited(dialog(t.element(find.byType(Shell))));
          await settle(t);
          if (t.takeException() case final e?) wrong.add('$what: ${'$e'.split('\n').first}');
          await shot('${name}_$what');
          Navigator.of(t.element(find.byType(Shell)), rootNavigator: true).pop();
          await settle(t);
        }
        expect(wrong, isEmpty);
        await end(t);
      });
    }
  }

  testWidgets("a phone's diagnosis says what it found across the card, not one letter to a line", (t) async {
    final c = await open(t, const Size(393, 852));
    await settle(t, 10);
    c.read(navProvider.notifier).go(Destination.check);
    await settle(t, 10);
    final card = t.getRect(find.byType(SprCard).first);
    final title = t.getRect(find.descendant(of: find.byType(SprCard).first, matching: find.byType(SprFadeText)).first);
    final button = t.getRect(find.widgetWithText(SprButton, 'Check again'));
    expect(title.height, lessThan(40), reason: 'one line');
    expect(button.top, greaterThan(title.bottom));
    expect(button.width, greaterThan(card.width / 3));
    await end(t);
  });

  testWidgets('a finger has 44 by 44 for everything that can be tapped', (t) async {
    final c = await open(t, const Size(393, 852));
    await settle(t, 10);
    final small = <String>{};
    for (final page in _mainPages) {
      c.read(navProvider.notifier).go(page);
      await settle(t);
      for (final e in find.byType(SprPressable).evaluate()) {
        final w = e.widget as SprPressable;
        // What is in a row that is tapped as a whole needs no room of its own.
        if (w.onTap == null || (e.findAncestorWidgetOfExactType<SprSwitch>()?.inRow ?? false)) continue;
        final size = e.size!;
        if (size.width < 44 || size.height < 44) small.add('${page.name}: ${w.semanticLabel ?? w.tooltip ?? _textIn(e)} $size');
      }
    }
    expect(small, isEmpty);
    await end(t);
  });

  testWidgets('what the keyboard is on has a ring', (t) async {
    final strategy = FocusManager.instance.highlightStrategy;
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => FocusManager.instance.highlightStrategy = strategy);
    final c = await open(t, const Size(950, 640));
    await settle(t, 10);
    final plain = <String>{};
    for (final page in Destination.values) {
      c.read(navProvider.notifier).go(page);
      await settle(t);
      for (final e in find.byType(SprPressable).evaluate().toList()) {
        if (!e.mounted) continue;
        final w = e.widget as SprPressable;
        // The actions a swipe uncovers are in the row's menu too.
        if (w.onTap == null || e.findAncestorWidgetOfExactType<SprSwipeActions>() != null && w.semanticLabel != null && _under(e, 'SprSwipeAction')) continue;
        final inner = find.descendant(of: find.byElementPredicate((x) => x == e), matching: find.byType(GestureDetector));
        if (inner.evaluate().isEmpty) continue;
        final node = Focus.of(inner.evaluate().first);
        if (!node.canRequestFocus) continue;
        node.requestFocus();
        await t.pump();
        await t.pump(const Duration(milliseconds: 20));
        if (!e.mounted || !node.hasPrimaryFocus) continue;
        final accent = e.c.accent;
        final ring = find.descendant(
          of: find.byElementPredicate((x) => x == e),
          matching: find.byWidgetPredicate((x) => x is DecoratedBox && x.position == DecorationPosition.foreground && x.decoration is BoxDecoration && ((x.decoration as BoxDecoration).border as Border?)?.top.color == accent),
        );
        if (ring.evaluate().isEmpty) plain.add('${page.name}: ${w.semanticLabel ?? w.tooltip ?? _textIn(e)}');
      }
    }
    expect(plain, isEmpty);
    await end(t);
  });
}

bool _under(Element e, String type) {
  var found = false;
  e.visitAncestorElements((a) {
    found = found || a.widget.runtimeType.toString().startsWith('_$type') || a.widget.runtimeType.toString() == type;
    return !found && a.widget is! SprSwipeActions;
  });
  return found;
}

String _textIn(Element e) => find.descendant(of: find.byElementPredicate((x) => x == e), matching: find.byType(Text)).evaluate().map((x) => (x.widget as Text).data).whereType<String>().join(' ');
