import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/leak.dart';
import '../domain/sync.dart';
import '../net/http.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'latency.dart' show autoPooledProvider, effectiveServerIdProvider;
import 'prefs.dart';
import 'services.dart';
import 'test_history.dart';

/// In the order they are shown.
enum LeakCheck { address, ipv6, dns, webrtc }

/// One check's answer. [seen] is what gave the verdict, and [rule] the service's words on the rule that sent it outside the VPN.
class LeakAnswer {
  const LeakAnswer(this.verdict, {this.seen = const [], this.rule});
  final LeakVerdict verdict;
  final List<String> seen;
  final pb.RouteResult? rule;
}

class LeakState {
  const LeakState({this.running = false, this.answers = const {}, this.own, this.exit, this.tunnel = '', this.at = 0});
  final bool running;
  final Map<LeakCheck, LeakAnswer> answers;

  /// The address outside the VPN, and the server's.
  final pb.ExitIpResponse? own, exit;

  /// The id of the server that was tested; empty for a pool of them.
  final String tunnel;

  /// When it finished, in milliseconds.
  final int at;
  bool get done => !running && answers.length == LeakCheck.values.length;

  /// The worst of the answers.
  LeakVerdict get verdict {
    for (final v in [LeakVerdict.leak, LeakVerdict.byRule, LeakVerdict.unknown]) {
      if (answers.values.any((a) => a.verdict == v)) return v;
    }
    return LeakVerdict.safe;
  }

  /// The server's address stays; every other one may be the person's own and is masked.
  String _mask(String seen) => seen == exit?.ip && seen != own?.ip ? seen : maskAddress(seen);

  Map<String, Object?> toJson() => {
    'at': at,
    'tunnel': tunnel,
    'own': addressToJson(maskedAddress(own)),
    'exit': addressToJson(exit != null && exit!.ip == own?.ip ? maskedAddress(exit) : exit),
    'answers': {
      for (final MapEntry(:key, value: a) in answers.entries)
        key.name: {
          'verdict': a.verdict.name,
          'seen': [for (final s in a.seen) _mask(s)],
          if (a.rule case final r?) 'rule': {'kind': r.kind, 'list': r.list, 'tunnel': r.tunnel},
        },
    },
  };

  /// Null for what isn't a finished test.
  static LeakState? fromJson(Object? json) {
    try {
      final j = json as Map<String, dynamic>;
      final all = j['answers'] as Map<String, dynamic>;
      List<String> seen(LeakCheck k) => [...((all[k.name] as Map)['seen'] as List).cast<String>()];
      return LeakState(
        at: j['at'] as int,
        tunnel: j['tunnel'] as String,
        own: addressFromJson(j['own']),
        exit: addressFromJson(j['exit']),
        answers: {
          for (final k in LeakCheck.values)
            k: switch (all[k.name]) {
              {'verdict': final String v, 'rule': {'kind': final String kind, 'list': final String list, 'tunnel': final String tunnel}} =>
                LeakAnswer(LeakVerdict.values.byName(v), seen: seen(k), rule: pb.RouteResult(kind: kind, list: list, tunnel: tunnel)),
              {'verdict': final String v} when v != LeakVerdict.byRule.name => LeakAnswer(LeakVerdict.values.byName(v), seen: seen(k)),
              _ => throw const FormatException('not a leak test'),
            },
        },
      );
    } catch (_) {
      return null;
    }
  }
}

final leakHistoryProvider = NotifierProvider<TestHistory<LeakState>, List<LeakState>>(() => TestHistory('leak_test', at: (s) => s.at, toJson: (s) => s.toJson(), fromJson: LeakState.fromJson));

/// What the test does to the network, from this process: its traffic takes the way every other program's takes. Replaced in tests.
class LeakProbe {
  LeakProbe(this.fetcher);
  final Fetcher fetcher;

  Future<String> get(String url) async {
    final r = await fetcher.get(Uri.parse(url), limit: 64 << 10).timeout(const Duration(seconds: 10));
    if (r.status != 200) throw FetchError('HTTP ${r.status}');
    return r.text;
  }

