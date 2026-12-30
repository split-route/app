import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitroute/domain/auto_connect.dart' show NetworkNow;
import 'package:splitroute/domain/hotkey.dart';
import 'package:splitroute/domain/sync.dart';
import 'package:splitroute/link/daemon_link.dart';
import 'package:splitroute/link/service_installer.dart';
import 'package:splitroute/models/models.dart' as ui;
import 'package:splitroute/native/native_api.dart';
import 'package:splitroute/net/http.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/state/site_icons.dart';
import 'package:splitroute/store/database.dart';
import 'package:splitroute/store/files.dart';
import 'package:splitroute/store/repository.dart';
import 'package:splitroute/store/secrets.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import 'mock_data.dart';

/// A service that behaves like the real one closely enough for the screens: what it was last applied is what it reports, a
/// selected server connects, the others are ready, a server that needs a sign-in waits for it.
class FakeService implements ServiceApi {
  pb.Snapshot? applied;

  /// Every snapshot that arrived, oldest first.
  final history = <pb.Snapshot>[];
  String _bootId = 'fake-boot';
  String version = 'fake';
  int connectedSince = 0;
  final _rnd = Random(3);
  double _down = 3e6, _up = 3e5;
  bool down = false;
  int apiRev = requiredApiRev;

  /// A password the server refuses: a tunnel signing in with it reads as failed with the core's wording.
  String? refusedPassword;
  String refusedError = 'username or password refused by the server: AUTH_FAILED';

  /// Set: Auto select has moved the route to this tunnel (the others, loaded, read as disconnected like the real service's).
  String? autoCurrent;

  /// With [autoCurrent]: the active set Auto spreads the connections over.
  List<String> autoPool = const [];

  /// The state and the error of the server in use when it isn't connected: `reconnecting` for `no_answer` or `no_internet`, or `failed`.
  (String, String)? trouble;

  /// What status reports as the last measurement of the default server.
  pb.LatencyStatus? measured;

  /// What status reports as blocked threats.
  final threats = <pb.BlockedRequest>[];

  /// What status says of WARP; `down` until there is another account than the one named in [warpGone].
  pb.WarpStatus? warpState;
  String? warpGone;

  /// A server's time in ms for `test`; null in the map is a miss, an absent key is the random default.
  final latency = <String, int?>{};
  GrpcError? testError;

  /// What status reports as each server's exit, and what serverCountries answers (after [countriesGate], when one is set).
  final exits = <String, pb.ExitInfo>{};
  final countries = <String, String>{};
  Completer<void>? countriesGate;
  var countriesAsked = 0;
  void Function(List<String> ids)? onCountries;

  @override
  Future<pb.StatusResponse?> status() async {
    if (down) return null;
    final s = applied;
    final r = pb.StatusResponse(version: version, apiRev: apiRev, bootId: _bootId, running: s?.vpn ?? false, killSwitch: pb.KillSwitchStatus(armed: s != null && s.killSwitch && (s.vpn || s.killSwitchAlways)));
    r.exits.addAll(exits);
    if (measured != null) r.latency = measured!;
    r.threats.addAll(threats);
    if (warpState != null) r.warp = warpState!;
    if (s != null && s.vpn) {
      for (final t in s.tunnels) {
        final state = autoCurrent != null ? (t.id == autoCurrent ? 'connected' : 'disconnected') : t.id == s.selected ? (t.needsAuth && t.password.isEmpty ? 'needs_auth' : 'connected') : 'ready';
        final refused = t.id == s.selected && t.needsAuth && t.password.isNotEmpty && t.password == refusedPassword;
        r.tunnels[t.id] = refused
            ? pb.TunnelStatus(state: 'failed', error: refusedError)
            : pb.TunnelStatus(state: state == 'connected' ? trouble?.$1 ?? state : state, error: state == 'connected' ? trouble?.$2 : null);
      }
      if (r.tunnels.values.any((t) => t.state == 'connected')) r.connectedSinceMs = Int64(connectedSince);
      if (autoCurrent != null) r.auto = pb.AutoStatus(current: autoCurrent, pooled: autoPool.isNotEmpty, active: autoPool);
    }
    return r;
  }

