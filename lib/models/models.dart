import 'package:flutter/foundation.dart';

/// UI-only models. The logic layer (Go `client` over FFI) replaces what fills them later; the widgets only read these.

/// What the big connect button shows.
enum Phase { off, connecting, on, failed }

class Server {
  const Server({required this.id, required this.name, required this.protocol, this.kind = '', required this.flag, this.groupId, this.cdn = false, this.needsAuth = false});

  final String id;
  final String name;
  /// What the list shows (`VLESS · Reality`).
  final String protocol;

  /// The stored protocol name (`vless`, `openvpn`).
  final String kind;

  /// A flag emoji: the country the server's traffic leaves from when the service has looked it up, else the one its name starts with, else
  /// where its address is. Empty when none is known.
  final String flag;

  /// The subscription's id, or null for a server added by hand.
  final String? groupId;
  final bool cdn;
  final bool needsAuth;
}

class Subscription {
  const Subscription({required this.id, required this.name, this.usedGb, this.totalGb, this.expiresInDays, this.expiresAt, this.updatedMinutesAgo = 0, this.webPageUrl = '', this.supportUrl = ''});

  final String id;
  final String name;
  final double? usedGb;
  final double? totalGb;
  final int? expiresInDays;

  /// When it ends, for what a day count is too coarse for (the last day).
  final DateTime? expiresAt;
  final int updatedMinutesAgo;

  /// What the provider's headers named (http or https), or empty.
  final String webPageUrl;
  final String supportUrl;

  double? get leftShare => (usedGb == null || totalGb == null || totalGb == 0) ? null : ((totalGb! - usedGb!) / totalGb!).clamp(0, 1);
}

/// A server test result: milliseconds, or null for a timeout.
@immutable
class PingResult {
  const PingResult(this.ms);
  final int? ms;
}

/// What a rule does with what it matches. `none` keeps the rule without applying it (the service never sees it).
enum RuleAction { direct, block, tunnel }

enum RuleKind { ready, url, file, custom, builtin }

class RoutingRule {
  const RoutingRule({
    required this.id,
    required this.name,
    required this.note,
    required this.action,
    this.serverId,
    this.kind = RuleKind.ready,
    this.builtin,
    this.enabled = true,
    this.country,
    this.apps = const [],
    this.entries = 0,
    this.problem,
    this.progress,
  });

  final String id;

  /// The stored name; a built-in rule shows a translated one.
  final String name;

  /// What it is and how much it holds (`Custom · 2 entries`).
  final String note;
  final RuleAction action;
  final String? serverId;
  final RuleKind kind;

  /// Set for one of the rules every profile has (`BuiltinRule.name`): it can't be renamed, changed or removed.
  final String? builtin;
  final bool enabled;

  /// The country rule's country code.
  final String? country;

  /// The apps rule's apps (`appsOf`).
  final List<String> apps;
  final int entries;

  /// A failed download or import, shown under the row with a retry.
  final String? problem;

  /// A download in progress, 0 to 1.
  final double? progress;

  RoutingRule withProgress(double p) => RoutingRule(
    id: id,
    name: name,
    note: note,
    action: action,
    serverId: serverId,
    kind: kind,
    builtin: builtin,
    enabled: enabled,
    country: country,
    apps: apps,
    entries: entries,
    problem: problem,
    progress: p,
  );
}

class RoutingProfile {
  const RoutingProfile(this.id, this.name);
  final String id;
  final String name;
}

enum StatsRange { today, week, month, threeMonths }

class StatBucket {
  const StatBucket({
    required this.start,
    required this.end,
    required this.proxyDown,
    required this.directDown,
    required this.proxyUp,
    required this.directUp,
    required this.avgDown,
    required this.peakDown,
    required this.avgUp,
    required this.peakUp,
  });

  final DateTime start;
  final DateTime end;
  final int proxyDown, directDown, proxyUp, directUp;

  /// Bytes per second.
  final double avgDown, avgUp;
  final int peakDown, peakUp;

  int get down => proxyDown + directDown;
  int get up => proxyUp + directUp;
}

@immutable
class LatencyResult {
  const LatencyResult({required this.pingMs, required this.jitterMs, required this.loss, required this.serverId, this.at});
  final int pingMs;
  final int jitterMs;

  /// 0 to 1.
  final double loss;
  final String serverId;

  /// When the run's last request ended.
  final DateTime? at;
}
