import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/features/routing/rule_dialogs.dart' show routeQuery;
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/harness.dart';

void main() {
  test('a pasted link is asked about by its host and port', () {
    for (final (text, want) in [
      (' example.com ', 'example.com'),
      ('example.com:8443', 'example.com:8443'),
      ('https://user:pw@example.com/a?b=c@d#e', 'example.com'),
      ('HTTPS://example.com:8443/a', 'example.com:8443'),
      ('http://example.com/a', 'example.com:80'),
      ('http://example.com:8080', 'example.com:8080'),
      ('http://[2001:db8::1]/a', '[2001:db8::1]:80'),
      ('https://[2001:db8::1]:444/', '[2001:db8::1]:444'),
      ('2001:db8::1', '2001:db8::1'),
      ('https://', ''),
    ]) {
      expect(routeQuery(text), want, reason: text);
    }
  });

  testWidgets('the route test on More names what decided', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en'})) as Harness;
    t.view.physicalSize = const Size(1100, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
    await t.pump(const Duration(seconds: 1));
    ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.more);
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Where does a site go?'));
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));

    Future<void> ask(String text, pb.RouteResult answer) async {
      h.service.route = answer;
      await t.enterText(find.byType(TextField).last, text);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump(const Duration(milliseconds: 500));
      await t.pump(const Duration(milliseconds: 500));
    }

    await ask('https://example.com/a', pb.RouteResult(kind: 'list', list: 'Ads and malware', action: 'block'));
    expect(h.service.routeAsked, 'example.com');
    expect(find.text('Rule “Ads and malware”'), findsOneWidget);
    await ask('2001:db8::1', pb.RouteResult(kind: 'ipv6', action: 'block'));
    expect(find.text('Rule “Block IPv6”'), findsOneWidget);
    await ask('10.0.0.1', pb.RouteResult(kind: 'local', action: 'direct'));
    expect(find.text('Rule “Bypass LAN”'), findsOneWidget);
    await ask('near.example', pb.RouteResult(kind: 'list', list: 'Sites in a country', action: 'direct', address: '203.0.113.9'));
    expect(find.text('Looked up as 203.0.113.9'), findsOneWidget);
    await ask('near.example', pb.RouteResult(kind: 'default', action: 'tunnel', unresolved: 'no_address'));
    expect(find.textContaining('has no IP address'), findsOneWidget);
    expect(find.ancestor(of: find.textContaining('has no IP address'), matching: find.byType(SelectionArea)), findsOneWidget, reason: 'the answer can be copied');
    expect((find.text('Proxy').evaluate().length, find.text('No rule matched, the default route applies').evaluate().length), (1, 1));
    await ask('work.example', pb.RouteResult(kind: 'list', list: 'Work', action: 'tunnel', tunnel: 'Office'));
    expect(find.text('Office'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });
}
