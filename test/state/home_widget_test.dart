import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/deep_link.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/state/commands.dart';
import 'package:splitroute/state/home_widget.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';

import '../support/harness.dart';

void main() {
  test('the widget follows the server, the connection, a pause and the language', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final h = await harness(prefsValues: {'selectedServer': 's1', 'locale': 'en'});
    final c = ProviderContainer(overrides: h.overrides);
    addTearDown(c.dispose);
    c.listen(syncProvider, (_, _) {});
    c.listen(connectionProvider, (_, _) {});
    c.listen(homeWidgetDataProvider, (_, _) {});
    final commands = c.read(commandsProvider.notifier);
    Map<String, Object> data() => c.read(homeWidgetDataProvider);

    final rows = await c.read(serverRowsProvider.future);
    await c.read(profileRowsProvider.future);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final first = c.read(serversProvider).servers.firstWhere((s) => s.id == 's1');
    expect([data()['phase'], data()['server'], data()['flag'], data()['since'], data()['off']], ['off', first.name, first.flag, 0, 'Not connected']);
    expect(data()['profile'], isNotEmpty);

    await commands.run((action: AppAction.connect, name: '', minutes: 0));
    expect(data()['phase'], 'on');
    expect(data()['since'], greaterThan(0));

    await commands.run((action: AppAction.pause, name: '', minutes: 15));
    expect((data()['until']! as int) - DateTime.now().millisecondsSinceEpoch, closeTo(15 * 60000, 5000));
    expect(data()['pausedFor'], 'Paused - %s');
    await commands.run((action: AppAction.disconnect, name: '', minutes: 0));

    final other = rows.firstWhere((s) => s.id != 's1');
    await c.read(serversProvider.notifier).select(other.id);
    expect(data()['server'], isNot(first.name));
    await c.read(prefsProvider.notifier).set(K.locale, 'fa');
    expect([data()['until'], data()['off'], data()['rtl']], [0, 'متصل نیست', true]);
  });
}
