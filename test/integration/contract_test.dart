@TestOn('mac-os || linux')
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart' show GrpcError, StatusCode;
import 'package:splitroute/domain/names.dart';
import 'package:splitroute/domain/server_form.dart' as form;
import 'package:splitroute/domain/snapshot_builder.dart';
import 'package:splitroute/domain/sync.dart';
import 'package:splitroute/domain/warp.dart';
import 'package:splitroute/link/daemon_link.dart';
import 'package:splitroute/store/database.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

/// The contract between this app and the Go service, tested against the real thing: the core's `devservice` (the real API, the
/// real validation and the real parsers, with a simulated engine). Needs Go and a checkout of split-route/core next to this
/// repo (or CORE_DIR); skipped when either is missing.
void main() {
  final coreDir = Platform.environment['CORE_DIR'] ?? '../core';
  final haveGo = Process.runSync('go', ['version']).exitCode == 0;
  final haveCore = Directory('$coreDir/cmd/devservice').existsSync();
  final skip = haveGo && haveCore
      ? null
      : 'needs Go and a core checkout (CORE_DIR)';

  late Process proc;
  late Directory dir;
  late DaemonLink link;
  late LinkedService api;

  setUpAll(() async {
    if (skip != null) return;
    dir = Directory.systemTemp.createTempSync('srt');
    final bin = '${dir.path}/devservice';
    final build = await Process.run('go', [
      'build',
      '-o',
      bin,
      './cmd/devservice',
    ], workingDirectory: coreDir);
    if (build.exitCode != 0) fail('building devservice: ${build.stderr}');
    final sock = '${dir.path}/s.sock';
    proc = await Process.start(bin, ['-socket', sock]);
    for (var i = 0; i < 100 && !File(sock).existsSync(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    link = DaemonLink(socketPath: sock);
    api = LinkedService(link);
  });

  tearDownAll(() async {
    if (skip != null) return;
    await link.close();
    proc.kill();
    await proc.exitCode;
    dir.deleteSync(recursive: true);
  });

  Server server(
    String id,
    String name,
    String options, {
    String protocol = 'vless',
  }) => Server(
    id: id,
    name: name,
    protocol: protocol,
    options: options,
    needsAuth: false,
    keyEncrypted: false,
    remoteOverride: '',
    country: '',
    sourceHash: '',
    warning: '',
    position: 0,
  );

  /// The host applies a snapshot after a settle time, so status catches up a moment later.
  Future<pb.StatusResponse> until(bool Function(pb.StatusResponse) ok) async {
    for (var i = 0; i < 100; i++) {
      final s = await api.status();
      if (s != null && ok(s)) return s;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    fail('the service never reached the state');
  }

  const vless =
      '{"type":"vless","server":"example.com","server_port":443,"uuid":"b0e80a62-8a51-47f0-91f1-f0f7faf8d9d4"}';

  // WARP_LIVE is a file with a WARP account's ID and Token, whose keys this replaces. It asks Cloudflare.
  final live = Platform.environment['WARP_LIVE'];
  test('a WARP account gets keys from Cloudflare that the service takes', () async {
    final a = jsonDecode(File(live!).readAsStringSync()) as Map<String, dynamic>;
    final id = a['ID'] as String, token = a['Token'] as String;
    Future<int> refused(Future<Object> call) => call.then((_) => -1, onError: (Object e) => (e as GrpcError).code);
    expect(await refused(api.warpAccount(id: id, token: token, tunnel: 'masque', license: 'aaaaaaaa-aaaaaaaa-aaaaaaaa')), StatusCode.invalidArgument);
    expect(await refused(api.warpAccount(id: id, token: 'wrong', tunnel: 'masque')), StatusCode.notFound);
    for (final protocol in ['h2', 'wireguard']) {
      final r = await api.warpAccount(id: id, token: token, tunnel: warpTunnel(protocol));
      expect((r.id, r.type), (id, 'free'));
      final account = WarpAccount(id: r.id, token: r.token, type: r.type, tunnel: warpTunnel(protocol), keys: r.keys);
      for (final position in ['after', 'before']) {
        final spec = warpSpec(position: position, protocol: protocol, account: account, server: '162.159.193.1', port: 500, serverName: 'www.example.com');
        await api.apply(buildSnapshot(SnapshotInput(vpn: true, servers: [server('t1', 'One', vless)], rules: const [], selectedId: 't1', serviceRev: warpRev, warp: spec)).snapshot);
        await until((s) => s.running);
      }
      await api.apply(pb.Snapshot());
      await until((s) => !s.running);
    }
    final none = warpSpec(position: 'after', protocol: 'h2', account: null);
    expect(await refused(api.apply(pb.Snapshot(vpn: true, warp: none)).then((_) => 0)), StatusCode.invalidArgument, reason: 'never on without the WARP that was asked for');
  }, skip: skip ?? (live == null ? 'needs WARP_LIVE' : null));

  test('the service speaks the API revision the app needs', () async {
    final s = await api.status();
    expect(s, isNotNull);
    expect(
      DaemonLink.stateOf(s),
      LinkState.up,
      reason: 'service rev ${s?.apiRev}, the app needs $requiredApiRev',
    );
    expect(s!.version, 'devservice');
  }, skip: skip);

  test('a snapshot the builder makes is accepted, and the service reports the tunnels back', () async {
    final built = buildSnapshot(
      SnapshotInput(
        vpn: true,
        servers: [server('t1', 'Alpha', vless), server('t2', 'Beta', vless)],
        rules: const [],
        selectedId: 't2',
        // The raw defaults of the settings screen: the service accepts only its own spelling of them.
        dnsType: 'udp',
        tunStack: 'system',
        serviceRev: requiredApiRev,
      ),
    );
    await api.apply(built.snapshot);
    final s = await until((s) => s.tunnels['t2']?.state == 'connected');
    expect(s.running, isTrue);
    expect(s.tunnels.keys, containsAll(['t1', 't2']));
    expect(s.tunnels['t1']!.state, isNot('failed'));
  }, skip: skip);

  test(
    'what the service refuses comes back as InvalidArgument, never applied',
    () async {
      final bad = pb.Snapshot(
        vpn: true,
        tunnels: [
          pb.TunnelSpec(
            id: '../x',
            name: 'n',
            protocol: 'vless',
            options: utf8.encode(vless),
          ),
        ],
      );
      await expectLater(
        api.apply(bad),
        throwsA(
          isA<GrpcError>().having(
            (e) => e.code,
            'code',
            StatusCode.invalidArgument,
          ),
        ),
      );
      final dup = pb.Snapshot(
        tunnels: [
          pb.TunnelSpec(
            id: 'a',
            name: 'Same',
            protocol: 'vless',
            options: utf8.encode(vless),
          ),
          pb.TunnelSpec(
            id: 'b',
            name: 'same',
            protocol: 'vless',
            options: utf8.encode(vless),
          ),
        ],
      );
      await expectLater(
        api.apply(dup),
        throwsA(
          isA<GrpcError>().having(
            (e) => e.code,
            'code',
            StatusCode.invalidArgument,
          ),
        ),
      );
      final path = pb.Snapshot(
        vpn: true,
        selected: 'a',
        tunnels: [
          pb.TunnelSpec(
            id: 'a',
            name: 'n',
            protocol: 'vless',
            options: utf8.encode(
              '{"type":"vless","server":"x","server_port":1,"uuid":"u","tls":{"certificate_path":"/etc/passwd"}}',
            ),
          ),
        ],
      );
      // Options that read a file are not refused at the door: the tunnel fails alone, with a reason, and never starts.
      await api.apply(path);
      final failed = await until((s) => s.tunnels['a']?.state == 'failed');
      expect(failed.tunnels['a']!.error, isNotEmpty);
    },
    skip: skip,
  );

  test('a name longer than the service allows in bytes is refused, and the app never sends one', () async {
    // 40 Persian letters and a flag: 40 characters (so under the database's and Dart's limit of 64) but over 64 bytes in UTF-8.
    final long = '${'س' * 40}🇩🇪';
    expect(nameBytes(long), greaterThan(64));
    final raw = pb.Snapshot(
      tunnels: [
        pb.TunnelSpec(
          id: 'a',
          name: long,
          protocol: 'vless',
          options: utf8.encode(vless),
        ),
      ],
    );
    await expectLater(
      api.apply(raw),
      throwsA(
        isA<GrpcError>().having(
          (e) => e.code,
          'code',
          StatusCode.invalidArgument,
        ),
      ),
    );
    final built = buildSnapshot(
      SnapshotInput(
        vpn: false,
        servers: [server('t1', long, vless)],
        rules: const [],
        serviceRev: requiredApiRev,
      ),
    );
    expect(
      nameBytes(built.snapshot.tunnels.single.name),
      lessThanOrEqualTo(64),
    );
    await api.apply(built.snapshot); // accepted
  }, skip: skip);

  test('what the server form writes is accepted by the real importer, one outbound per protocol', () async {
    final cases = <String, Map<String, dynamic>>{
      'vless': {
        'type': 'vless',
        'server': 'a.example',
        'server_port': 443,
        'uuid': 'b0e80a62-8a51-47f0-91f1-f0f7faf8d9d4',
        'tls': {
          'enabled': true,
          'server_name': 'a.example',
          'utls': {'fingerprint': 'chrome'},
        },
        'transport': {
          'type': 'ws',
          'path': '/x',
          'headers': {'Host': 'a.example'},
        },
      },
      'vmess': {
        'type': 'vmess',
        'server': 'a.example',
        'server_port': 443,
        'uuid': 'b0e80a62-8a51-47f0-91f1-f0f7faf8d9d4',
        'security': 'auto',
      },
      'trojan': {
        'type': 'trojan',
        'server': 'a.example',
        'server_port': 443,
        'password': 'p',
        'tls': {'enabled': true},
      },
      'shadowsocks': {
        'type': 'shadowsocks',
        'server': 'a.example',
        'server_port': 8388,
        'method': 'chacha20-ietf-poly1305',
        'password': 'p',
      },
      'hysteria2': {
        'type': 'hysteria2',
        'server': 'a.example',
        'server_port': 443,
        'password': 'p',
        'tls': {'enabled': true},
      },
      'tuic': {
        'type': 'tuic',
        'server': 'a.example',
        'server_port': 443,
        'uuid': 'b0e80a62-8a51-47f0-91f1-f0f7faf8d9d4',
        'password': 'p',
        'tls': {'enabled': true},
      },
      'socks': {'type': 'socks', 'server': 'a.example', 'server_port': 1080},
      'http': {'type': 'http', 'server': 'a.example', 'server_port': 8080},
      'naive': form.blank('naive')
        ..['server'] = 'a.example'
        ..['username'] = 'u'
        ..['password'] = 'p',
      'masque': form.blank('masque')..['server'] = 'a.example',
      'ikev1': form.blank('ikev1')
        ..['server'] = 'a.example'
        ..['pre_shared_key'] = 'k',
    };
    for (final e in cases.entries) {
      final n = await api.parseLinks(form.wrapped(form.normalized(e.value)));
      expect(
        n.nodes,
        hasLength(1),
        reason: '${e.key}: ${n.skipped.map((x) => x.reason).join('; ')}',
      );
      expect(n.nodes.single.protocol, e.key);
    }
  }, skip: skip);

  test('the parsers: a share link becomes a server, a list becomes entries, a bad rule is refused by name', () async {
    final n = await api.parseLinks(
      'vless://b0e80a62-8a51-47f0-91f1-f0f7faf8d9d4@example.com:443?security=tls&sni=example.com#Frankfurt 01',
    );
    expect(n.nodes.single.name, 'Frankfurt 01');
    expect(n.nodes.single.protocol, 'vless');
    expect(
      (jsonDecode(utf8.decode(n.nodes.single.options)) as Map<String, Object?>)['server'],
      'example.com',
    );
    final e = await api.parseEntries('example.com\n# comment\n8.8.8.0/24\n');
    expect(e.count, 2);
    await expectLater(
      api.checkRules(pb.RuleSpec(domainRegex: ['('])),
      throwsA(isA<GrpcError>()),
    );
    final c = await api.canonEntries(['Example.COM']);
    expect(c.canon.single.entry, 'example.com');
  }, skip: skip);

  test('the sync drives the real service end to end', () async {
    final sync = SupervisorSync(
      api,
      (retry, loadAll, rev) async => buildSnapshot(
        SnapshotInput(
          vpn: true,
          servers: [server('t1', 'Alpha', vless)],
          rules: const [],
          selectedId: 't1',
          serviceRev: rev,
        ),
      ),
      settle: const Duration(milliseconds: 10),
    );
    addTearDown(sync.dispose);
    await sync.poll();
    expect(sync.state.link, LinkState.up);
    expect(sync.state.error, isNull);
    await until((s) => s.tunnels['t1']?.state == 'connected');
  }, skip: skip);
}