  @override
  Future<void> apply(pb.Snapshot s) async {
    if (!(applied?.vpn ?? false) && s.vpn) connectedSince = DateTime.now().millisecondsSinceEpoch;
    applied = s;
    history.add(s);
  }

  /// What [test] answers for a server, whatever [latency] says.
  final results = <String, pb.TestResult>{};
  @override
  Future<pb.TestResponse> test(List<String> ids, {String method = '', String url = '', int timeoutMs = 0}) async => testError != null ? throw testError! : pb.TestResponse(results: [
        for (final id in ids) MapEntry(id, results.containsKey(id) ? results[id]! : latency.containsKey(id) ? (latency[id] == null ? pb.TestResult(error: 'Timeout') : pb.TestResult(ms: latency[id]!)) : _rnd.nextInt(10) == 0 ? pb.TestResult(error: 'Timeout') : pb.TestResult(ms: 40 + _rnd.nextInt(500))),
      ]);

  @override
  Stream<pb.WatchEvent> watch() => Stream.error(GrpcError.unimplemented());
  @override
  Stream<pb.TestEvent> testStream(List<String> ids, {String method = '', String url = '', int timeoutMs = 0}) =>
      Stream.error(GrpcError.unimplemented());
  final buckets = <pb.TrafficBucket>[];

  @override
  Future<pb.TrafficResponse> traffic({int sinceBucket = 0, int sinceSpeedMs = 0}) async {
    _down = (_down * (0.85 + _rnd.nextDouble() * 0.35) + _rnd.nextDouble() * 1.2e6).clamp(2e4, 2.4e7);
    _up = (_up * (0.8 + _rnd.nextDouble() * 0.4) + _rnd.nextDouble() * 1.5e5).clamp(5e3, 2.5e6);
    final now = DateTime.now().millisecondsSinceEpoch;
    return pb.TrafficResponse(
      recording: true,
      buckets: buckets.where((b) => b.bucket >= sinceBucket),
      speeds: [pb.SpeedSample(tMs: Int64(now), down: Int64(_down.round()), up: Int64(_up.round()))],
      session: pb.TrafficSession(down: Int64(_down.round() * 10), up: Int64(_up.round() * 10), peakDown: Int64(_down.round()), peakUp: Int64(_up.round())),
    );
  }

  /// What the service recorded, and the slots it was asked from. As the real one, it forgets what is before the slot.
  final usageEntries = <pb.UsageEntry>[];
  final usageAsked = <int>[];
  @override
  Future<pb.UsageResponse> usage({int sinceSlot = 0}) async {
    usageAsked.add(sinceSlot);
    if (down) throw const GrpcError.unavailable();
    usageEntries.removeWhere((e) => e.slot < sinceSlot);
    return pb.UsageResponse(recording: true, entries: usageEntries);
  }

  @override
  Future<pb.ExitIpResponse> exitIp() async => pb.ExitIpResponse(ip: '185.1.2.3', country: 'DE', provider: 'hetzner');
  @override
  Future<pb.ExitIpResponse> directIp() async => pb.ExitIpResponse(ip: '198.51.100.7', country: 'FI', asn: 64500);

  /// What [warpAccount] was asked, and the error it gives.
  final warpAsked = <String>[];
  GrpcError? warpError, warpLicenseError;
  Completer<void>? warpGate;