  /// Asks the system for a name; that it has no address doesn't matter, who asked for it does.
  Future<void> lookup(String name) async {
    try {
      await InternetAddress.lookup(name).timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  /// The address a STUN server saw, or null when none answered.
  Future<String?> stun(String host, int port) async {
    RawDatagramSocket? socket;
    try {
      final to = (await InternetAddress.lookup(host, type: InternetAddressType.IPv4).timeout(const Duration(seconds: 5))).first;
      final s = socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      final request = stunRequest(Random.secure());
      final got = Completer<String?>();
      s.listen((_) {
        final d = s.receive();
        final a = d == null ? null : stunAddress(request, d.data);
        if (a != null && !got.isCompleted) got.complete(a);
      }, onError: (Object _) {});
      for (var i = 0; i < 3 && !got.isCompleted; i++) {
        s.send(request, to, port);
        await Future.any([got.future, Future<void>.delayed(const Duration(seconds: 1))]);
      }
      return got.isCompleted ? await got.future : null;
    } catch (_) {
      return null;
    } finally {
      socket?.close();
    }
  }

  /// This device's own public IPv6 addresses.
  Future<List<String>> ownIpv6() async => [
    for (final i in await NetworkInterface.list(type: InternetAddressType.IPv6))
      for (final a in i.addresses)
        if (a.rawAddress[0] & 0xe0 == 0x20) a.address.split('%').first,
  ];
}

final leakProbeProvider = Provider<LeakProbe>((ref) => LeakProbe(ref.watch(fetcherProvider)));

class LeakNotifier extends Notifier<LeakState> {
  static const addressHost = 'api4.ipify.org', ipv6Host = 'api6.ipify.org', dnsHost = 'bash.ws';
  static const stunHosts = [('stun.cloudflare.com', 3478), ('stun.l.google.com', 19302)];
  int _run = 0;

  LeakState get _last => ref.read(leakHistoryProvider).firstOrNull ?? const LeakState();

  @override
  LeakState build() {
    // A test is about one connection: one that changes under it ends it, and the last result stands.
    ref.listen(prefsProvider.select((p) => (p.get(D.vpnOn), p.get(D.selectedServer), p.get(D.autoGroup), p.get(D.proxyMode))), (_, _) {
      _run++;
      if (state.running) state = _last;
    });
    ref.listen(leakHistoryProvider, (_, _) {
      if (!state.running) state = _last;
    });
    ref.onDispose(() => _run++);
    return _last;
  }

  Future<void> start() async {
    if (state.running) return;
    final run = ++_run;
    state = const LeakState(running: true);
    final s = await _test(run, (s) => state = s);
    if (s == null) return;
    state = s;
    ref.read(leakHistoryProvider.notifier).add(s);
  }

  /// A test nobody asked for: nothing shows that it runs. Null when another one runs or the connection changed under it.
  Future<LeakState?> check() async => state.running ? null : _test(++_run, (_) {});

  /// Shows the result of a [check] as the last one, without keeping it.
  void show(LeakState s) {
    if (!state.running) state = s;
  }

  /// The same, and keeps it.
  void keep(LeakState s) {
    show(s);
    ref.read(leakHistoryProvider.notifier).add(s);
  }

  /// The finished test, or null when it was ended; [show] gets it as it goes.
  Future<LeakState?> _test(int run, void Function(LeakState) show) async {
    final api = ref.read(apiProvider), probe = ref.read(leakProbeProvider);
    final fakeIp = ref.read(prefsProvider).get(K.fakeIp);
    final tunnel = ref.read(autoPooledProvider) ? '' : ref.read(effectiveServerIdProvider);
    final (own, exit) = await (_orNull(api.directIp()), _orNull(api.exitIp())).wait;
    if (run != _run) return null;
    var s = LeakState(running: true, own: own, exit: exit);
    show(s);
    Future<void> check(LeakCheck c, Future<LeakAnswer> Function() ask) async {
      LeakAnswer a;
      try {
        a = await ask();
      } catch (_) {
        a = const LeakAnswer(LeakVerdict.unknown);
      }
      s = LeakState(running: true, own: own, exit: exit, answers: {...s.answers, c: a});
      if (run == _run) show(s);
    }

    await Future.wait([
      check(LeakCheck.address, () => _address(api, probe, own, exit)),
      check(LeakCheck.dns, () => _dns(api, probe, own, fakeIp)),
      check(LeakCheck.webrtc, () => _webrtc(api, probe, own, exit)),
      check(LeakCheck.ipv6, () => _ipv6(api, probe)),
    ]);
    if (run != _run) return null;
    return LeakState(own: own, exit: exit, answers: s.answers, tunnel: tunnel, at: DateTime.now().millisecondsSinceEpoch);
  }

  static Future<pb.ExitIpResponse?> _orNull(Future<pb.ExitIpResponse> f) async {
    try {
      return await f;
    } catch (_) {
      return null;
    }
  }

  /// A leak that a rule explains isn't one: the site goes outside because the person said so.
  static Future<LeakAnswer> _explain(ServiceApi api, LeakVerdict v, List<String> seen, String host) async {
    if (v != LeakVerdict.leak) return LeakAnswer(v, seen: seen);
    try {
      final r = await api.routeTest(host);
      if (r.action == 'direct' || r.kind == 'bypass') return LeakAnswer(LeakVerdict.byRule, seen: seen, rule: r);
    } catch (_) {}
    return LeakAnswer(v, seen: seen);
  }

  static Future<LeakAnswer> _address(ServiceApi api, LeakProbe probe, pb.ExitIpResponse? own, pb.ExitIpResponse? exit) async {
    final seen = _ip(await probe.get('https://$addressHost/?format=json'));
    return _explain(api, judgeAddress(seen, own: own?.ip, exit: exit?.ip), [seen], addressHost);
  }

  static Future<LeakAnswer> _dns(ServiceApi api, LeakProbe probe, pb.ExitIpResponse? own, bool fakeIp) async {
    final id = (await probe.get('https://$dnsHost/id')).trim();
    if (!RegExp(r'^[0-9a-zA-Z]{4,64}$').hasMatch(id)) throw const FormatException('not an id');
    await Future.wait([for (var i = 1; i <= 8; i++) probe.lookup('$i.$id.$dnsHost')]);
    final all = parseResolvers(await probe.get('https://$dnsHost/dnsleak/test/$id?json'));
    // With fake addresses the names are never looked up on this side: the server does it.
    if (all.isEmpty && fakeIp) return const LeakAnswer(LeakVerdict.safe);
    final networks = {for (final r in all) [r.network.isEmpty ? r.ip : r.network, if (r.country.isNotEmpty) r.country].join(', ')};
    return _explain(api, judgeResolvers(all, own?.asn ?? 0), networks.toList(), dnsHost);
  }

  static Future<LeakAnswer> _webrtc(ServiceApi api, LeakProbe probe, pb.ExitIpResponse? own, pb.ExitIpResponse? exit) async {
    for (final (host, port) in stunHosts) {
      final seen = await probe.stun(host, port);
      if (seen != null) return _explain(api, judgeAddress(seen, own: own?.ip, exit: exit?.ip), [seen], '$host:$port');
    }
    return const LeakAnswer(LeakVerdict.safe);
  }

  static Future<LeakAnswer> _ipv6(ServiceApi api, LeakProbe probe) async {
    final String seen;
    try {
      seen = _ip(await probe.get('https://$ipv6Host/?format=json'));
    } catch (_) {
      return const LeakAnswer(LeakVerdict.safe); // no site is reached over IPv6
    }
    final own = await probe.ownIpv6();
    return _explain(api, own.any((a) => sameLine(a, seen)) ? LeakVerdict.leak : LeakVerdict.safe, [seen], ipv6Host);
  }

  static String _ip(String body) {
    final ip = '${(jsonDecode(body) as Map)['ip']}';
    if (InternetAddress.tryParse(ip) == null) throw const FormatException('not an address');
    return ip;
  }
}

final leakProvider = NotifierProvider<LeakNotifier, LeakState>(LeakNotifier.new);
