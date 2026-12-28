import 'dart:async';
import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:splitroute/domain/sync.dart';
import 'package:splitroute/link/daemon_link.dart';
import 'package:splitroute/link/watch_client.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pbgrpc.dart';

class FakeSupervisor extends SupervisorServiceBase {
  @override
  Future<ExitIpResponse> directIp(ServiceCall call, DirectIpRequest request) async => throw GrpcError.unimplemented();
  @override
  Future<WarpAccountResponse> warpAccount(ServiceCall call, WarpAccountRequest request) async => throw GrpcError.unimplemented();
  @override
  Future<WarpInfoResponse> warpInfo(ServiceCall call, WarpInfoRequest request) async => throw GrpcError.unimplemented();
  @override
  Future<WarpRemoveResponse> warpRemove(ServiceCall call, WarpRemoveRequest request) async => throw GrpcError.unimplemented();
  @override
  Stream<WarpScanEvent> warpScan(ServiceCall call, WarpScanRequest request) => throw GrpcError.unimplemented();
  @override
  Future<CheckNetworkResponse> checkNetwork(ServiceCall call, CheckNetworkRequest request) async => throw GrpcError.unimplemented();
  @override
  Stream<TestEvent> tryServers(ServiceCall call, TryServersRequest request) => throw GrpcError.unimplemented();
  @override
  Stream<SpeedTestEvent> speedTest(ServiceCall call, SpeedTestRequest request) => throw GrpcError.unimplemented();

  int apiRev = requiredApiRev;
  ApplyRequest? applied;

  @override
  Future<StatusResponse> status(
    ServiceCall call,
    StatusRequest request,
  ) async => StatusResponse(version: 'x', bootId: 'b1', apiRev: apiRev);

  @override
  Future<ApplyResponse> apply(ServiceCall call, ApplyRequest request) async {
    applied = request;
    if (request.snapshot.tunnels.any((t) => t.id.contains('/'))) {
      throw GrpcError.invalidArgument('tunnel id: bad');
    }
    return ApplyResponse();
  }

  @override
  Future<RunLatencyResponse> runLatency(
    ServiceCall call,
    RunLatencyRequest request,
  ) async => RunLatencyResponse();
  @override
  Future<AnswerResponse> answer(
    ServiceCall call,
    AnswerRequest request,
  ) async => AnswerResponse();
  @override
  Future<TestResponse> test(ServiceCall call, TestRequest request) async =>
      TestResponse();
  @override
  Future<ServerCountriesResponse> serverCountries(
    ServiceCall call,
    ServerCountriesRequest request,
  ) async => ServerCountriesResponse();
  @override
  Future<UsageResponse> usage(ServiceCall call, UsageRequest request) async => UsageResponse();
  @override
  Future<TrafficResponse> traffic(
    ServiceCall call,
    TrafficRequest request,
  ) async => TrafficResponse();
  @override
  Future<LogsResponse> logs(ServiceCall call, LogsRequest request) async =>
      LogsResponse();
  @override
  Future<ConnectionsResponse> connections(ServiceCall call, ConnectionsRequest request) async => ConnectionsResponse();
  @override
  Future<CloseConnectionsResponse> closeConnections(ServiceCall call, CloseConnectionsRequest request) async => CloseConnectionsResponse();
  @override
  Future<RouteResult> routeTest(
    ServiceCall call,
    RouteTestRequest request,
  ) async => RouteResult();
  @override
  Future<ExitIpResponse> exitIp(
    ServiceCall call,
    ExitIpRequest request,
  ) async => ExitIpResponse();
  @override
  Future<RestartResponse> restart(
    ServiceCall call,
    RestartRequest request,
  ) async => RestartResponse();

  /// Watch: the status first, then whatever [events] gets, until the call is cancelled or [dropWatchers] is called.
  final events = StreamController<WatchEvent>.broadcast();
  int watchers = 0;
  @override
  Stream<WatchEvent> watch(ServiceCall call, WatchRequest request) async* {
    watchers++;
    final end = Completer<void>();
    _ends.add(end);
    yield WatchEvent(
      status: StatusResponse(version: 'x', bootId: 'b1', apiRev: apiRev),
    );
    yield* events.stream.takeWhile((_) => !end.isCompleted);
  }

  final _ends = <Completer<void>>[];

  /// The service going away: every open Watch ends (a closed server waits for its calls, so the test ends them first).
  void dropWatchers() {
    for (final e in _ends) {
      e.complete();
    }
    _ends.clear();
    events.add(WatchEvent());
  }

  @override
  Stream<TestEvent> testStream(
    ServiceCall call,
    TestStreamRequest request,
  ) async* {
    for (final id in request.ids) {
      yield TestEvent(
        id: id,
        result: TestResult(ms: id.length),
      );
    }
  }
}

