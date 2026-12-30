import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../state/prefs.dart';
import 'database.dart';
import 'repository.dart' show StoreError;
import 'secrets.dart';

/// Why a backup can't be read: another file, the wrong password (or a damaged file: the two can't be told apart), or one a newer app made.
enum BackupFailure { notBackup, password, newer }

class BackupException implements Exception {
  const BackupException(this.why);
  final BackupFailure why;
  @override
  String toString() => 'backup: ${why.name}';
}

/// Everything the person made in the app: the database, the secrets, the settings and the rules' files. The WARP account is left out (it
/// is this device's alone, and works on one at a time) but for its license key, and so is what belongs to this run or this device
/// ([_deviceKeys]).
class BackupContents {
  const BackupContents({required this.database, required this.secrets, required this.prefs, required this.lists});
  final Uint8List database;
  final Map<String, String> secrets;
  final Map<String, Object> prefs;
  final Map<String, Uint8List> lists;
}

const backupExtension = 'srbackup';
const backupMinPassword = 8;

/// The file: the magic, a version byte, Argon2id's memory (KiB), passes and lanes, the salt, then AES-256-GCM of the gzipped JSON, with all
/// before it as associated data.
const _magic = [0x53, 0x52, 0x42, 0x4b]; // SRBK
const _version = 1;
const _header = 4 + 1 + 4 + 1 + 1 + 16;
const _memory = 19456, _passes = 2, _lanes = 1; // OWASP's minimum for Argon2id
const _maxFile = 256 << 20, _maxOpen = 1 << 30;

final _listName = RegExp(r'^[a-z0-9][a-z0-9_-]{0,63}\.(txt|srs|sets)$');

/// Never in a backup, and kept as they are by a restore.
const _deviceKeys = {
  'windowBounds', 'onboarded', 'launchAtLogin', 'subLast', 'vpnOn', 'autoNetwork', 'pausedUntil', 'warpInfo', 'subDue', 'legacyHandled', 'lastSpeedTest', 'lastLeakTest', 'seenVersion',
  // It needs a permission of the system, which is asked where it is turned on.
  'autoConnect',
  // Which sites were used on this device: neither the choice to record them nor what was recorded leaves it.
  'usage', 'usageFrom',
};
const _deviceSecrets = {'warp.account', _pendingPassword};

Future<BackupContents> readForBackup({required AppDatabase db, required Secrets secrets, required SharedPreferences prefs, required Directory lists}) async {
  final dir = await Directory.systemTemp.createTemp('splitroute');
  try {
    final copy = File(p.join(dir.path, 'copy.db'));
    await db.customStatement('VACUUM INTO ?', [copy.path]); // whole, whatever is being written
    final cut = sqlite.sqlite3.open(copy.path);
    try {
      cut.execute('DELETE FROM usage_rows');
      cut.execute('DELETE FROM threat_rows');
      cut.execute('VACUUM'); // or the deleted rows would still be in the file
    } finally {
      cut.close();
    }
    return BackupContents(
      database: await copy.readAsBytes(),
      secrets: {
        for (final e in secrets.all.entries) if (!_deviceSecrets.contains(e.key)) e.key: e.value,
        'warp.license': ?(secrets.warpAccount?.license ?? secrets.restoredWarp),
      },
      prefs: {for (final k in prefs.getKeys()) if (!_deviceKeys.contains(k)) k: prefs.get(k)!},
      lists: {
        if (lists.existsSync())
          for (final f in lists.listSync().whereType<File>())
            if (_listName.hasMatch(p.basename(f.path))) p.basename(f.path): await f.readAsBytes(),
      },
    );
  } finally {
    await dir.delete(recursive: true);
  }
}

