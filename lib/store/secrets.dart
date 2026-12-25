import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/platform.dart';
import '../domain/credentials.dart';
import '../domain/snapshot_builder.dart';
import '../domain/subscription_sync.dart' show keyedHash;
import '../domain/warp.dart';
import 'key_files.dart';
import 'repository.dart' show StoreError;

/// Every secret the app keeps. Never in the database and never in shared preferences: in the platform's secure store (a Keystore-wrapped
/// key on Android, DPAPI on Windows, libsecret on Linux) or, on macOS, encrypted files ([KeyFiles]), each value under its own key:
/// - `server.<id>.username`, `server.<id>.password`, `server.<id>.key_password`: a server's sign-in
/// - `server.<id>.option.<place>`: a credential taken out of a server's options (a UUID, a password, a private key: see
///   `splitCredentials` for the place)
/// - `subscription.<id>.url`: a subscription's address, which carries the person's token
/// - `proxy.password`: the local proxy's password
/// - `warp.account`: the Cloudflare WARP account made on this device
/// - `warp.license`: a restored backup had WARP: its license key ('' for none), until this device has an account of its own
/// - `options_hash_key`: the key of the options' hashes in the database ([hashOptions])
///
/// A 0600 file in the app's support directory where there is no secure store (a Linux without a keyring), and in tests.
///
/// A sign-in the server refused stays: the person may have fixed the account on the server's side. The service never tries it again by
/// itself (it keeps the tunnel failed until the person retries), and the app asks for a new one when the person's attempt is refused.
class Secrets {
  /// The secrets in [file].
  Secrets(File file) : this._(_readFile(file), (all, _) => _writeFile(file, jsonEncode(all)), persistent: true);

  Secrets._(Map<String, String> values, this._save, {required this.persistent}) {
    _values.addAll(values);
  }

  /// The secrets in the platform's secure store. A [legacy] file from before is moved in once, and deleted only after the store has it.
  ///
  /// When the store can not be read:
  /// - Linux: no keyring (none installed, or locked): the file is used, as before.
  /// - Android: the data can not be decrypted, which means its Keystore key is gone (a firmware bug, a restored backup): the entries are
  ///   dropped and the person signs in again. Before the first unlock the app can not run at all, so this is never a passing state. Any
  ///   other failure is treated like macOS's.
  /// - macOS, Windows: access refused or the keychain locked, which may pass. The entries are left alone (new ones would replace what is
  ///   there with less) and nothing goes to disk in plain text: sign-ins made now last until the app quits, and a server whose options
  ///   hold credentials can not be saved ([keepCredentials]).
  ///
  /// [files] (macOS by default): [KeyFiles] in a `secrets` directory beside [legacy], not the keychain. The login keychain asks the
  /// person before a build that did not write an entry reads it, and a self-signed app (no Team ID) is another build at every update.
  static Future<Secrets> secure(File legacy, {FlutterSecureStorage storage = _storage, bool? files}) async {
    if (files ?? isMacOS) return _keyFiles(KeyFiles(Directory('${legacy.parent.path}/secrets')), legacy);
    final Map<String, String> stored;
    try {
      stored = await storage.readAll();
    } on PlatformException catch (e) {
      debugPrint('secure storage: ${e.code} ${e.message}');
      if (isLinux) return Secrets(legacy);
      // Only a key that is gone for good: any other failure may pass, and dropping the entries would lose every credential.
      if (isAndroid && _keyGone.hasMatch('${e.details}')) {
        try {
          await storage.deleteAll();
        } on PlatformException {
          // The next writes replace them.
        }
        return Secrets._(const {}, (_, changed) => _saveTo(storage, changed), persistent: true);
      }
      return Secrets._(const {}, (_, _) async {}, persistent: false);
    }
    final s = Secrets._(stored, (_, changed) => _saveTo(storage, changed), persistent: true);
    // Before: one file, then (in development builds) one JSON entry. Both are moved in key by key, and deleted once the store has them;
    // a write that fails leaves them for the next start.
    final old = {..._parse(stored['secrets']), ..._readFile(legacy)};
    s._values.remove('secrets');
    try {
      await s._set({
        for (final e in old.entries)
          if (!stored.containsKey(e.key)) e.key: e.value,
      });
      if (stored.containsKey('secrets')) await storage.delete(key: 'secrets');
      if (legacy.existsSync()) await legacy.delete();
    } on PlatformException catch (e) {
      debugPrint('secure storage: ${e.code} ${e.message}');
    }
    return s;
  }

  /// The secrets in [store]. The [legacy] file is moved in once, and deleted only after the store has it.
  static Future<Secrets> _keyFiles(KeyFiles store, File legacy) async {
    final stored = await store.readAll();
    final s = Secrets._(stored, (_, changed) => store.save(changed), persistent: true);
    await s._set({
      for (final e in _readFile(legacy).entries)
        if (!stored.containsKey(e.key)) e.key: e.value,
    });
    if (legacy.existsSync()) await legacy.delete();
    return s;
  }