  /// While set, [warpInfo] has no answer yet.
  Completer<pb.WarpInfoResponse>? warpInfoGate;
  @override
  Future<pb.WarpAccountResponse> warpAccount({String id = '', String token = '', required String tunnel, String license = ''}) async {
    warpAsked.add('$id/$token/$tunnel/$license');
    await warpGate?.future;
    if (warpError case final e?) throw e;
    if (warpLicenseError case final e? when license.isNotEmpty) throw e;
    return pb.WarpAccountResponse(id: id.isEmpty ? 'dev${warpAsked.length}' : id, token: 'tok', type: license.isEmpty ? 'free' : 'unlimited', keys: [1, 2, 3]);
  }

  pb.WarpInfoResponse warpSays = pb.WarpInfoResponse(type: 'free', devices: 1, createdMs: Int64(1798100000000));
  final warpRemoved = <String>[];
  @override
  Future<pb.WarpInfoResponse> warpInfo(String id, String token) async => await warpInfoGate?.future ?? (id == warpGone ? throw const GrpcError.notFound('gone') : warpError == null ? warpSays : throw warpError!);
  @override
  Future<void> warpRemove(String id, String token) async => warpRemoved.add('$id/$token');

  /// What [warpScan] gives, and what [checkNetwork] finds.
  Stream<pb.WarpScanEvent> Function()? scan;
  pb.CheckNetworkResponse network = pb.CheckNetworkResponse(network: true, internet: true, dns: true);
  @override
  Stream<pb.WarpScanEvent> warpScan(List<int> keys, {String serverName = ''}) => scan?.call() ?? const Stream.empty();
  @override
  Future<pb.CheckNetworkResponse> checkNetwork() async => network;

  /// What [tryServers] was asked, and what it finds: a server's time in ms, null (or absent) for no answer.
  final tried = <pb.TryServersRequest>[];
  final ways = <String, int?>{};
  @override
  Stream<pb.TestEvent> tryServers(pb.TryServersRequest request) async* {
    tried.add(request);
    for (final id in request.ids) {
      yield pb.TestEvent(id: id, result: ways[id] == null ? pb.TestResult(error: 'Timeout') : pb.TestResult(ms: ways[id]));
    }
  }

  /// What [speedTest] gives; null never answers.
  Stream<pb.SpeedTestEvent> Function()? speed;
  @override
  Stream<pb.SpeedTestEvent> speedTest() => speed?.call() ?? const Stream.empty();
  int latencyRuns = 0;
  @override
  Future<void> runLatency() async => latencyRuns++;
  @override
  Future<pb.ServerCountriesResponse> serverCountries(List<String> ids) async {
    countriesAsked++;
    onCountries?.call(ids);
    await countriesGate?.future;
    return pb.ServerCountriesResponse(countries: [for (final id in ids) if (countries[id] != null) MapEntry(id, countries[id]!)]);
  }
  @override
  Future<pb.RouteResult> routeTest(String query) async {
    routeAsked = query;
    return route;
  }

  /// What [routeTest] answers, and what it was last asked.
  pb.RouteResult route = pb.RouteResult(kind: 'default', action: 'tunnel');
  String? routeAsked;

  @override
  Future<pb.ConnectionsResponse> connections({int closedSinceMs = 0}) async {
    connectionsAsked++;
    return live;
  }

  @override
  Future<void> closeConnections(List<String> ids) async => ended.addAll(ids);

  /// What [connections] answers and how often it was asked, and what [closeConnections] was given.
  pb.ConnectionsResponse live = pb.ConnectionsResponse();
  int connectionsAsked = 0;
  final ended = <String>[];

  @override
  Future<pb.LogsResponse> logs() async => logsError != null ? throw logsError! : pb.LogsResponse(lines: logLines, atMs: logTimes.map(Int64.new));

  /// What [logs] answers.
  List<String> logLines = [];
  List<int> logTimes = [];
  GrpcError? logsError;

