import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/snapshot_builder.dart';
import '../core/platform.dart';

/// Sign-ins and subscription addresses. Never in the database and never in shared preferences: a 0600 file in the app's
/// support directory, like the Swift app's files. A Keychain, DPAPI or libsecret backend replaces this class when the app has a
/// signing identity that makes them usable (the same plan as the Swift app's).
///
/// A server the service refused the sign-in of is marked: it is asked for again and never re-sent (account lockout).
class Secrets {
  Secrets(this._file) {
    if (_file.existsSync()) {
      try {
        final j = jsonDecode(_file.readAsStringSync()) as Map<String, dynamic>;
        for (final e in (j['servers'] as Map<String, dynamic>? ?? {}).entries) {
          final v = e.value as Map<String, dynamic>;
          _servers[e.key] = Secret(
            username: v['u'] as String? ?? '',
            password: v['p'] as String? ?? '',
            keyPassword: v['k'] as String? ?? '',
          );
        }
        _proxyPassword = (j['proxy'] as Map<String, dynamic>?)?['p'] as String? ?? '';
        for (final e
            in (j['subscriptions'] as Map<String, dynamic>? ?? {}).entries) {
          _subs[e.key] = e.value as String;
        }
        _refused.addAll([
          for (final v in (j['refused'] as List? ?? const [])) '$v',
        ]);
      } catch (_) {
        // An unreadable file is treated as empty: the person is asked again, nothing is sent.
      }
    }
  }

  final File _file;
  final _changes = StreamController<void>.broadcast();

  /// Fires when a sign-in is saved, marked refused or removed: the server list shows "needs sign-in" from it.
  Stream<void> get changes => _changes.stream;
  final _servers = <String, Secret>{};
  final _subs = <String, String>{};
  final _refused = <String>{};
  final _session = <String, Secret>{}; // "this session only": never written

  /// What goes into a snapshot: the sign-ins not marked refused.
  Map<String, Secret> get forSnapshot => {
    for (final e in {..._servers, ..._session}.entries)
      if (!_refused.contains(e.key)) e.key: e.value,
  };

  Secret? serverSecret(String id) => _session[id] ?? _servers[id];
  bool isRefused(String id) => _refused.contains(id);

  Future<void> saveServer(String id, Secret s, {bool remember = true}) {
    _refused.remove(id); // a new sign-in is a new attempt
    if (remember) {
      _servers[id] = s;
      _session.remove(id);
    } else {
      _session[id] = s;
      _servers.remove(id);
    }
    return _flush();
  }

  /// The password of the local proxy (proxy mode). It is made here the first time the proxy is turned on and is the person's to copy;
  /// like every secret it never goes in the preferences.
  String _proxyPassword = '';
  String get proxyPassword => _proxyPassword;
  Future<void> setProxyPassword(String p) {
    _proxyPassword = p;
    return _flush();
  }

  Future<void> markRefused(String id) {
    _refused.add(id);
    return _flush();
  }

  Future<void> removeServer(String id) {
    _servers.remove(id);
    _session.remove(id);
    _refused.remove(id);
    return _flush();
  }

  String? subscriptionUrl(String id) => _subs[id];
  Future<void> saveSubscriptionUrl(String id, String url) {
    _subs[id] = url;
    return _flush();
  }

  Future<void> removeSubscription(String id) {
    _subs.remove(id);
    return _flush();
  }

  Future<void> _flush() async {
    _changes.add(null);
    await _file.parent.create(recursive: true);
    final tmp = File('${_file.path}.tmp');
    // Restricted before anything is written: the other order leaves the passwords readable for as long as the write takes.
    await tmp.writeAsBytes(const [], flush: true);
    if (!isWindows) await Process.run('chmod', ['600', tmp.path]);
    await tmp.writeAsString(
      jsonEncode({
        'servers': {
          for (final e in _servers.entries)
            e.key: {
              'u': e.value.username,
              'p': e.value.password,
              'k': e.value.keyPassword,
            },
        },
        'subscriptions': _subs,
        'proxy': {'p': _proxyPassword},
        'refused': _refused.toList(),
      }),
    );
    await tmp.rename(_file.path);
  }
}
