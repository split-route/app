import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/credentials.dart';
import 'package:splitroute/domain/subscription_sync.dart' show hashOptions;
import 'package:splitroute/store/database.dart';
import 'package:splitroute/store/repository.dart';
import 'package:splitroute/store/secrets.dart';

const _vless = {
  'type': 'vless',
  'server': 'example.com',
  'server_port': 443,
  'uuid': 'c3b2a1d0-0000-4000-8000-000000000001',
  'tls': {'enabled': true, 'client_key': '-----BEGIN PRIVATE KEY-----x', 'certificate': 'public'},
};
const _wireguard = {
  'type': 'wireguard',
  'private_key': 'priv=',
  'peers': [
    {'public_key': 'pub=', 'pre_shared_key': 'psk='},
  ],
};
const _hysteria = {'type': 'hysteria', 'obfs': 'plain-obfs', 'auth_str': 'a'};
const _ovpn = 'client\nremote vpn.example 1194\n<ca>\nCA\n</ca>\n<key>\nKEY\n</key>\n<tls-crypt>\nTC\n</tls-crypt>\nverb 3\n';

void main() {
  test('every credential is taken out of the options and put back where it was', () {
    for (final o in [_vless, _wireguard, _hysteria]) {
      final text = jsonEncode(o);
      final split = splitCredentials(o['type']! as String, text);
      for (final secret in ['c3b2a1d0', 'PRIVATE KEY', 'priv=', 'psk=', 'plain-obfs', '"a"']) {
        expect(split.options, isNot(contains(secret)));
      }
      expect(split.options, isNot(contains('uuid')));
      expect(jsonDecode(mergeCredentials(o['type']! as String, split.options, split.parts)), o);
    }
    expect(splitCredentials('wireguard', jsonEncode(_wireguard)).parts.keys, containsAll(['private_key', 'peers/0/pre_shared_key']));
  });

  test('the keys of a realm and an OpenConnect token are kept apart', () {
    Iterable<String> parts(Map<String, Object?> o) => splitCredentials('x', jsonEncode(o)).parts.keys;
    expect(parts({'type': 'hysteria2', 'realm': {'server_url': 'https://r', 'token': 't'}}), ['realm/token']);
    expect(parts({'type': 'openconnect', 'token': {'mode': 'totp', 'secret': 's', 'pin': '1'}, 'tls': {'client_key_password': 'p'}}), ['token/secret', 'token/pin', 'tls/client_key_password']);
  });

  test('OpenVPN key blocks are taken out, the rest of the profile stays', () {
    final split = splitCredentials('openvpn', _ovpn);
    expect(split.options, allOf(contains('<ca>'), contains('verb 3'), isNot(contains('KEY')), isNot(contains('TC'))));
    final merged = mergeCredentials('openvpn', split.options, split.parts);
    expect(merged, allOf(contains('<key>\nKEY\n</key>'), contains('<tls-crypt>\nTC\n</tls-crypt>'), contains('remote vpn.example 1194')));
  });

  group('the database', () {
    late AppDatabase db;
    late Secrets secrets;
    late File file;
    late Repository repo;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      file = File('${Directory.systemTemp.createTempSync('cred').path}/secrets.json');
      secrets = Secrets(file);
      repo = Repository(db, secrets);
    });
    tearDown(() => db.close());

    test('never holds a credential; the secure store holds each under its own key', () async {
      final s = await repo.addServer(name: 'A', protocol: 'vless', options: jsonEncode(_vless));
      expect(s.options, isNot(contains('c3b2a1d0')));
      expect(jsonDecode(secrets.withCredentials(s.id, s.protocol, s.options)), _vless);
      await Future<void>.delayed(Duration.zero);
      final stored = jsonDecode(file.readAsStringSync()) as Map;
      expect(stored['server.${s.id}.option.uuid'], '"c3b2a1d0-0000-4000-8000-000000000001"');

      // An edit that drops a credential drops its key too.
      final edited = Map.of(_vless)..remove('tls');
      await repo.updateServer(s.id, ServersCompanion(options: Value(jsonEncode(edited))));
      expect(secrets.withCredentials(s.id, 'vless', (await repo.servers()).single.options), jsonEncode(edited));

      await repo.removeServer(s.id);
      expect(secrets.withCredentials(s.id, 'vless', '{}'), '{}');
    });

    test('a server saved before is moved out, with a keyed hash, and a second run changes nothing', () async {
      final text = jsonEncode(_wireguard);
      await db
          .into(db.servers)
          .insert(
            ServersCompanion.insert(
              id: 't1',
              name: 'Old',
              protocol: 'wireguard',
              options: text,
              position: 0,
              sourceHash: Value(hashOptions(text)),
            ),
          );
      await secrets.saveSubscriptionUrl('gone', 'https://sub.example/token');
      await repo.moveCredentialsToSecrets();
      await repo.dropOrphanSecrets();
      final row = (await repo.servers()).single;
      expect(row.options, isNot(contains('priv=')));
      expect(row.sourceHash, secrets.hashOptions(text));
      expect(row.sourceHash, isNot(hashOptions(text)));
      expect(jsonDecode(secrets.withCredentials('t1', 'wireguard', row.options)), _wireguard);
      expect(secrets.subscriptionUrl('gone'), isNull, reason: 'a subscription that is gone loses its address');
      await repo.moveCredentialsToSecrets();
      final again = (await repo.servers()).single;
      expect([again.options, again.sourceHash], [row.options, row.sourceHash]);
      expect(jsonDecode(secrets.withCredentials('t1', 'wireguard', again.options)), _wireguard, reason: 'a second run must keep what the first moved');
      expect(secrets.hasCredentials('t1', 'wireguard', text), isTrue);
      expect(secrets.hasCredentials('t9', 'wireguard', text), isFalse, reason: 'a server whose credentials are gone');
    });
  });

  test("an OpenVPN profile's own sign-in is taken out of it, and the profile still asks for one", () {
    for (final nl in ['\n', '\r\n']) {
      final own = takeOvpnSignIn(['client', '<auth-user-pass>', 'me@x.example', 'p a:ss ', '</auth-user-pass>', 'verb 3', ''].join(nl))!;
      expect((own.username, own.password), ('me@x.example', 'p a:ss '));
      expect(own.profile.split(RegExp(r'\r?\n')), ['client', 'auth-user-pass', 'verb 3', '']);
    }
    for (final none in ['client\nauth-user-pass\n', '<auth-user-pass>\nonly\n</auth-user-pass>\n', '<auth-user-pass>\n</auth-user-pass>\n', '# <auth-user-pass>\n# u\n# p\n# </auth-user-pass>\n']) {
      expect(takeOvpnSignIn(none), isNull, reason: none);
    }
  });
}