  @override
  Future<void> answer(String id, String username, String password) async {}
  @override
  Future<void> restart() async {}
  /// What [parseFile] answers, by the password it was given; without an answer the file is read as text.
  Map<String, pb.Nodes> files = {};
  @override
  Future<pb.Nodes> parseFile(List<int> data, {String password = ''}) async =>
      files[password] ?? (files.isEmpty ? await parseLinks(utf8.decode(data, allowMalformed: true)) : throw const GrpcError.invalidArgument('the certificate password is wrong'));
  @override
  Future<pb.Nodes> parseLinks(String text) async {
    // A sing-box configuration with one outbound or endpoint comes back as one node (the real importer does the same, with its checks).
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      final item = ((j['outbounds'] ?? j['endpoints']) as List).first as Map<String, dynamic>;
      final tag = item.remove('tag') as String? ?? 'x';
      return pb.Nodes(nodes: [pb.Node(name: tag, protocol: item['type'] as String, options: utf8.encode(jsonEncode(item)))]);
    } catch (_) {
      return pb.Nodes();
    }
  }
  @override
  Future<pb.TunnelCheck> checkProfile(String text) async => pb.TunnelCheck(
    remotes: [for (final m in RegExp(r'^remote (\S+)(?: (\d+))?', multiLine: true).allMatches(text)) '${m[1]}:${m[2] ?? 1194}'],
    needsAuth: text.contains('auth-user-pass'),
  );
  @override
  Future<pb.Entries> parseEntries(String text, {String format = 'import', bool wantLines = false}) async =>
      pb.Entries(count: text.split('\n').where((l) => l.trim().isNotEmpty).length);
  @override
  Future<void> checkRules(pb.RuleSpec rules) async {}
  @override
  Future<pb.RuleSetInfo> checkRuleSet(List<int> data) async => pb.RuleSetInfo();
  @override
  Future<pb.CanonEntriesResponse> canonEntries(List<String> lines) async => pb.CanonEntriesResponse();
}


/// The scaffold's mock data, as rows in an in-memory database: the screens render the same content as before, through the real
/// state layer.
Future<void> seed(Repository repo, AppDatabase db) async {
  for (final s in MockData.subscriptions) {
    await db.into(db.subscriptions).insert(SubscriptionsCompanion.insert(id: s.id, name: s.name, usedBytes: Value(s.usedGb == null ? null : (s.usedGb! * 1e9).round()), totalBytes: Value(s.totalGb == null ? null : (s.totalGb! * 1e9).round()), expiresAt: Value(s.expiresInDays == null ? null : DateTime.now().add(Duration(days: s.expiresInDays!))), updatedAt: Value(DateTime.now().subtract(Duration(minutes: s.updatedMinutesAgo)))));
  }
  var i = 0;
  for (final s in MockData.servers) {
    final protocol = s.protocol.split(' ').first.toLowerCase();
    await db.into(db.servers).insert(ServersCompanion.insert(
          id: s.id,
          name: s.name,
          protocol: protocol,
          options: protocol == 'openvpn' ? 'client\nremote a.example 443 tcp\n' : '{"type":"$protocol","tls":{"enabled":true}}', // safe (server_risk.dart)
          needsAuth: Value(s.needsAuth),
          subscriptionId: Value(s.groupId),
          country: Value(_country(s.flag)),
          position: i++,
        ));
  }
  for (final p in MockData.profiles.skip(1)) {
    await db.into(db.profiles).insert(ProfilesCompanion.insert(id: p.id, name: p.name, position: 1));
  }
  var j = 0;
  for (final r in MockData.rules) {
    await db.into(db.rules).insert(RulesCompanion.insert(
          id: r.id,
          profileId: 'p1',
          name: r.name,
          source: switch (r.kind) { ui.RuleKind.ready => 'release', ui.RuleKind.url => 'import', ui.RuleKind.file => 'file', ui.RuleKind.custom => 'custom', ui.RuleKind.builtin => 'builtin' },
          action: r.action.name,
          serverId: Value(r.serverId),
          entryCount: Value(r.entries),
          lastError: Value(r.problem ?? ''),
          position: 100 + j++, // after the built-in rules every profile has
        ));
  }
  await db.into(db.meta).insertOnConflictUpdate(MetaCompanion.insert(key: 'rule_id', value: 100)); // past the ids above
}