/// [c] as a file only [password] opens. Off the main thread: making the key is slow by design.
Future<Uint8List> sealBackup(BackupContents c, String password) => Isolate.run(() async {
  final json = jsonEncode({
    'database': base64Encode(c.database),
    'secrets': c.secrets,
    'prefs': c.prefs,
    'lists': {for (final e in c.lists.entries) e.key: base64Encode(e.value)},
  });
  final random = Random.secure();
  final header = BytesBuilder()
    ..add(_magic)
    ..addByte(_version)
    ..add((ByteData(4)..setUint32(0, _memory)).buffer.asUint8List())
    ..addByte(_passes)
    ..addByte(_lanes)
    ..add([for (var i = 0; i < 16; i++) random.nextInt(256)]);
  final head = header.takeBytes();
  final aes = AesGcm.with256bits();
  final box = await aes.encrypt(gzip.encode(utf8.encode(json)), secretKey: await _key(password, head), nonce: aes.newNonce(), aad: head);
  return Uint8List.fromList([...head, ...box.concatenation()]);
});

Future<BackupContents> openBackup(Uint8List file, String password) => Isolate.run(() async {
  if (file.length < _header + 28 || file.length > _maxFile || !_magic.indexed.every((e) => file[e.$1] == e.$2)) throw const BackupException(BackupFailure.notBackup);
  if (file[4] > _version) throw const BackupException(BackupFailure.newer);
  final head = Uint8List.sublistView(file, 0, _header);
  // The numbers are the file's word: bounded before they are obeyed.
  final memory = ByteData.sublistView(head).getUint32(5);
  if (memory < 8 || memory > 262144 || head[9] < 1 || head[9] > 10 || head[10] < 1 || head[10] > 4) throw const BackupException(BackupFailure.notBackup);
  final aes = AesGcm.with256bits();
  final List<int> packed;
  try {
    packed = await aes.decrypt(
      SecretBox.fromConcatenation(Uint8List.sublistView(file, _header), nonceLength: aes.nonceLength, macLength: aes.macAlgorithm.macLength),
      secretKey: await _key(password, head),
      aad: head,
    );
  } on SecretBoxAuthenticationError {
    throw const BackupException(BackupFailure.password);
  }
  // Whoever has the password made it, and may not be the person who opens it.
  try {
    final j = jsonDecode(utf8.decode(await _gunzip(packed))) as Map<String, dynamic>;
    final c = BackupContents(
      database: base64Decode(j['database'] as String),
      secrets: {for (final e in (j['secrets'] as Map<String, dynamic>).entries) if (!_deviceSecrets.contains(e.key)) e.key: e.value as String},
      prefs: {
        for (final e in (j['prefs'] as Map<String, dynamic>).entries)
          if (!_deviceKeys.contains(e.key))
            e.key: switch (e.value) {
              final List<dynamic> v => v.cast<String>().toList(),
              final Object v when v is bool || v is int || v is double || v is String => v,
              _ => throw const FormatException('a setting'),
            },
      },
      lists: {
        for (final e in (j['lists'] as Map<String, dynamic>).entries)
          if (_listName.hasMatch(e.key)) e.key: base64Decode(e.value as String),
      },
    );
    _checkDatabase(c.database);
    return c;
  } on BackupException {
    rethrow;
  } catch (_) {
    throw const BackupException(BackupFailure.notBackup);
  }
});

Future<List<int>> _gunzip(List<int> packed) async {
  final out = BytesBuilder(copy: false);
  await for (final chunk in Stream.value(packed).transform(gzip.decoder)) {
    out.add(chunk);
    if (out.length > _maxOpen) throw const FormatException('too large');
  }
  return out.takeBytes();
}

Future<SecretKey> _key(String password, Uint8List head) => Argon2id(
  memory: ByteData.sublistView(head).getUint32(5),
  iterations: head[9],
  parallelism: head[10],
  hashLength: 32,
).deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: Uint8List.sublistView(head, _header - 16));

