import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitroute/features/upgrade/upgrade_page.dart';

void main() {
  testWidgets('the page can not be left while it runs; a failure offers another try, which finishes it', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = Completer<void>(), second = Completer<void>();
    var done = 0;
    final running = <bool>[];
    await t.pumpWidget(UpgradeApp(prefs: prefs, first: first.future, retry: () => second.future, onDone: () => done++, onRunningChanged: running.add));
    await t.pump();
    expect(find.text('Updating Split Route…'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is PopScope && !w.canPop), findsOneWidget);

    first.completeError(StateError('disk full'));
    await t.pump();
    expect(find.text('The update could not finish'), findsOneWidget);
    await t.tap(find.text('Try again'));
    await t.pump();
    expect(find.text('Updating Split Route…'), findsOneWidget);
    expect(running, [false, true], reason: 'the window may be closed while the failure shows, not while a run goes on');

    second.complete();
    await t.pump();
    expect(done, 1);
  });
}