String _country(String flag) {
  if (flag == '☁️') return 'XC';
  final u = flag.runes.toList();
  if (u.length != 2 || u.first < 0x1F1E6) return '';
  return String.fromCharCodes([for (final c in u) c - 0x1F1E6 + 0x41]);
}

class Harness {
  Harness(this.db, this.repo, this.service, this.overrides);
  final AppDatabase db;
  final Repository repo;
  final FakeService service;
  final List<Override> overrides;
}

/// Everything the app needs, in memory. [prefsValues] seeds the preferences.
Future<Harness> harness({Map<String, Object> prefsValues = const {}, bool seeded = true, NativeApi? native, Fetcher? fetcher, bool warp = false}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true; // every test has its own in-memory database
  SharedPreferences.setMockInitialValues({K.onboarded.name: true, ...prefsValues});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  final tmp = Directory.systemTemp.createTempSync('sr');
  final secrets = Secrets(File('${tmp.path}/secrets.json'));
  final repo = Repository(db, secrets);
  if (warp) await repo.addWarp();
  if (seeded) await seed(repo, db);
  final service = FakeService();
  return Harness(db, repo, service, [
    sharedPrefsProvider.overrideWithValue(prefs),
    databaseProvider.overrideWithValue(db),
    listFilesProvider.overrideWithValue(ListFiles(Directory('${tmp.path}/lists'))),
    siteIconsDirProvider.overrideWithValue(Directory('${tmp.path}/site_icons')),
    secretsProvider.overrideWithValue(secrets),
    apiProvider.overrideWithValue(service),
    fetcherProvider.overrideWithValue(fetcher ?? const OfflineFetcher()),
    installerProvider.overrideWithValue(FakeInstaller(service)),
    nativeProvider.overrideWithValue(native ?? NoNative()),
    // Never the real Swift app's data of whoever runs the tests.
  ]);
}

/// A native side that records what it was asked and lets a test send events. Its controllers live as long as the test.
// ignore_for_file: close_sinks
class FakeNative implements NativeApi {
  final tray = StreamController<String>.broadcast();
  final powerEvents = StreamController<String>.broadcast();
  final networkEvents = StreamController<String>.broadcast();
  final quits = StreamController<void>.broadcast();
  final quitReplies = <bool>[];
  final notices = <(String, String)>[];
  final noticeLinks = <String?>[];
  final cancelled = <String>[];
  var otherVpnUp = false;
  var windowShown = 0;
  List<TrayItem> items = const [];
  String icon = '';
  String tooltip = '';
  DateTime? since;
  bool speedView = false;
  bool timeView = false;
  final speeds = <(String, String, String)>[];

  @override
  Stream<String> get trayActions => tray.stream;
  @override
  Stream<String> get power => powerEvents.stream;
  @override
  Stream<String> get network => networkEvents.stream;
  @override
  Stream<void> get quitRequests => quits.stream;
  @override
  Future<void> setTray({required String icon, required String tooltip, required List<TrayItem> items, DateTime? since, DateTime? until, String timeTitle = '{time}', bool speedView = false, bool timeView = false}) async {
    this.icon = icon;
    this.tooltip = tooltip;
    this.items = items;
    this.since = since;
    this.speedView = speedView;
    this.timeView = timeView;
  }

  @override
  Future<void> setTraySpeed({required String line, required String up, required String down}) async => speeds.add((line, up, down));

  @override
  Future<void> showWindow() async => windowShown++;
  @override
  Future<void> setBackgroundUpdates(bool on) async => backgroundUpdates = on;
  bool? backgroundUpdates;
  @override
  Future<void> setThreatWake(bool on) async => threatWake = on;
  bool? threatWake;
  @override
  Future<void> endBackground() async {
    backgroundEnds++;
    onEnd?.call();
  }

