import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart' show SprSwitch;
import 'package:splitroute/core/widgets/page_scaffold.dart';
import 'package:splitroute/domain/snapshot_builder.dart' show shareRev;
import 'package:splitroute/state/navigation.dart';

import '../support/harness.dart';

void main() {
  testWidgets('sharing is off at first, even when proxy mode had it on; it starts with a login, which can be turned off', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'locale': 'en', 'proxyLan': true, 'proxyAuth': false})) as Harness;
    h.service.apiRev = shareRev;
    t.view.physicalSize = const Size(1100, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> flip(String title) async {
      await t.tap(find.descendant(of: find.widgetWithText(SprToggleRow, title), matching: find.byType(SprSwitch)));
      await settle();
    }

    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await settle();
    ProviderScope.containerOf(t.element(find.byType(SplitrouteApp))).read(navProvider.notifier).go(Destination.advanced);
    await settle();
    expect(h.service.applied!.hasProxy(), isFalse);

    await flip('Share on the local network');
    // The new password is written to a file first, which takes as long as the disk does.
    for (var i = 0; i < 50 && !h.service.applied!.hasProxy(); i++) {
      await settle();
    }
    var p = h.service.applied!.proxy;
    expect([p.tun, p.lan, p.port, p.user], [true, true, 7890, 'splitroute']);
    expect(p.pass, isNotEmpty);

    await flip('Require a login');
    p = h.service.applied!.proxy;
    expect([p.tun, p.lan, p.user, p.pass], [true, true, '', '']);
    expect(find.text('Off: anyone on this network can use your server and its data.'), findsOneWidget);

    await flip('Share on the local network');
    expect(h.service.applied!.hasProxy(), isFalse);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1)); // the watch's last wait before it tries again, which grows with the test's length
  });
}
