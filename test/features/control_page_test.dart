import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/control/action.dart';
import 'package:splitroute/control/approvals.dart';
import 'package:splitroute/control/ask_text.dart';
import 'package:splitroute/core/widgets/dialogs.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/backup.dart' show supportDirProvider;
import 'package:splitroute/state/prefs.dart';

import '../support/harness.dart';

Future<ProviderContainer> _pump(WidgetTester t, {String locale = 'en', List<Override> more = const []}) async {
  final h = await t.runAsync(() => harness(prefsValues: {'selectedServer': 's1', 'locale': locale})) as Harness;
  t.view.physicalSize = const Size(950, 640);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(overrides: [...h.overrides, ...more], child: const SplitrouteApp()));
  await t.pump(const Duration(milliseconds: 400));
  return ProviderScope.containerOf(t.element(find.byType(Shell)));
}

Future<void> _end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(milliseconds: 10)); // drift closes its streams on a zero-length timer
}

void main() {
  test('every question has its words in both languages', () {
    for (final locale in AppL10n.supportedLocales) {
      final l = lookupAppL10n(locale);
      for (final k in AskKind.values) {
        expect(askTitle(l, Ask(k, name: '3')), isNotEmpty);
      }
    }
  });

  testWidgets('a question shows who asks and what changes; the next one comes after the answer', (t) async {
    final c = await _pump(t);
    final n = c.read(approvalsProvider.notifier);
    Answer? first, second;
    unawaited(n.ask('agent\u202e', const Ask(AskKind.settings, details: ['kill_switch: true → false'])).then((v) => first = v));
    unawaited(n.ask('other', const Ask(AskKind.removeRule, name: 'Ads')).then((v) => second = v));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('“agent”'), findsOneWidget);
    expect(find.text('kill_switch: true → false'), findsOneWidget);
    await t.tap(find.text('Allow'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(first, Answer.yes);
    expect(find.text('Remove “Ads”?'), findsOneWidget);
    // Closed beside it: a no.
    await t.tapAt(const Offset(5, 5));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(second, Answer.no);
    expect(find.byType(SprDialog), findsNothing);
    await _end(t);
  });

  testWidgets('no answer in time is told apart from a no, and its dialog goes', (t) async {
    final c = await _pump(t);
    Answer? answer;
    unawaited(c.read(approvalsProvider.notifier).ask('agent', const Ask(AskKind.disconnect)).then((v) => answer = v));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(SprDialog), findsOneWidget);
    await t.pump(ApprovalsNotifier.patience);
    await t.pump(const Duration(milliseconds: 400));
    expect(answer, Answer.late);
    expect(find.byType(SprDialog), findsNothing);
    await _end(t);
  });

  testWidgets('the page says when the server is on, and only then offers private activity', (t) async {
    final dir = Directory('/tmp').createTempSync('sr');
    addTearDown(() => dir.deleteSync(recursive: true));
    final c = await _pump(t, more: [supportDirProvider.overrideWithValue(dir)]);
    c.read(navProvider.notifier).go(Destination.control);
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Ready for agents'), findsNothing);
    // The bar's title comes once the page's own heading is out of sight.
    double title() => t.widget<AnimatedOpacity>(find.ancestor(of: find.text('Agents and command line'), matching: find.byType(AnimatedOpacity)).first).opacity;
    expect(title(), 0);
    await t.drag(find.text('Let your AI run your VPN'), const Offset(0, -150));
    await t.pump(const Duration(milliseconds: 400));
    expect(title(), 1);
    c.read(scrollTopProvider.notifier).request();
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    expect(title(), 0);
    expect(find.text('Private activity'), findsNothing);
    await t.tap(find.text('MCP server'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(c.read(prefsProvider).get(K.control), isTrue);
    expect(find.text('Ready for agents'), findsOneWidget);
    expect(find.text('Private activity'), findsOneWidget);
    if (Platform.environment['SHOTS'] case final shots?) {
      await t.pump(const Duration(seconds: 5));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('$shots/on.png'));
    }
    await t.tap(find.text('MCP server'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Ready for agents'), findsNothing);
    expect(find.text('Private activity'), findsNothing);
    await _end(t);
  });
}
