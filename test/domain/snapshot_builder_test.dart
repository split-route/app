import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/builtin_rules.dart' show appsSpec;
import 'package:splitroute/domain/dns_list.dart';
import 'package:splitroute/domain/snapshot_builder.dart';
import 'package:splitroute/store/database.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

const _vless =
    '{"type":"vless","server":"example.com","server_port":443,"uuid":"b0e80a62-8a51-47f0-91f1-f0f7faf8d9d4"}';

Server server(
  String id,
  String name, {
  String protocol = 'vless',
  String options = _vless,
  String? via,
  bool needsAuth = false,
  bool keyEncrypted = false,
  String override = '',
}) => Server(
  id: id,
  name: name,
  protocol: protocol,
  options: options,
  needsAuth: needsAuth,
  keyEncrypted: keyEncrypted,
  viaServerId: via,
  remoteOverride: override,
  country: '',
  sourceHash: '',
  warning: '',
  position: 0,
);

Rule rule(
  String name, {
  String action = 'direct',
  String source = 'release',
  String? serverId,
  String? builder,
  bool enabled = true,
  String? builtin,
  String? url,
}) => Rule(
  id: 'r-$name',
  profileId: 'p1',
  name: name,
  enabled: enabled,
  builtin: builtin,
  url: url,
  source: source,
  action: action,
  serverId: serverId,
  spec: builder,
  refreshHours: 0,
  lastError: '',
  entryCount: 0,
  position: 0,
);

