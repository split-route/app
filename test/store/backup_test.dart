import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitroute/domain/warp.dart';
import 'package:splitroute/store/backup.dart';
import 'package:splitroute/store/database.dart';
import 'package:splitroute/store/repository.dart';
import 'package:splitroute/store/secrets.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

const _options = '{"type":"trojan","server":"example.com","server_port":443,"password":"hunter2-secret"}';

Matcher _fails(BackupFailure why) => throwsA(isA<BackupException>().having((e) => e.why, 'why', why));

void main() {
  late Directory a, b;
  setUp(() {
    a = Directory.systemTemp.createTempSync('backup_a');
    b = Directory.systemTemp.createTempSync('backup_b');
  });
  tearDown(() {
    a.deleteSync(recursive: true);
    b.deleteSync(recursive: true);
  });
  File file(Directory d, String name) => File('${d.path}/$name');

  Future<Uint8List> backup({void Function(Map<String, String>)? secretsToo}) async {
    SharedPreferences.setMockInitialValues({'theme': 'dark', 'dnsCacheSize': 7, 'vpnOn': true, 'usage': true, 'warp': 'after', 'appUpgradesDone': ['x'], 'windowBounds': '1,2,3,4'});
    final prefs = await SharedPreferences.getInstance();
    final secrets = Secrets(file(a, 'secrets.json'));
    final db = AppDatabase(NativeDatabase(file(a, 'splitroute.db')));
    final repo = Repository(db, secrets);
    await repo.addServer(name: 'Mine', protocol: 'trojan', options: _options);
    await secrets.setWarpAccount(const WarpAccount(id: 'WARP-ID', token: 'WARP-TOKEN', type: 'unlimited', tunnel: 'masque', keys: [1], license: 'WARP-LICENSE'));
    file(a, 'lists/r1.txt')
      ..createSync(recursive: true)
      ..writeAsStringSync('example.org');
    await repo.mergeUsage(const [UsageRow(slot: 1, app: 'a', site: 'visited-site.example', server: 's1', up: 1, down: 1)]);
    final c = await readForBackup(db: db, secrets: secrets, prefs: prefs, lists: Directory('${a.path}/lists'));
    expect(await repo.newestUsage(), 1, reason: 'the backup takes a copy');
    await db.close();
    expect(latin1.decode(c.database), isNot(contains('visited-site')));
    expect('${c.secrets}', isNot(contains('WARP-TOKEN')));
    expect(c.secrets['warp.license'], 'WARP-LICENSE');
    expect(c.prefs.keys, unorderedEquals(['theme', 'warp', 'dnsCacheSize', 'appUpgradesDone']));
    return sealBackup(c, 'correct horse');
  }

  test('a backup restores everything on another device, but the WARP account and what is that device\'s own', () async {
    final sealed = await backup();
    expect(latin1.decode(sealed), isNot(contains('hunter2')));

    SharedPreferences.setMockInitialValues({'theme': 'light', 'blockStun': true, 'vpnOn': true, 'warp': 'before', 'windowBounds': '9,9,9,9'});
    final prefs = await SharedPreferences.getInstance();
    final secrets = Secrets(file(b, 'secrets.json'));
    var db = AppDatabase(NativeDatabase(file(b, 'splitroute.db')));
    var repo = Repository(db, secrets);
    await repo.addServer(name: 'Old one', protocol: 'trojan', options: _options.replaceAll('hunter2', 'other'));
    await repo.addServer(name: 'Old two', protocol: 'trojan', options: _options.replaceAll('hunter2', 'other'));
    await secrets.setOther('warp.account', 'THIS-DEVICE');
    await db.close();
    file(b, 'splitroute.db-wal').writeAsStringSync('stale');
    file(b, 'lists/old.txt')
      ..createSync(recursive: true)
      ..writeAsStringSync('old');

    await stageRestore(b, secrets, sealed, 'correct horse');
    // Ended before anything was done: the next start has all it needs, from the disk alone.
    final again = Secrets(file(b, 'secrets.json'));
    await restorePending(support: b, database: file(b, 'splitroute.db'), secrets: again, prefs: prefs);

    db = AppDatabase(NativeDatabase(file(b, 'splitroute.db')));
    repo = Repository(db, again);
    final s = (await repo.servers()).single;
    expect(s.name, 'Mine');
    expect(jsonDecode(again.withCredentials(s.id, s.protocol, s.options)), jsonDecode(_options));
    await db.close();
    expect(again.all.keys.where((k) => k.startsWith('server.t2')), isEmpty);
    expect((again.all['warp.account'], again.all['restore.password']), ('THIS-DEVICE', null));
    expect((prefs.get('theme'), prefs.get('dnsCacheSize'), prefs.get('blockStun')), ('dark', 7, null));
    expect((prefs.get('vpnOn'), prefs.get('warp'), prefs.get('windowBounds')), (false, 'after', '9,9,9,9'));
    expect(prefs.getStringList('appUpgradesDone'), ['x']);
    expect([for (final f in Directory('${b.path}/lists').listSync()) f.uri.pathSegments.last], ['r1.txt']);
    expect(file(b, 'restore.$backupExtension').existsSync(), isFalse);

    // Nothing is waiting: a start changes nothing.
    await prefs.setString('theme', 'light');
    await restorePending(support: b, database: file(b, 'splitroute.db'), secrets: again, prefs: prefs);
    expect(prefs.get('theme'), 'light');
  });

  test('the wrong password, a changed byte and another file are refused', () async {
    final sealed = await backup();
    await expectLater(openBackup(sealed, 'correct hors'), _fails(BackupFailure.password));
    await expectLater(openBackup(Uint8List.fromList([...sealed]..[sealed.length ~/ 2] ^= 1), 'correct horse'), _fails(BackupFailure.password));
    await expectLater(openBackup(Uint8List.fromList(utf8.encode('x' * 500)), 'correct horse'), _fails(BackupFailure.notBackup));
    await expectLater(openBackup(Uint8List(0), 'x'), _fails(BackupFailure.notBackup));
    await expectLater(openBackup(Uint8List.fromList([...sealed]..[4] = 2), 'correct horse'), _fails(BackupFailure.newer));
    // The memory to use is the file's word.
    await expectLater(openBackup(Uint8List.fromList([...sealed]..[5] = 0xff), 'correct horse'), _fails(BackupFailure.notBackup));
  });

  test('what somebody else put in a backup is not trusted', () async {
    Future<Uint8List> with_(void Function(raw.Database) change, {Map<String, Uint8List> lists = const {}}) async {
      final db = AppDatabase(NativeDatabase(file(a, 'x.db')));
      await db.customSelect('SELECT 1').get();
      await db.close();
      final r = raw.sqlite3.open(file(a, 'x.db').path);
      change(r);
      r.close();
      final bytes = file(a, 'x.db').readAsBytesSync();
      file(a, 'x.db').deleteSync();
      return sealBackup(BackupContents(database: bytes, secrets: const {'warp.account': 'x', 'restore.password': 'x'}, prefs: const {'vpnOn': true}, lists: lists), 'p');
    }

    final c = await openBackup(await with_((_) {}, lists: {'../../evil.txt': Uint8List(1), 'ok.txt': Uint8List(1)}), 'p');
    expect((c.secrets.length, c.prefs.length, c.lists.keys.join()), (0, 0, 'ok.txt'));
    await expectLater(openBackup(await with_((d) => d.execute('CREATE TRIGGER t AFTER INSERT ON servers BEGIN DELETE FROM rules; END')), 'p'), _fails(BackupFailure.notBackup));
    await expectLater(openBackup(await with_((d) => d.execute('PRAGMA user_version = 99')), 'p'), _fails(BackupFailure.newer));
    await expectLater(openBackup(await with_((d) => d.execute('DROP TABLE rules')), 'p'), _fails(BackupFailure.notBackup));
  });
}