  /// What the Android plugin's stack trace (the error's details) names when the Keystore key can no longer decrypt the entries.
  static final _keyGone = RegExp('BadPaddingException|AEADBadTagException|KeyPermanentlyInvalidatedException|UnrecoverableKeyException');

  static const _storage = FlutterSecureStorage(
    // Its own SharedPreferences files, which the backup rules exclude (res/xml/backup_rules.xml); never wiped on a read error.
    aOptions: AndroidOptions(resetOnError: false, storageNamespace: 'secrets'),
    // The file-based login keychain: the data protection one needs a team's provisioning profile, which a self-signed build has not.
    // The service is the app's own: the plugin's default one is shared by every Flutter app on the Mac that keeps it.
    mOptions: MacOsOptions(accountName: 'io.splitroute.app', usesDataProtectionKeychain: false),
  );

  /// False when nothing outlives the app (the keychain could not be opened): what is saved lasts until it quits.
  final bool persistent;
  final Future<void> Function(Map<String, String> all, Map<String, String?> changed) _save;
  final _values = <String, String>{};
  final _session = <String, Secret>{}; // "this session only": never written
  Future<void> _saving = Future.value();
  final _changes = StreamController<void>.broadcast();

  /// Fires when a secret is saved or removed: the server list shows "needs sign-in" from it.
  Stream<void> get changes => _changes.stream;

  /// Sets (or, for null, removes) each key, then writes what changed. Writes are one after another: two at once could interleave.
  Future<void> _set(Map<String, String?> changes) {
    final changed = {
      for (final e in changes.entries)
        if (_values[e.key] != e.value) e.key: e.value,
    };
    for (final e in changed.entries) {
      if (e.value == null) {
        _values.remove(e.key);
      } else {
        _values[e.key] = e.value!;
      }
    }
    _changes.add(null);
    if (changed.isEmpty) return Future.value();
    final all = Map.of(_values);
    final done = _saving.then((_) => _save(all, changed));
    _saving = done.catchError((_) {});
    return done;
  }

  Iterable<String> _keys(String prefix) => _values.keys.where((k) => k.startsWith(prefix));

  // ───────────── sign-ins

  static final _signInKey = RegExp(r'^server\.([^.]+)\.(username|password|key_password)$');

  /// What goes into a snapshot: every sign-in.
  Map<String, Secret> get forSnapshot => {
    for (final k in _values.keys)
      if (_signInKey.firstMatch(k) case final m?) m[1]!: serverSecret(m[1]!)!,
    ..._session,
  };

  Secret? serverSecret(String id) {
    final s = _session[id];
    if (s != null) return s;
    final u = _values['server.$id.username'], p = _values['server.$id.password'], k = _values['server.$id.key_password'];
    if (u == null && p == null && k == null) return null;
    return Secret(username: u ?? '', password: p ?? '', keyPassword: k ?? '');
  }

  Future<void> saveServer(String id, Secret s, {bool remember = true}) {
    if (remember) {
      _session.remove(id);
    } else {
      _session[id] = s;
    }
    return _set({
      'server.$id.username': remember ? s.username : null,
      'server.$id.password': remember ? s.password : null,
      'server.$id.key_password': remember ? s.keyPassword : null,
    });
  }

  /// Drops the sign-ins kept for this session only ("remember" off): the next connection asks for them again.
  void forgetSessionSignIns() {
    if (_session.isEmpty) return;
    _session.clear();
    _changes.add(null);
  }

  /// Everything of server [id]: its sign-in and its credentials.
  Future<void> removeServer(String id) {
    _session.remove(id);
    return _set({for (final k in _keys('server.$id.')) k: null});
  }

  // ───────────── credentials in a server's options

  /// [options] of server [id] without its credentials, which are kept here in place of the ones it had. Refused when nothing would
  /// keep them (the keychain could not be opened): the server would be saved without what it needs to connect.
  Future<String> keepCredentials(String id, String protocol, String options) async {
    final split = splitCredentials(protocol, options);
    if (split.parts.isNotEmpty && !persistent) {
      throw const StoreError('The system keychain could not be opened, so a server with a password or key can not be saved now.');
    }
    final prefix = 'server.$id.option.';
    await _set({for (final k in _keys(prefix)) k: null, for (final e in split.parts.entries) '$prefix${e.key}': e.value});
    return split.options;
  }

  /// Whether every credential [options] holds is kept for server [id] (in place of those, [options] is the full options).
  bool hasCredentials(String id, String protocol, String options) =>
      splitCredentials(protocol, options).parts.keys.every((k) => _values.containsKey('server.$id.option.$k'));

  /// The full options of server [id]: [options] as the database has them, with its credentials put back.
  String withCredentials(String id, String protocol, String options) {
    final prefix = 'server.$id.option.';
    return mergeCredentials(protocol, options, {for (final k in _keys(prefix)) k.substring(prefix.length): _values[k]!});
  }

  // ───────────── subscriptions, the proxy

  String? subscriptionUrl(String id) => _values['subscription.$id.url'];
  Future<void> saveSubscriptionUrl(String id, String url) => _set({'subscription.$id.url': url});
  Future<void> removeSubscription(String id) => _set({for (final k in _keys('subscription.$id.')) k: null});