void main() {
  overrideTests();
  test(
    'servers become tunnels and the selected one is named only when it is sent',
    () {
      final b = buildSnapshot(
        SnapshotInput(
          vpn: true,
          servers: [server('t1', 'A'), server('t2', 'B')],
          rules: const [],
          selectedId: 't2',
          serviceRev: 25,
        ),
      );
      expect(b.snapshot.vpn, isTrue);
      expect([for (final t in b.snapshot.tunnels) t.id], ['t1', 't2']);
      expect(utf8.decode(b.snapshot.tunnels.first.options), _vless);
      expect(b.snapshot.selected, 't2');
      expect(
        buildSnapshot(
          SnapshotInput(
            vpn: true,
            servers: [server('t1', 'A')],
            rules: const [],
            selectedId: 'gone',
            serviceRev: 25,
          ),
        ).snapshot.selected,
        '',
      );
    },
  );

  test('the sleep suspension says off and leaves the rest alone', () {
    final b = buildSnapshot(
      SnapshotInput(
        vpn: true,
        suspended: true,
        servers: [server('t1', 'A')],
        rules: const [],
        serviceRev: 25,
      ),
    );
    expect(b.snapshot.vpn, isFalse);
    expect(b.snapshot.tunnels, hasLength(1));
  });

  test('a chain or a ShadowTLS server is never sent to a service that ignores it, and what goes through it follows', () {
    final servers = [
      server(
        't1',
        'Hop',
        options: '{"type":"vless","shadowtls":{"version":3,"password":"x"}}',
      ),
      server('t2', 'Through', via: 't1'),
      server('t3', 'Plain'),
    ];
    final old = buildSnapshot(
      SnapshotInput(
        vpn: true,
        servers: servers,
        rules: const [],
        serviceRev: 24,
      ),
    );
    expect([for (final t in old.snapshot.tunnels) t.id], ['t3']);
    expect(old.problems.keys, containsAll(['t1', 't2']));
    final unknown = buildSnapshot(
      SnapshotInput(vpn: true, servers: servers, rules: const []),
    );
    expect(
      [for (final t in unknown.snapshot.tunnels) t.id],
      ['t3'],
      reason: 'a service that has not answered is treated as old',
    );
    final fresh = buildSnapshot(
      SnapshotInput(
        vpn: true,
        servers: servers,
        rules: const [],
        serviceRev: 25,
      ),
    );
    expect([for (final t in fresh.snapshot.tunnels) t.id], ['t1', 't2', 't3']);
    expect(fresh.snapshot.tunnels[1].via, 't1');
  });

  test(
    'a server whose hop was left out for another reason is left out too',
    () {
      final b = buildSnapshot(
        SnapshotInput(
          vpn: true,
          servers: [
            server('t1', 'Bad', options: 'not json'),
            server('t2', 'Through', via: 't1'),
          ],
          rules: const [],
          serviceRev: 25,
        ),
      );
      expect(b.snapshot.tunnels, isEmpty);
      expect(b.problems['t1'], contains('not valid'));
      expect(b.problems['t2'], contains('left out'));
    },
  );

  test('sign-in goes out only for a server that asks for it', () {
    const s = {'t1': Secret(username: 'u', password: 'p', keyPassword: 'k')};
    final ovpn = server(
      't1',
      'O',
      protocol: 'openvpn',
      options: 'client\nremote a.example 443 tcp\n',
      needsAuth: true,
      keyEncrypted: true,
    );
    var t = buildSnapshot(
      SnapshotInput(
        vpn: true,
        servers: [ovpn],
        rules: const [],
        secrets: s,
        serviceRev: 25,
      ),
    ).snapshot.tunnels.single;
    expect([t.username, t.password, t.keyPassword], ['u', 'p', 'k']);
    final noAuth = server(
      't1',
      'O',
      protocol: 'openvpn',
      options: 'client\nremote a.example 443 tcp\n',
    );
    t = buildSnapshot(
      SnapshotInput(
        vpn: true,
        servers: [noAuth],
        rules: const [],
        secrets: s,
        serviceRev: 25,
      ),
    ).snapshot.tunnels.single;
    expect([t.username, t.password, t.keyPassword], ['', '', '']);
    final vl = buildSnapshot(
      SnapshotInput(
        vpn: true,
        servers: [server('t1', 'V')],
        rules: const [],
        secrets: s,
        serviceRev: 25,
      ),
    ).snapshot.tunnels.single;
    expect(
      vl.password,
      '',
      reason:
          'a proxy takes its secrets from its options, never from the sign-in',
    );
  });

  test('the server override replaces every remote line and keeps the first one\'s port and protocol', () {
    const p =
        'client\nremote a.example 443 tcp\nremote b.example 1194 udp\ndev tun';
    expect(
      overrideRemote(p, 'vpn.example'),
      'client\nremote vpn.example 443 tcp\ndev tun',
    );
    expect(
      overrideRemote(p, 'vpn.example:8443'),
      'client\nremote vpn.example 8443 tcp\ndev tun',
    );
    expect(
      overrideRemote(p, '[2001:db8::1]:700'),
      'client\nremote 2001:db8::1 700 tcp\ndev tun',
    );
  });

  test('rules: rules turned off and empty custom rules are not sent, a tunnel rule names its server', () {
    final b = buildSnapshot(
      SnapshotInput(
        vpn: true,
        servers: [
          server('t1', 'Alpha'),
          server('t9', 'Chained', via: 't1'),
        ],
        serviceRev: 24,
        rules: [
          rule('none', enabled: false),
          rule('empty', source: 'custom', builder: '{"mode":"or"}'),
          rule(
            'mine',
            source: 'custom',
            action: 'tunnel',
            serverId: 't1',
            builder:
                '{"domain_suffix":["example.org"],"port":[443],"ip_version":6}',
          ),
          rule('gone', action: 'tunnel', serverId: 't9'),
        ],
        listText: (r) => r.name == 'gone' ? 'example.com\n' : null,
      ),
    );
    expect([for (final l in b.snapshot.lists) l.name], ['mine', 'gone']);
    final mine = b.snapshot.lists.first;
    expect(
      [
        mine.format,
        mine.tunnel,
        mine.rules.domainSuffix,
        mine.rules.port,
        mine.rules.ipVersion,
      ],
      [
        'rules',
        'Alpha',
        ['example.org'],
        [443],
        6,
      ],
    );

    expect(b.snapshot.lists.last.text, 'example.com\n');
    // The server is dropped (the service is too old for chains) but the rule still names it: the service blocks that rule, and
    // an empty name would send its traffic through the selected server.
    expect(b.snapshot.tunnels.map((t) => t.id), ['t1']);
    expect(b.snapshot.lists.last.tunnel, 'Chained');
  });
}

