import 'dart:math';

import 'package:splitroute/models/models.dart';

/// Fake data for the UI-only build. Delete this file when the logic layer arrives.
abstract final class MockData {
  static const subscriptions = [
    Subscription(id: 'nord', name: 'Nordlight VPN', usedGb: 182.4, totalGb: 300, expiresInDays: 21, updatedMinutesAgo: 42),
    Subscription(id: 'aurora', name: 'Aurora Net', usedGb: 291, totalGb: 300, expiresInDays: 4, updatedMinutesAgo: 190),
  ];

  static const servers = [
    Server(id: 's1', name: 'Frankfurt 01', protocol: 'VLESS · Reality', flag: '🇩🇪', groupId: 'nord'),
    Server(id: 's2', name: 'Frankfurt 02', protocol: 'VLESS · Reality', flag: '🇩🇪', groupId: 'nord'),
    Server(id: 's3', name: 'Amsterdam 01', protocol: 'Hysteria2', flag: '🇳🇱', groupId: 'nord'),
    Server(id: 's4', name: 'Stockholm 01', protocol: 'Trojan', flag: '🇸🇪', groupId: 'nord'),
    Server(id: 's5', name: 'Helsinki 01', protocol: 'VMess · WS', flag: '🇫🇮', groupId: 'nord'),
    Server(id: 's6', name: 'London 01', protocol: 'TUIC', flag: '🇬🇧', groupId: 'nord'),
    Server(id: 's7', name: 'New York 01', protocol: 'VLESS · gRPC', flag: '🇺🇸', groupId: 'nord'),
    Server(id: 's8', name: 'Tokyo 01', protocol: 'Hysteria2', flag: '🇯🇵', groupId: 'nord'),
    Server(id: 'a1', name: 'Istanbul Edge', protocol: 'VLESS · WS', flag: '☁️', groupId: 'aurora', cdn: true),
    Server(id: 'a2', name: 'Singapore 01', protocol: 'Trojan', flag: '🇸🇬', groupId: 'aurora'),
    Server(id: 'a3', name: 'Toronto 01', protocol: 'Shadowsocks', flag: '🇨🇦', groupId: 'aurora'),
    Server(id: 'a4', name: 'Paris 01', protocol: 'VMess · TCP', flag: '🇫🇷', groupId: 'aurora'),
    Server(id: 'h1', name: 'Home WireGuard', protocol: 'WireGuard', flag: '🇳🇱'),
    Server(id: 'h2', name: 'Office OpenVPN', protocol: 'OpenVPN', flag: '🇩🇪', needsAuth: true),
    Server(id: 'h3', name: 'VPS Oslo', protocol: 'Shadowsocks', flag: '🇳🇴'),
  ];

  static const profiles = [RoutingProfile('p1', 'Default'), RoutingProfile('p2', 'Work')];

  static const rules = [
    RoutingRule(id: 'r1', name: 'Local & private networks', note: 'Ready-made · 14 entries', action: RuleAction.direct, entries: 14),
    RoutingRule(id: 'r2', name: 'Ads & trackers', note: 'Ready-made · 48 210 entries', action: RuleAction.block, entries: 48210),
    RoutingRule(id: 'r3', name: 'Streaming', note: 'Ready-made · 1 904 entries', action: RuleAction.tunnel, serverId: 's1', entries: 1904),
    RoutingRule(
        id: 'r4', name: 'Iran domains', note: 'URL · updated 3 h ago · 6 120 entries', action: RuleAction.direct, kind: RuleKind.url, entries: 6120),
    RoutingRule(
        id: 'r5',
        name: 'Social networks',
        note: 'URL · download failed',
        action: RuleAction.tunnel,
        kind: RuleKind.url,
        problem: 'Could not reach raw.githubusercontent.com'),
    RoutingRule(id: 'r6', name: 'Work apps', note: 'Custom · 3 fields', action: RuleAction.tunnel, serverId: 'h1', kind: RuleKind.custom, entries: 3),
    RoutingRule(id: 'r7', name: 'Banks', note: 'File · 212 entries', action: RuleAction.direct, kind: RuleKind.file, entries: 212),
  ];

  /// A deterministic history for a range: the same range always draws the same charts.
  static List<StatBucket> stats(StatsRange range, DateTime now) {
    final rnd = Random(range.index * 977 + 13);
    final (count, step) = switch (range) {
      StatsRange.today => (24, const Duration(hours: 1)),
      StatsRange.week => (7, const Duration(days: 1)),
      StatsRange.month => (30, const Duration(days: 1)),
      StatsRange.threeMonths => (13, const Duration(days: 7)),
    };
    final scale = switch (range) {
      StatsRange.today => 1.0,
      StatsRange.week => 14.0,
      StatsRange.month => 14.0,
      StatsRange.threeMonths => 90.0,
    };
    final end = range == StatsRange.today ? DateTime(now.year, now.month, now.day, now.hour + 1) : DateTime(now.year, now.month, now.day + 1);
    return List.generate(count, (i) {
      final start = end.subtract(step * (count - i));
      final active = range != StatsRange.today || (start.hour >= 7 && start.hour <= 23);
      final wave = 0.35 + 0.65 * (sin(i / count * pi * 2.4 + 1) + 1) / 2;
      final k = active ? wave * (0.4 + rnd.nextDouble()) : 0.02 * rnd.nextDouble();
      final pd = (k * 420e6 * scale).round();
      final dd = (k * 160e6 * scale * (0.5 + rnd.nextDouble())).round();
      final pu = (pd * 0.09).round();
      final du = (dd * 0.12).round();
      final secs = step.inSeconds * (active ? 0.9 : 0.1);
      return StatBucket(
        start: start,
        end: start.add(step),
        proxyDown: pd,
        directDown: dd,
        proxyUp: pu,
        directUp: du,
        avgDown: (pd + dd) / secs,
        peakDown: ((pd + dd) / secs * (2.2 + rnd.nextDouble() * 3)).round(),
        avgUp: (pu + du) / secs,
        peakUp: ((pu + du) / secs * (2 + rnd.nextDouble() * 3)).round(),
      );
    });
  }
}