/// A whole database of this app's, of a version this app can bring up to its own, that holds no code (a trigger or a view).
void _checkDatabase(Uint8List bytes) {
  final dir = Directory.systemTemp.createTempSync('splitroute');
  try {
    final f = File(p.join(dir.path, 'check.db'))..writeAsBytesSync(bytes);
    final db = sqlite.sqlite3.open(f.path, mode: sqlite.OpenMode.readOnly);
    try {
      db.execute('PRAGMA trusted_schema = OFF');
      if (db.userVersion > AppDatabase.version) throw const BackupException(BackupFailure.newer);
      final names = db.select('SELECT type, name FROM sqlite_schema');
      final tables = {for (final r in names) if (r['type'] == 'table') r['name']};
      if (db.userVersion < 1 || names.any((r) => r['type'] == 'trigger' || r['type'] == 'view') || !tables.containsAll({'servers', 'profiles', 'rules', 'meta'})) {
        throw const BackupException(BackupFailure.notBackup);
      }
      if (db.select('PRAGMA quick_check').first.values.first != 'ok') throw const BackupException(BackupFailure.notBackup);
    } finally {
      db.close();
    }
  } finally {
    dir.deleteSync(recursive: true);
  }
}

// ───────────── restoring

const _pendingPassword = 'restore.password';
File _pending(Directory support) => File(p.join(support.path, 'restore.$backupExtension'));

/// Leaves the backup for [restorePending]: the file as it is, and its password with the other secrets. What the restore does depends on
/// these two alone, so one that is cut short is done again, whole, at the next start.
Future<void> stageRestore(Directory support, Secrets secrets, Uint8List file, String password) async {
  if (!secrets.persistent) throw const StoreError('The system keychain could not be opened.');
  final to = _pending(support), tmp = File('${to.path}.tmp');
  await tmp.writeAsBytes(file, flush: true);
  await secrets.setOther(_pendingPassword, password);
  await tmp.rename(to.path);
}

/// Puts a backup that was left by [stageRestore] in place of what is here. Before the database is opened. A backup that can't be opened any
/// more is dropped, and nothing has changed.
Future<void> restorePending({required Directory support, required File database, required Secrets secrets, required SharedPreferences prefs}) async {
  final file = _pending(support);
  final password = secrets.all[_pendingPassword];
  Future<void> done() async {
    if (file.existsSync()) await file.delete();
    if (password != null) await secrets.setOther(_pendingPassword, null);
  }

  if (!file.existsSync() || password == null) return done();
  final BackupContents c;
  try {
    c = await openBackup(await file.readAsBytes(), password);
  } on BackupException {
    return done();
  }
  // The largest part first: with no room for it, nothing has been replaced yet.
  final tmp = File('${database.path}.tmp');
  await tmp.writeAsBytes(const [], flush: true);
  if (!Platform.isWindows && !Platform.isAndroid) await Process.run('chmod', ['600', tmp.path]);
  await tmp.writeAsBytes(c.database, flush: true);
  await secrets.replaceAll(c.secrets, keep: _deviceSecrets);
  for (final k in prefs.getKeys()) {
    if (!_deviceKeys.contains(k) && !c.prefs.containsKey(k)) await prefs.remove(k);
  }
  for (final MapEntry(:key, :value) in c.prefs.entries) {
    await switch (value) {
      final bool v => prefs.setBool(key, v),
      final int v => prefs.setInt(key, v),
      final double v => prefs.setDouble(key, v),
      final List<String> v => prefs.setStringList(key, v),
      _ => prefs.setString(key, '$value'),
    };
  }
  await prefs.setBool(D.vpnOn.name, false);
  final lists = Directory(p.join(support.path, 'lists'));
  await lists.create(recursive: true);
  for (final f in lists.listSync().whereType<File>()) {
    if (!c.lists.containsKey(p.basename(f.path))) await f.delete();
  }
  for (final e in c.lists.entries) {
    await File(p.join(lists.path, e.key)).writeAsBytes(e.value);
  }
  // Its journals belong to the old one.
  for (final suffix in ['-wal', '-shm', '-journal']) {
    final f = File('${database.path}$suffix');
    if (f.existsSync()) await f.delete();
  }
  await tmp.rename(database.path);
  await done();
}
