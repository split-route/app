import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/app_log.dart';
import 'package:splitroute/core/widgets/page_scaffold.dart';
import 'package:splitroute/domain/log_line.dart';
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:splitroute/state/app_state.dart';

import '../support/harness.dart';

/// `SHOTS=/tmp/shots` writes what the pages look like.
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

String _line(String level, int s, String text) => '\x1B[36m$level\x1B[0m[${'$s'.padLeft(4, '0')}] $text';

void main() {
  setUpAll(() async {
    final icons = '${Platform.environment['HOME']}/.pub-cache/hosted/pub.dev/lucide_icons_flutter-4.0.5/assets/lucide.ttf';
    for (final (family, file) in [('Inter', 'assets/fonts/Inter.ttf'), ('Vazirmatn', 'assets/fonts/Vazirmatn-NL.ttf'), ('Menlo', '/System/Library/Fonts/Menlo.ttc'), ('packages/lucide_icons_flutter/Lucide', icons)]) {
      final f = File(file);
      if (f.existsSync()) await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())))).load();
    }
  });

  for (final (lang, theme, size) in [('en', 'light', const Size(1000, 700)), ('en', 'dark', const Size(393, 852)), ('fa', 'light', const Size(393, 852))]) {
    final name = '${lang}_${size.width.toInt()}';
    testWidgets('the logs are filtered, held, cleared, and scrubbed before they leave ($name)', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': lang, 'theme': theme, 'selectedServer': 's1'})) as Harness;
      final l = lookupAppL10n(Locale(lang));
      h.service.logLines = [
        for (var i = 0; i < 60; i++) _line('INFO', i, 'inbound/tun[tun-in]: inbound connection to site$i.example:443'),
        _line('WARN', 61, 'dns: bad question size: 0'),
        _line('ERROR', 62, 'connection: open connection to private.example:443 using outbound/vless[Frankfurt 01]: i/o timeout'),
      ];
      // The wide one is a service from before the times.
      final timed = size.width < 600, start = DateTime.now().subtract(const Duration(minutes: 5));
      void times() => h.service.logTimes = [if (timed) for (var i = 0; i < h.service.logLines.length; i++) start.add(Duration(seconds: i)).millisecondsSinceEpoch];
      times();
      AppLog.instance
        ..clear()
        ..add('from the app');
      addTearDown(AppLog.instance.clear);
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
      Future<void> settle() async {
        for (var i = 0; i < 24; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 3)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      c.read(navProvider.notifier).go(Destination.advanced);
      await settle();
      final row = find.widgetWithText(SprFormRow, l.logs);
      await t.scrollUntilVisible(row, 300, scrollable: find.descendant(of: find.byType(SprPageScaffold).last, matching: find.byType(Scrollable)).first);
      await settle();
      await _shot('logs_row_$name');
      await t.tap(row);
      await settle();
      final last = find.textContaining('private.example', findRichText: true), first = find.textContaining('site0.example', findRichText: true);
      expect(last.hitTestable(), findsOneWidget, reason: 'the newest line is in sight');
      await _shot('logs_$name');

      expect(find.textContaining('from the app', findRichText: true), timed ? findsOneWidget : findsNothing, reason: 'by its time, where the others have one');
      expect(find.text(l.logsTimes), timed ? findsNothing : findsOneWidget);

      // Scrolled up, the lines hold still while new ones come.
      await t.drag(find.byType(ListView), const Offset(0, 300));
      await settle();
      // One that is in sight: how many lines fit depends on the machine's fonts.
      final seen = find.textContaining(RegExp(r'site\d+\.example'), findRichText: true).hitTestable();
      final site = RegExp(r'site\d+\.example').stringMatch(t.widget<RichText>(find.descendant(of: seen.first, matching: find.byType(RichText), matchRoot: true).first).text.toPlainText())!;
      final line = find.textContaining(site, findRichText: true), held = t.getTopLeft(line);
      h.service.logLines = [...h.service.logLines, _line('INFO', 70, 'newest')];
      times();
      await settle();
      expect(t.getTopLeft(line), held);
      await _shot('logs_held_$name');
      await t.tap(find.text(l.logsLatest));
      await settle();
      expect(find.textContaining('newest', findRichText: true).hitTestable(), findsOneWidget);
      expect(find.text(l.logsLatest), findsNothing);

      // One line: what is shown is what is copied, without the site or the server's name until they are asked for.
      await t.tap(last);
      await settle();
      String text() => t.widget<SelectableText>(find.byType(SelectableText)).data!;
      expect(text(), allOf(contains('i/o timeout'), isNot(contains('private.example')), isNot(contains('Frankfurt'))));
      await _shot('logs_line_$name');
      await t.tap(find.text(l.logsAddresses));
      await settle();
      if (!text().contains('private.example')) await t.tap(find.byType(Switch).last);
      await settle();
      expect(text(), contains('private.example'));
      await t.tap(find.text(l.cancel));
      await settle();

      await t.enterText(find.byType(EditableText).last, 'bad question');
      await settle();
      expect(last, findsNothing);
      expect(find.textContaining('bad question size', findRichText: true), findsWidgets);
      await t.enterText(find.byType(EditableText).last, '');
      await settle();

      await t.tap(find.byTooltip(l.logsClear));
      await settle();
      await _shot('logs_clear_$name');
      await t.tap(find.text(l.cancel));
      await settle();
      expect(last, findsOneWidget, reason: 'nothing is cleared before it is confirmed');
      await t.tap(find.byTooltip(l.logsClear));
      await settle();
      await t.tap(find.text(l.logsClearConfirm));
      await settle();
      expect(find.text(l.logsNone), findsOneWidget);
      h.service.logLines = [...h.service.logLines.skip(1), _line('INFO', 80, 'after the clear')];
      times();
      await settle();
      expect(find.textContaining('after the clear', findRichText: true), findsOneWidget);
      expect(first, findsNothing);

      h.service.logsError = const GrpcError.unavailable('gone');
      await settle();
      expect(find.textContaining(l.logsDown), findsOneWidget);

      // The report runs the checks by itself when nobody has.
      h.service.logsError = null;
      h.service.latency['s1'] = 80;
      await t.tap(find.byTooltip(l.whyReport));
      await settle();
      expect(text(), allOf(contains('service: ok'), contains('Service log'), isNot(contains('private.example')), isNot(contains('Frankfurt'))));
      await _shot('logs_report_$name');
      await t.tap(find.text(l.cancel));
      await settle();

      await t.tap(find.byIcon(LucideIcons.chevronLeft).evaluate().isNotEmpty ? find.byIcon(LucideIcons.chevronLeft).first : find.byIcon(LucideIcons.chevronRight).first);
      await settle();
      expect(c.read(navProvider).page, Destination.advanced);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 40));
    });
  }

  test('the app keeps its last messages, and the same one again once', () {
    final log = AppLog.instance..clear();
    addTearDown(log.clear);
    log
      ..add('poll failed')
      ..add('poll failed')
      ..add('broken', level: LogLevel.error)
      ..add('  ');
    expect([for (final x in log.lines) (x.text, x.level)], [('poll failed', LogLevel.info), ('broken', LogLevel.error)]);
    for (var i = 0; i < 300; i++) {
      log.add('$i');
    }
    expect(log.lines.length, 200);
  });
}