  void Function()? onEnd;
  var backgroundEnds = 0;
  @override
  Future<void> replyQuit(bool allow) async => quitReplies.add(allow);
  var terminateCalls = 0;
  @override
  Future<void> terminateApp() async {
    terminateCalls++;
    quits.add(null); // the system asks back, as it does for the real thing
  }
  NetworkHere? here = (router: 'a4:91:b1:00:11:22', ssid: '', bssid: '');
  @override
  Future<NetworkHere?> currentNetwork() async => here;
  NetworkNow now = (kind: '', key: '', name: '', id: '');
  @override
  Future<NetworkNow> networkNow() async => now;
  @override
  Future<void> watchChanged() async {}
  @override
  Future<bool> launchAtLogin() async => false;
  @override
  Future<String?> setLaunchAtLogin(bool on) async => null;
  @override
  Future<void> notify(String title, String body, {String? id, String? link}) async {
    notices.add((title, body));
    noticeLinks.add(link);
  }
  @override
  Future<void> cancelNotice(String id) async => cancelled.add(id);
  @override
  Future<void> requestNotifications() async {}
  @override
  Future<bool> otherVpn() async => otherVpnUp;

  /// What [confirmOwner] answers, and how often it was asked.
  var owner = true;
  var ownerAsked = 0;
  @override
  Future<bool> confirmOwner({required String title, required String detail}) async {
    ownerAsked++;
    return owner;
  }

  final secretsCopied = <String>[];
  @override
  Future<void> copySecret(String text) async => secretsCopied.add(text);

  /// Whether the window is kept out of screenshots now.
  var screenSecure = false;
  @override
  Future<void> secureScreen(bool on) async => screenSecure = on;

  /// What [readQr] answers, and the paths it was asked about (null: the clipboard).
  List<String>? qr;
  final qrReads = <String?>[];
  @override
  Future<List<String>?> readQr({String? path}) async {
    qrReads.add(path);
    return qr;
  }

  /// What [readScreenQr] answers; [screenDenied] makes it fail for want of the permission.
  List<String>? screenQr;
  var screenDenied = false;
  @override
  Future<List<String>?> readScreenQr() async => screenDenied ? throw const ScreenCaptureDenied() : screenQr;

  /// The shortcuts registered now, and the actions the system refuses one for.
  Map<String, Hotkey> hotkeys = const {};
  Set<String> hotkeysTaken = const {};
  @override
  Future<Set<String>> setHotkeys(Map<String, Hotkey> keys) async {
    hotkeys = keys;
    return hotkeysTaken.intersection(keys.keys.toSet());
  }
}

/// Tests never go to the network: every address answers 404.
class OfflineFetcher implements Fetcher {
  const OfflineFetcher();

  @override
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress, bool allowHttp = false}) async =>
      FetchResult(404, Uint8List(0), const {});
}

/// Installing never asks the system here: it brings the fake service up, as an install starts the real one.
class FakeInstaller implements ServiceInstaller {
  FakeInstaller(this.service);
  final FakeService service;
  var installs = 0;

  /// The person at the password prompt: answered with null, or with why nothing is installed. Null asks nobody.
  Completer<String?>? prompt;

  /// The new service on its way up, after the old one stopped.
  Completer<void>? starting;

  @override
  Future<String?> version() async => 'fake';

  @override
  Future<String?> install() async {
    installs++;
    if (await prompt?.future case final why?) return why;
    if (starting case final s?) {
      service.down = true;
      await s.future;
    }
    service
      ..down = false
      ..version = 'fake'
      .._bootId = 'boot-$installs';
    return null;
  }

  @override
  Future<String?> uninstall() async {
    service.down = true;
    return null;
  }

  @override
  String? get binary => '/fake/splitrouted';

  @override
  bool get available => true;
}