void main() {
  late Directory dir;
  late Server server;
  late FakeSupervisor fake;
  late String path;

  setUp(() async {
    // /tmp keeps the path short: a unix socket path is limited to about 100 bytes.
    dir = await Directory.systemTemp.createTemp('sr');
    path = '${dir.path}/s.sock';
    fake = FakeSupervisor();
    server = Server.create(services: [fake]);
    await server.serve(
      address: InternetAddress(path, type: InternetAddressType.unix),
    );
  });

  tearDown(() async {
    await server.shutdown();
    await dir.delete(recursive: true);
  });

  test('dials the service over a unix socket', () async {
    final link = DaemonLink(socketPath: path);
    final s = await link.status();
    expect(s?.bootId, 'b1');
    expect(DaemonLink.stateOf(s), LinkState.up);
    await link.close();
  });

  test('a service older than the app needs is refused', () async {
    fake.apiRev = requiredApiRev - 1;
    final link = DaemonLink(socketPath: path);
    expect(DaemonLink.stateOf(await link.status()), LinkState.tooOld);
    await link.close();
  });

  test('no service is a null status, not an exception', () async {
    final link = DaemonLink(socketPath: '${dir.path}/missing.sock');
    expect(await link.status(), isNull);
    expect(DaemonLink.stateOf(null), LinkState.down);
    await link.close();
  });

  test('a call that finds the service gone starts it again and is made once more', () async {
    // Android ends a core that only serves its API once the app has been in the background a while (behind a file picker).
    final later = '${dir.path}/later.sock';
    final revived = Server.create(services: [FakeSupervisor()]);
    var revives = 0;
    final api = LinkedService(
      DaemonLink(socketPath: later),
      revive: () async {
        revives++;
        await revived.serve(address: InternetAddress(later, type: InternetAddressType.unix));
        return true;
      },
    );
    expect(await api.logs(), isA<LogsResponse>());
    expect(revives, 1);
    // Up now: the next call goes straight through.
    await api.logs();
    expect(revives, 1);
    await api.link.close();
    await revived.shutdown();
  });

  test('a service that does not come back is the same error as before', () async {
    final api = LinkedService(DaemonLink(socketPath: '${dir.path}/missing.sock'), revive: () async => false);
    await expectLater(api.logs(), throwsA(isA<GrpcError>().having((e) => e.code, 'code', StatusCode.unavailable)));
    await api.link.close();
  });

  test('Watch over the socket: the status first, then events; a test streams each result', () async {
    fake.apiRev = streamApiRev;
    final link = DaemonLink(socketPath: path);
    final got = <WatchEvent>[];
    final sub = link.supervisor.watch(WatchRequest()).listen(got.add);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(got.single.hasStatus(), isTrue);
    expect(got.single.status.apiRev, streamApiRev);
    fake.events.add(WatchEvent(speed: SpeedSample(down: Int64(5))));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(got.last.speed.down.toInt(), 5);
    final ids = [
      for (final e
          in await link.supervisor
              .testStream(TestStreamRequest(ids: ['a', 'bb']))
              .toList())
        '${e.id}:${e.result.ms}',
    ];
    expect(ids, ['a:1', 'bb:2']);
    await sub.cancel();
    await link.close();
  });

  test('the watch client opens again after the service restarts, and starts from the whole status', () async {
    fake.apiRev = streamApiRev;
    var link = DaemonLink(socketPath: path);
    final statuses = <String>[];
    final client = WatchClient<WatchEvent>(
      () => link.supervisor.watch(WatchRequest()),
      onEvent: (e) {
        if (e.hasStatus()) statuses.add(e.status.bootId);
      },
      maxDelay: const Duration(milliseconds: 200),
    )..start();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(statuses, ['b1']);
    fake.dropWatchers();
    await link.close(); // a server waits for its open connections
    await server.shutdown();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(client.live, isFalse);
    server = Server.create(services: [fake]);
    await server.serve(
      address: InternetAddress(path, type: InternetAddressType.unix),
    );
    link = DaemonLink(socketPath: path);
    for (var i = 0; i < 40 && statuses.length < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(statuses, ['b1', 'b1']);
    expect(client.live, isTrue);
    await client.stop();
    await link.close();
  });

  test('a snapshot bigger than grpc\'s 4 MB default goes through, and a refusal keeps its code', () async {
    final link = DaemonLink(socketPath: path);
    final big = Snapshot(
      vpn: true,
      lists: [
        ListSpec(
          name: 'big',
          action: 'block',
          format: 'import',
          text: 'example.com\n' * (1 << 20),
        ),
      ],
    );
    await link.supervisor.apply(ApplyRequest(snapshot: big));
    expect(fake.applied!.snapshot.lists.single.text.length, 12 << 20);
    final bad = Snapshot(tunnels: [TunnelSpec(id: 'a/b')]);
    await expectLater(
      link.supervisor.apply(ApplyRequest(snapshot: bad)),
      throwsA(
        isA<GrpcError>().having(
          (e) => e.code,
          'code',
          StatusCode.invalidArgument,
        ),
      ),
    );
    await link.close();
  });
}