void overrideTests() {
  const p = 'client\nremote a.example 443 tcp\n';
  test(
    'a bad server override is refused by name, never put in the profile',
    () {
      for (final bad in [
        'a b',
        'host\nremote evil 1',
        'host:0',
        'host:65536',
        'host:x',
        '2001:db8::1',
        '[zz]:1',
        '',
        '-host-',
        'host:1:2',
      ]) {
        expect(
          () => overrideRemote(p, bad),
          throwsFormatException,
          reason: bad,
        );
      }
      expect(
        () => overrideRemote('client\n', 'host'),
        throwsFormatException,
        reason: 'no remote line to replace',
      );
      final b = buildSnapshot(
        SnapshotInput(
          vpn: true,
          servers: [
            server('t1', 'O', protocol: 'openvpn', options: p, override: 'a b'),
          ],
          rules: const [],
          serviceRev: 25,
        ),
      );
      expect(b.snapshot.tunnels, isEmpty);
      expect(b.problems['t1'], contains('override'));
    },
  );

  test('Prefer server DNS off tells every OpenVPN server to ignore its pushed DNS; on says nothing', () {
    const p = 'client\nremote a.example 443 tcp\n';
    List<bool> flags({required bool prefer}) => [
      for (final t in buildSnapshot(
        SnapshotInput(
          vpn: true,
          rules: const [],
          serviceRev: 27,
          preferServerDns: prefer,
          servers: [
            server('t1', 'A', protocol: 'openvpn', options: p),
            server('t2', 'B', protocol: 'openvpn', options: p),
          ],
        ),
      ).snapshot.tunnels)
        t.noServerDns,
    ];
    expect(flags(prefer: true), [false, false]);
    expect(flags(prefer: false), [true, true]);
  });

  test('Fake IP is sent only when it is on, with its range unless that is the default', () {
    pb.DnsSpec? sent({required bool on, String range = ''}) {
      final b = buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: const [], fakeIp: on, fakeIpRange: range));
      return b.snapshot.hasDns() ? b.snapshot.dns : null;
    }

    expect(sent(on: false, range: '100.64.0.0/16'), isNull);
    expect(sent(on: true)!.fakeIp, isTrue);
    expect(sent(on: true)!.fakeIpRange, '');
    expect(sent(on: true, range: '198.18.0.0/15')!.fakeIpRange, '');
    expect(sent(on: true, range: '100.64.0.0/16')!.fakeIpRange, '100.64.0.0/16');
  });

  test('resolver lists are sent to a service that has them: the rest of the tunnels\' list, and the direct list unless it is the default', () {
    pb.DnsSpec? sent({int? rev = dnsListsRev, List<DnsEntry> more = const [], List<DnsEntry> direct = const [DnsEntry.system]}) {
      final b = buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: const [], dnsType: 'tcp', dnsServer: '8.8.8.8', dnsFallback: more, dnsDirect: direct, serviceRev: rev));
      return b.snapshot.hasDns() ? b.snapshot.dns : null;
    }

    final a = sent(more: const [DnsEntry('udp', '9.9.9.9'), DnsEntry('https', 'https://dns.example.com/q')], direct: const [DnsEntry.system, DnsEntry('tcp', '8.8.4.4')])!;
    expect([for (final r in a.fallback) (r.type, r.server, r.path)], [('', '9.9.9.9', ''), ('https', 'dns.example.com', '/q')]);
    expect([for (final r in a.direct) (r.type, r.server)], [('system', ''), ('tcp', '8.8.4.4')]);
    // The default direct list is sent as nothing, and an older service is sent no list at all.
    expect(sent()!.direct, isEmpty);
    expect(sent(rev: dnsListsRev - 1, more: const [DnsEntry('udp', '9.9.9.9')], direct: const [DnsEntry('tcp', '8.8.4.4')])!.fallback, isEmpty);
    expect(sent(rev: dnsListsRev - 1, direct: const [DnsEntry('tcp', '8.8.4.4')])!.direct, isEmpty);
    // A list alone makes a dns spec, even with the default first resolver.
    final onlyDirect = buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: const [], dnsDirect: const [DnsEntry('udp', '8.8.4.4')], serviceRev: dnsListsRev));
    expect(onlyDirect.snapshot.dns.direct.single.server, '8.8.4.4');
  });

  test('names, cache and UDP settings are sent once changed, and only what the service accepts', () {
    pb.Snapshot sent(SnapshotInput i) => buildSnapshot(i).snapshot;
    final plain = sent(const SnapshotInput(vpn: true, servers: [], rules: [], serviceRev: networkRev));
    expect(plain.hasDns(), isFalse);
    expect(plain.hasTun(), isFalse);
    final s = sent(const SnapshotInput(vpn: true, servers: [], rules: [], serviceRev: networkRev, dnsHosts: '10.0.0.5 nas\nbroken', mdns: true, dnsCacheSize: 4096, dnsStale: true, udpTimeout: 60, udpMapping: 'address_dependent', udpNatMax: 1024));
    expect([for (final h in s.dns.hosts) (h.name, h.addresses.single)], [('nas', '10.0.0.5')]);
    expect((s.dns.mdns, s.dns.noCache, s.dns.cacheSize, s.dns.stale), (true, false, 4096, true));
    expect((s.tun.udpTimeout, s.tun.udpMapping, s.tun.udpFiltering, s.tun.udpNatMax), (60, 'address_dependent', '', 1024));
    // With the cache off, its other settings are not sent: the service refuses them together.
    final off = sent(const SnapshotInput(vpn: true, servers: [], rules: [], serviceRev: networkRev, dnsCache: false, dnsCacheSize: 4096, dnsStale: true));
    expect((off.dns.noCache, off.dns.cacheSize, off.dns.stale), (true, 0, false));
    // The proxy has no tunnel to keep UDP flows in.
    expect(sent(const SnapshotInput(vpn: true, servers: [], rules: [], serviceRev: networkRev, proxyPort: 1080, udpTimeout: 60)).hasTun(), isFalse);
  });

  test('a rule by network goes only to a service that knows the condition: an older one would apply it everywhere', () {
    List<pb.ListSpec> sent(int rev) => buildSnapshot(SnapshotInput(vpn: true, servers: const [], serviceRev: rev, rules: [
          rule('home', source: 'custom', builder: '{"mode":"and","domain_suffix":["bank.com"],"network_type":["wifi"],"wifi_ssid":["Home"],"wifi_bssid":["1c:3b:f3:00:11:22"],"gateway_mac_address":["1c:3b:f3:00:11:23"]}'),
          rule('only', source: 'custom', builder: '{"network_type":["cellular"]}'),
        ])).snapshot.lists;
    final s = sent(networkRev);
    expect(s.length, 2);
    expect([s.first.rules.networkType, s.first.rules.wifiSsid, s.first.rules.wifiBssid, s.first.rules.gatewayMacAddress], [['wifi'], ['Home'], ['1c:3b:f3:00:11:22'], ['1c:3b:f3:00:11:23']]);
    expect(sent(networkRev - 1), isEmpty);
  });

  test('the DHCP resolver goes only to a service that knows it', () {
    List<String> types(int rev) => [for (final r in buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: const [], serviceRev: rev, dnsDirect: const [DnsEntry.dhcp, DnsEntry('tcp', '8.8.4.4')])).snapshot.dns.direct) r.type];
    expect(types(networkRev), ['dhcp', 'tcp']);
    expect(types(networkRev - 1), ['tcp']);
  });

  test('a resolver given by name, port and path is sent whole to a service that has them, and as the default to an older one', () {
    pb.DnsSpec? sent(int? rev) {
      final b = buildSnapshot(SnapshotInput(
        vpn: true,
        servers: const [],
        rules: const [],
        dnsType: 'https',
        dnsServer: 'dns.example.com',
        dnsPort: 8443,
        dnsPath: '/query',
        serviceRev: rev,
      ));
      return b.snapshot.hasDns() ? b.snapshot.dns : null;
    }

    final now = sent(dnsEndpointRev)!;
    expect([now.type, now.server, now.port, now.path], ['https', 'dns.example.com', 8443, '/query']);
    // An older service refuses the whole snapshot for a name, a port or a path, so it is sent the protocol with the default resolver.
    final old = sent(27)!;
    expect([old.type, old.server, old.port, old.path], ['https', '', 0, '']);
  });

  // The raw defaults of the settings screen must be accepted by the service (core: Snapshot.Validate allows only '' as the
  // default of dns type and tun stack).
  test('the settings defaults map to the spellings the service accepts', () {
    final s = buildSnapshot(
      SnapshotInput(
        vpn: true,
        servers: [server('t1', 'A')],
        rules: const [],
        dnsType: 'udp',
        tunStack: 'system',
        serviceRev: 25,
      ),
    ).snapshot;
    expect(s.hasDns(), isFalse);
    expect(s.hasTun(), isFalse);
    final d = buildSnapshot(
      SnapshotInput(
        vpn: true,
        servers: [server('t1', 'A')],
        rules: const [],
        dnsType: 'tls',
        dnsServer: '9.9.9.9',
        tunStack: 'gvisor',
        tunMtu: 1400,
        serviceRev: 25,
      ),
    ).snapshot;
    expect(
      [d.dns.type, d.dns.server, d.tun.stack, d.tun.mtu],
      ['tls', '9.9.9.9', 'gvisor', 1400],
    );
  });

  test('proxy mode: the snapshot carries the proxy and drops the kill switch', () {
    final s = server('s1', 'A');
    final base = SnapshotInput(vpn: true, servers: [s], rules: const [], selectedId: 's1', killSwitch: true, killSwitchLan: true);
    expect(buildSnapshot(base).snapshot.hasProxy(), isFalse, reason: 'no proxy asked for');
    expect(buildSnapshot(base).snapshot.killSwitch, isTrue);
    expect(buildSnapshot(base).snapshot.killSwitchAlways, isFalse);
    // Off is not enough to lose the block: it is sent with the VPN off as well.
    final off = buildSnapshot(SnapshotInput(vpn: false, servers: [s], rules: const [], killSwitch: true, killSwitchAlways: true)).snapshot;
    expect([off.vpn, off.killSwitch, off.killSwitchAlways], [false, true, true]);

    final on = SnapshotInput(
      vpn: true, servers: [s], rules: const [], selectedId: 's1', killSwitch: true, killSwitchAlways: true, killSwitchLan: true,
      proxyPort: 7890, proxyLan: true, proxyUser: 'u', proxyPass: 'pw',
    );
    final snap = buildSnapshot(on).snapshot;
    expect(snap.proxy.port, 7890);
    expect(snap.proxy.lan, isTrue);
    expect(snap.proxy.user, 'u');
    expect(snap.proxy.pass, 'pw');
    expect(snap.killSwitch, isFalse, reason: 'the service refuses the kill switch with the proxy');
    expect([snap.killSwitchAlways, snap.killSwitchLan], [false, false]);
  });

  test('a proxy beside the VPN keeps the tun, the kill switch and Auto; an older service gets none, and never one open to the network', () {
    final s = [server('t1', 'A'), server('t2', 'B')];
    pb.Snapshot snap(int rev, {bool beside = true, String user = ''}) => buildSnapshot(SnapshotInput(
          vpn: true, servers: s, rules: const [], serviceRev: rev, killSwitch: true, tunExclude: '10.8.0.0/24', auto: const AutoPlan(groupId: null, strategy: 'fastest'),
          proxyPort: 7890, proxyLan: true, proxyBeside: beside, proxyUser: user, proxyPass: user,
        )).snapshot;
    final now = snap(shareRev);
    expect([now.proxy.tun, now.proxy.lan, now.proxy.user], [true, true, '']);
    expect([now.killSwitch, now.hasAuto(), now.tun.exclude], [true, true, ['10.8.0.0/24']]);
    expect(snap(shareRev - 1).hasProxy(), isFalse, reason: 'it would take the place of the tun');
    expect(snap(shareRev - 1, beside: false).proxy.lan, isFalse, reason: 'refused with no login');
    expect(snap(shareRev - 1, beside: false, user: 'u').proxy.lan, isTrue);
    expect(snap(shareRev, beside: false).killSwitch, isFalse);
  });

  test('TLS fragmentation is sent only when asked for', () {
    final s = server('s1', 'A');
    final off = buildSnapshot(SnapshotInput(vpn: true, servers: [s], rules: const [], selectedId: 's1')).snapshot;
    expect(off.tlsFragment, isFalse);
    expect(off.tlsRecordFragment, isFalse);
    final on = buildSnapshot(SnapshotInput(vpn: true, servers: [s], rules: const [], selectedId: 's1', tlsFragment: true, tlsRecordFragment: true)).snapshot;
    expect(on.tlsFragment, isTrue);
    expect(on.tlsRecordFragment, isTrue);
  });

  test('networks outside the tunnel are sent as the service accepts them; a bad entry is left out, and proxy mode sends none', () {
    pb.Snapshot snap({int proxy = 0}) => buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: const [], tunExclude: '10.8.0.1/24\nnope\n172.16.0.0/12', proxyPort: proxy)).snapshot;
    expect(snap().tun.exclude, ['10.8.0.0/24']);
    expect(snap(proxy: 1080).hasTun(), isFalse);
  });

  test('addresses in other VPNs are sent as the service accepts them; a bad entry is left out, and proxy mode sends none', () {
    pb.Snapshot snap({int proxy = 0}) => buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: const [], otherVpn: '100.92.0.7\n100.64.0.0/10', proxyPort: proxy)).snapshot;
    expect(snap().killSwitchFrom, ['100.92.0.7']);
    expect(snap(proxy: 1080).killSwitchFrom, isEmpty);
  });

  test('an older service gets no IKEv1 server, and a user name alone is not tried', () {
    BuiltSnapshot build(int rev, String password) => buildSnapshot(SnapshotInput(
      vpn: true,
      rules: const [],
      serviceRev: rev,
      servers: [server('t1', 'old', protocol: 'ikev1', options: '{"server":"a.b"}', needsAuth: true)],
      secrets: {'t1': Secret(username: 'u', password: password)},
    ));
    expect(build(filesRev - 1, 'p').problems.keys, ['t1']);
    final t = build(filesRev, 'p').snapshot.tunnels.single;
    expect((t.protocol, t.username, t.password), ('ikev1', 'u', 'p'));
    expect(build(filesRev, '').snapshot.tunnels.single.username, isEmpty);
  });

  test('SSTP, IKEv2 and OpenConnect servers get their sign-in; an older service gets neither of the first two', () {
    final s = [
      for (final p in ['sstp', 'ikev2', 'openconnect']) server('t-$p', p, protocol: p, options: '{"server":"a.b"}', needsAuth: true),
    ];
    BuiltSnapshot built(int rev) =>
        buildSnapshot(SnapshotInput(vpn: true, servers: s, rules: const [], serviceRev: rev, secrets: {for (final x in s) x.id: const Secret(username: 'u', password: 'p')}));
    final now = built(speedRev);
    expect([for (final t in now.snapshot.tunnels) (t.protocol, t.username, t.password)], [('sstp', 'u', 'p'), ('ikev2', 'u', 'p'), ('openconnect', 'u', 'p')]);
    final old = built(speedRev - 1);
    expect([for (final t in old.snapshot.tunnels) t.protocol], ['openconnect']);
    expect(old.problems.keys, {'t-sstp', 't-ikev2'});
  });

  test('an older service gets none of the new protocols and DNS over HTTPS for HTTP/3', () {
    final s = [
      for (final p in ['masque', 'naive']) server('t-$p', p, protocol: p, options: '{}'),
      server('t-realm', 'realm', protocol: 'hysteria2', options: '{"realm":{}}'),
      server('t-hy', 'hy', protocol: 'hysteria2', options: '{}'),
    ];
    BuiltSnapshot built(int rev) => buildSnapshot(SnapshotInput(vpn: true, servers: s, rules: const [], serviceRev: rev, dnsType: 'h3', dnsServer: '1.1.1.1'));
    expect(built(newProtocolsRev).snapshot.tunnels, hasLength(4));
    expect(built(newProtocolsRev).snapshot.dns.type, 'h3');
    expect([for (final t in built(newProtocolsRev - 1).snapshot.tunnels) t.id], ['t-hy']);
    expect(built(newProtocolsRev - 1).snapshot.dns.type, 'https');
  });

  test('Highest Speed is asked of a service that has it, once an hour; an older one tests the delay', () {
    final s = [server('t1', 'A'), server('t2', 'B'), server('t3', 'C', protocol: 'sstp', options: '{}')];
    pb.AutoSpec sent(int rev) => buildSnapshot(SnapshotInput(vpn: true, servers: s, rules: const [], serviceRev: rev, auto: const AutoPlan(groupId: null, strategy: 'speed'))).snapshot.auto;
    expect([sent(speedRev).strategy, sent(speedRev).intervalSec], ['speed', 3600]);
    expect(sent(speedRev).members, ['t1', 't2']);
    expect(sent(speedRev - 1).strategy, 'fastest');
  });

  group('auto select', () {
    final servers = [for (var i = 1; i <= 4; i++) server('t$i', 'S$i'), server('o1', 'VPN', protocol: 'openvpn', options: '{}')];
    const plan = AutoPlan(groupId: null, strategy: 'stable', activeCount: 3);

    test('an interval or sticky time left at the default is sent as the app\'s number', () {
      pb.AutoSpec? spec(AutoPlan p) => p.spec(servers, url: 'u', timeoutSec: 5);
      expect(spec(const AutoPlan(groupId: null, strategy: 'sticky'))!.intervalSec, 300);
      expect(spec(const AutoPlan(groupId: null, strategy: 'sticky'))!.stickyTtlSec, 600);
      expect(spec(const AutoPlan(groupId: null, strategy: 'gaming'))!.intervalSec, 60);
      expect(spec(const AutoPlan(groupId: null, strategy: 'gaming'))!.stickyTtlSec, 0);
      expect(spec(const AutoPlan(groupId: null, strategy: 'sticky', intervalS: 300, stickyTtlS: 60))!.intervalSec, 300);
    });

    test('the group\'s usable servers are the members, in order, with no session protocol; the seed stays the saved choice', () {
      final s = buildSnapshot(SnapshotInput(vpn: true, servers: servers, rules: const [], selectedId: 't2', auto: plan, testUrl: 'http://cp.cloudflare.com/generate_204', testTimeoutSec: 5)).snapshot;
      expect(s.hasAuto(), isTrue);
      expect(s.auto.strategy, 'stable');
      expect(s.auto.activeCount, 3);
      expect(s.auto.members, ['t1', 't2', 't3', 't4']);
      expect(s.auto.url, 'http://cp.cloudflare.com/generate_204');
      expect(s.auto.timeoutSec, 5);
      expect(s.selected, 't2');
    });

    test('a subset narrows the members; fewer than two is no Auto; proxy mode and an off VPN send none', () {
      const sub = AutoPlan(groupId: null, strategy: 'fastest', hasSubset: true, subset: {'t1', 't3', 'gone'});
      expect(buildSnapshot(SnapshotInput(vpn: true, servers: servers, rules: const [], auto: sub)).snapshot.auto.members, ['t1', 't3']);
      const one = AutoPlan(groupId: null, strategy: 'fastest', hasSubset: true, subset: {'t1'});
      expect(buildSnapshot(SnapshotInput(vpn: true, servers: servers, rules: const [], auto: one)).snapshot.hasAuto(), isFalse);
      expect(buildSnapshot(SnapshotInput(vpn: true, servers: servers, rules: const [], auto: plan, proxyPort: 7890, proxyPass: 'x', proxyUser: 'u')).snapshot.hasAuto(), isFalse);
      expect(buildSnapshot(SnapshotInput(vpn: false, servers: servers, rules: const [], auto: plan)).snapshot.hasAuto(), isFalse);
    });

    test('a country narrows the members to the servers that are in it now', () {
      final some = [for (final (i, s) in servers.indexed) s.copyWith(country: const ['DE', 'XC', 'DE', 'NL'][i % 4])];
      pb.Snapshot of(String country) => buildSnapshot(SnapshotInput(vpn: true, servers: some, rules: const [], auto: AutoPlan(groupId: null, strategy: 'fastest', country: country))).snapshot;
      expect(of('DE').auto.members, [for (final s in autoMembers(some, null)) if (s.country == 'DE') s.id]);
      expect(of('DE').auto.members.length, greaterThan(1));
      expect(of('SE').hasAuto(), isFalse, reason: 'never the whole group instead');
    });

    test('a per-connection strategy and its TTL reach the spec', () {
      const sticky = AutoPlan(groupId: null, strategy: 'sticky', stickyTtlS: 300);
      final s = buildSnapshot(SnapshotInput(vpn: true, servers: servers, rules: const [], auto: sticky)).snapshot;
      expect(s.auto.strategy, 'sticky');
      expect(s.auto.stickyTtlSec, 300);
    });

    test('the latency options follow the test settings', () {
      final s = buildSnapshot(SnapshotInput(vpn: true, servers: servers, rules: const [], testUrl: 'http://x.example/', testTimeoutSec: 4)).snapshot;
      expect(s.latency.method, '');
      expect(s.latency.timeoutMs, 4000);
      expect(s.latency.url, 'http://x.example/');
    });

    test('only a group with three usable servers is eligible', () {
      expect(autoMembers(servers, null).length, 4);
      expect(autoMembers(servers.take(2), null).length < autoMinServers, isTrue);
    });
  });

  group('ordered rules', () {
    List<String> names(BuiltSnapshot b) => [for (final l in b.snapshot.lists) l.name];
    final rules = [
      rule('Tunnel', action: 'tunnel'),
      rule('IPv6', builtin: 'ipv6', source: 'builtin', action: 'block', enabled: true),
      rule('LAN', builtin: 'lan', source: 'builtin'),
      rule('Ads', builtin: 'ads', source: 'builtin', action: 'block', url: 'https://example.com/ads.srs'),
      rule('Direct'),
    ];

    final set = Uint8List.fromList([1, 2, 3]);
    test('only threat protection is marked, and only while it blocks', () {
      List<bool> marked(String action) => [
        for (final l in buildSnapshot(SnapshotInput(
          vpn: true,
          servers: const [],
          rules: [rule('T', builtin: 'threats', source: 'builtin', action: action, url: 'https://example.com/t.srs'), rules[3]],
          serviceRev: orderedRev,
          listSets: (_) => [set],
        )).snapshot.lists)
          l.threat,
      ];
      expect(marked('block'), [true, false]);
      expect(marked('direct'), [false, false]);
    });

    test('a service that keeps the order gets the rules as they are; an older one by action, as it applies them', () {
      final now = buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: rules, serviceRev: orderedRev, listText: (r) => 'x.example\n', listSets: (_) => [set]));
      expect(names(now), ['Tunnel', 'LAN', 'Ads', 'Direct']);
      expect(now.snapshot.ordered, isTrue);
      final old = buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: rules, serviceRev: orderedRev - 1, listText: (r) => 'x.example\n', listSets: (_) => [set]));
      expect(names(old), ['LAN', 'Direct', 'Tunnel'], reason: 'rule-sets need a service that reads them');
      expect(old.snapshot.ordered, isFalse);
    });

    test('Block IPv6 is the snapshot switch, never a list; built-in rules carry their own fields or their rule-sets', () {
      final b = buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: rules, serviceRev: orderedRev, listText: (r) => 'x.example\n', listSets: (_) => [set]));
      expect(b.snapshot.blockIpv6, isTrue);
      final lan = b.snapshot.lists.firstWhere((l) => l.name == 'LAN');
      expect([lan.format, lan.rules.ipCidr], ['rules', contains('192.168.0.0/16')]);
      final ads = b.snapshot.lists.firstWhere((l) => l.name == 'Ads');
      expect([ads.format, ads.rules.ruleSets.single], ['rules', set]);
      final notYet = buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: rules, serviceRev: orderedRev, listSets: (_) => null));
      expect(names(notYet), isNot(contains('Ads')), reason: 'nothing to match before its sets are in');
      final off = buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: [rule('IPv6', builtin: 'ipv6', source: 'builtin', enabled: false)], serviceRev: orderedRev));
      expect(off.snapshot.blockIpv6, isFalse);
    });

    test('the apps rule is a rule of applications on a computer; on Android its apps are left out of the VPN, while routing is on', () {
      final apps = [
        rule('Apps', builtin: 'apps', source: 'builtin', builder: appsSpec(['/Applications/Bank.app', '/Applications/Game.app'])),
        rule('Direct'),
      ];
      SnapshotInput input({bool android = false, bool listsOn = true}) =>
          SnapshotInput(vpn: true, servers: const [], rules: apps, serviceRev: orderedRev, listText: (r) => 'x.example\n', appsOutsideVpn: android, listsOn: listsOn);
      final mac = buildSnapshot(input()).snapshot;
      expect(mac.lists.first.rules.applications, ['/Applications/Bank.app', '/Applications/Game.app']);
      expect(mac.excludeApps, isEmpty);
      final android = buildSnapshot(input(android: true)).snapshot;
      expect([for (final l in android.lists) l.name], ['Direct']);
      expect(android.excludeApps, ['/Applications/Bank.app', '/Applications/Game.app']);
      expect(buildSnapshot(input(android: true, listsOn: false)).snapshot.excludeApps, isEmpty);
      final none = buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: [rule('Apps', builtin: 'apps', source: 'builtin')], serviceRev: orderedRev));
      expect(none.snapshot.lists, isEmpty, reason: 'no apps picked yet: nothing to match');
    });

    test('the final route is the profile\'s, naming its server', () {
      final b = buildSnapshot(SnapshotInput(vpn: true, servers: [server('t1', 'Alpha')], rules: const [], finalAction: 'tunnel', finalServerId: 't1'));
      expect([b.snapshot.final_4.action, b.snapshot.final_4.tunnel], ['tunnel', 'Alpha']);
      final d = buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: const [], finalAction: 'direct'));
      expect([d.snapshot.final_4.action, d.snapshot.final_4.tunnel], ['direct', '']);
    });

    test("a custom rule's rule-sets ride with its fields; not downloaded yet, an and or inverted rule waits for them", () {
      Rule custom(String spec) => rule('C', source: 'custom', builder: spec, url: 'https://example.com/a.srs');
      BuiltSnapshot build(Rule r, {List<Uint8List>? sets, int rev = orderedRev}) =>
          buildSnapshot(SnapshotInput(vpn: true, servers: const [], rules: [r], serviceRev: rev, listSets: (_) => sets));
      expect(build(custom('{"domain":["a.example"]}'), sets: [set]).snapshot.lists.single.rules.ruleSets.single, set);
      expect(build(custom('{}'), sets: [set]).snapshot.lists.single.rules.ruleSets, hasLength(1), reason: 'addresses alone make a rule');
      expect(build(custom('{"domain":["a.example"]}')).snapshot.lists.single.rules.ruleSets, isEmpty, reason: 'or: the fields alone match a part of it');
      expect(build(custom('{"mode":"and","domain":["a.example"]}')).snapshot.lists, isEmpty);
      expect(build(custom('{"domain":["a.example"]}'), sets: [set], rev: orderedRev - 1).snapshot.lists, isEmpty, reason: 'an older service would drop the sets');
    });
  });
}
