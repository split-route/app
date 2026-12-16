import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitroute/store/app_upgrader.dart';
import 'package:splitroute/store/database.dart';
import 'package:splitroute/store/secrets.dart';

void main() {
  late Directory dir;
  late SharedPreferences prefs;
  late Secrets secrets;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('upg');
    SharedPreferences.setMockInitialValues({'finalAction': 'direct', 'routingOn': true, 'theme': 'dark'});
    prefs = await SharedPreferences.getInstance();
    secrets = Secrets(File('${dir.path}/secrets.json'));
  });
  tearDown(() => dir.deleteSync(recursive: true));

  AppUpgrader upgrader(List<AppUpgrade> upgrades) =>
      AppUpgrader(prefs: prefs, secrets: secrets, openDatabase: () async => AppDatabase(NativeDatabase(File('${dir.path}/a.db'))), upgrades: upgrades);

  test('each upgrade runs once, and is recorded only when it succeeded', () async {
    var runs = 0, flaky = 0;
    final list = [
      AppUpgrade('a', (_) async => runs++),
      AppUpgrade('flaky', (_) async => throw StateError('locked ${++flaky}'), required: false),
      AppUpgrade('b', (_) async => runs++),
    ];
    await (await upgrader(list).run()).close();
    await (await upgrader(list).run()).close();
    expect(runs, 2, reason: 'done upgrades do not run again');
    expect(flaky, 2, reason: 'a failed optional upgrade is tried at every start');
    expect(prefs.getStringList(AppUpgrader.doneKey), unorderedEquals(['a', 'b']));
  });

  test('a required upgrade that fails stops the run, leaves the database closed, and a later run picks up', () async {
    var fail = true;
    final list = [AppUpgrade('a', (c) async => c.prefs.setBool('ranA', true)), AppUpgrade('b', (_) async => fail ? throw StateError('no') : null)];
    await expectLater(upgrader(list).run(), throwsStateError);
    expect(prefs.getStringList(AppUpgrader.doneKey), ['a']);
    fail = false;
    final db = await upgrader(list).run();
    addTearDown(db.close);
    expect(prefs.getStringList(AppUpgrader.doneKey), unorderedEquals(['a', 'b']));
  });

  test("the app's own upgrades drop the old settings and keep the others", () async {
    await (await upgrader(appUpgrades).run()).close();
    expect(prefs.getKeys(), containsAll(['theme', AppUpgrader.doneKey]));
    expect(prefs.getKeys(), isNot(contains('finalAction')));
    expect(prefs.getKeys(), isNot(contains('routingOn')));
  });
}
