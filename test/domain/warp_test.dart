import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/snapshot_builder.dart';
import 'package:splitroute/domain/warp.dart';

const _account = WarpAccount(id: 'dev', token: 'tok', type: 'free', tunnel: 'masque', keys: [1, 2]);

void main() {
  test('only what a position has is sent, and only what the service takes', () {
    expect(warpSpec(position: '', protocol: 'h2', account: _account), isNull);
    final after = warpSpec(position: 'after', protocol: 'h3', account: _account, mtu: 1400, server: '162.159.198.1', port: 500, serverName: 'a.example')!;
    expect((after.after, after.protocol, after.mtu, after.server, after.port, after.serverName), (true, 'h3', 1400, '', 0, ''));
    expect(after.keys, [1, 2]);
    final before = warpSpec(position: 'before', protocol: 'h2', account: _account, mtu: 9000, server: ' 162.159.198.1 ', port: 8443, serverName: 'A.example')!;
    expect((before.after, before.protocol, before.mtu, before.server, before.port, before.serverName), (false, 'h2', 0, '162.159.198.1', 8443, 'a.example'));
    final bad = warpSpec(position: 'before', protocol: 'h2', account: _account, server: 'warp.example', port: 2408, serverName: 'a b')!;
    expect((bad.server, bad.port, bad.serverName), ('', 0, ''));
  });

  test('the keys decide the protocol until both are saved, and no account never means no WARP', () {
    expect(warpSpec(position: 'after', protocol: 'wireguard', account: _account)!.protocol, 'h2');
    final none = warpSpec(position: 'after', protocol: 'wireguard', account: null)!;
    expect(none.protocol, 'wireguard');
    expect(none.keys, isEmpty);
  });

  test('an older service is not sent it', () {
    final spec = warpSpec(position: 'after', protocol: 'h2', account: _account);
    SnapshotInput input(int rev) => SnapshotInput(vpn: true, servers: const [], rules: const [], warp: spec, serviceRev: rev);
    expect(buildSnapshot(input(warpRev)).snapshot.hasWarp(), isTrue);
    expect(buildSnapshot(input(warpRev - 1)).snapshot.hasWarp(), isFalse);
  });

  test('the account is read back, and damaged text is no account', () {
    final a = WarpAccount.decode(_account.encode())!;
    expect((a.id, a.token, a.type, a.tunnel, a.paid), ('dev', 'tok', 'free', 'masque', false));
    expect(a.keys, [1, 2]);
    expect(WarpAccount.decode(''), isNull);
    expect(WarpAccount.decode('{"id":1}'), isNull);
  });
}