  /// The password of the local proxy (proxy mode). It is made here the first time the proxy is turned on and is the person's to copy;
  /// like every secret it never goes in the preferences.
  String get proxyPassword => _values['proxy.password'] ?? '';
  Future<void> setProxyPassword(String p) => _set({'proxy.password': p});

  WarpAccount? get warpAccount => WarpAccount.decode(_values['warp.account'] ?? '');
  String? get restoredWarp => warpAccount == null ? _values['warp.license'] : null;
  Future<void> setWarpAccount(WarpAccount? a) => _set({'warp.account': a?.encode()});

  // ───────────── backups (backup.dart)

  Map<String, String> get all => Map.of(_values);
  Future<void> setOther(String key, String? value) => _set({key: value});

  /// [values] in place of everything here but the keys in [keep].
  Future<void> replaceAll(Map<String, String> values, {required Set<String> keep}) {
    if (!persistent) throw const StoreError('The system keychain could not be opened.');
    _session.clear();
    return _set({for (final k in _values.keys) if (!keep.contains(k)) k: null, ...values});
  }

  /// The speed and leak tests a development build kept here (`Repository.moveTestRuns`).
  String tests(String kind) => _values[kind] ?? '';
  Future<void> dropTests(String kind) => _set({kind: null});

  // ───────────── upkeep

  static final _owner = RegExp(r'^(server|subscription)\.([^.]+)\.');

  /// Drops what belongs to a server or subscription that is gone: one removed while the store could not be written, or before a
  /// crash.
  Future<void> retain({required Set<String> servers, required Set<String> subscriptions}) => _set({
    for (final k in _values.keys)
      if (_owner.firstMatch(k) case final m? when !(m[1] == 'server' ? servers : subscriptions).contains(m[2])) k: null,
  });

  /// Makes the key of [hashOptions] and waits until the store has it. Refused when nothing would keep it: hashes made with a key that
  /// is lost would match nothing at the next start.
  Future<void> ensureHashKey() async {
    if (!persistent) throw const StoreError('The system keychain could not be opened.');
    if (_values['options_hash_key'] == null) {
      final r = Random.secure();
      await _set({'options_hash_key': base64Encode([for (var i = 0; i < 32; i++) r.nextInt(256)])});
    }
  }

  /// The hash a server's options are kept with in the database (see `keyedHash`). Its key is made the first time.
  String hashOptions(String options) {
    var key = _values['options_hash_key'];
    if (key == null) {
      final r = Random.secure();
      key = base64Encode([for (var i = 0; i < 32; i++) r.nextInt(256)]);
      // Not kept (the keychain could not be written): a new key next time, so each subscription's servers are updated once.
      unawaited(_set({'options_hash_key': key}).catchError((Object e) => debugPrint('secure storage: $e')));
    }
    return keyedHash(base64Decode(key), options);
  }

  // ───────────── where they are written

  /// Writes [changed], an entry per key.
  static Future<void> _saveTo(FlutterSecureStorage storage, Map<String, String?> changed) async {
    for (final e in changed.entries) {
      if (e.value == null) {
        await storage.delete(key: e.key);
      } else {
        await storage.write(key: e.key, value: e.value);
      }
    }
  }

  static Map<String, String> _readFile(File file) => file.existsSync() ? _parse(file.readAsStringSync()) : const {};

  /// Keys and values; or, from before, `{servers: {id: {u, p, k}}, subscriptions: {id: url}, proxy: {p}}` as keys and values.
  static Map<String, String> _parse(String? json) {
    if (json == null) return const {};
    try {
      final j = jsonDecode(json) as Map<String, dynamic>;
      if (j.values.every((v) => v is String)) return j.cast<String, String>();
      return {
        for (final e in (j['servers'] as Map<String, dynamic>? ?? {}).entries) ...{
          'server.${e.key}.username': (e.value as Map)['u'] as String? ?? '',
          'server.${e.key}.password': (e.value as Map)['p'] as String? ?? '',
          'server.${e.key}.key_password': (e.value as Map)['k'] as String? ?? '',
        },
        for (final e in (j['subscriptions'] as Map<String, dynamic>? ?? {}).entries) 'subscription.${e.key}.url': e.value as String,
        if ((j['proxy'] as Map<String, dynamic>?)?['p'] case final String p when p.isNotEmpty) 'proxy.password': p,
      };
    } catch (_) {
      // An unreadable store is treated as empty: the person is asked again, nothing is sent.
      return const {};
    }
  }

  static Future<void> _writeFile(File file, String json) async {
    await file.parent.create(recursive: true);
    final tmp = File('${file.path}.tmp');
    // Restricted before anything is written: the other order leaves the passwords readable for as long as the write takes.
    await tmp.writeAsBytes(const [], flush: true);
    if (!isWindows) await Process.run('chmod', ['600', tmp.path]);
    await tmp.writeAsString(json);
    await tmp.rename(file.path);
  }
}
