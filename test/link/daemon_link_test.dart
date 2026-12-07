import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:splitroute/link/daemon_link.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pbgrpc.dart';

class FakeSupervisor extends SupervisorServiceBase {
  int apiRev = requiredApiRev;
  ApplyRequest? applied;

  @override
  Future<StatusResponse> status(ServiceCall call, StatusRequest request) async => StatusResponse(version: 'x', bootId: 'b1', apiRev: apiRev);

  @override
  Future<ApplyResponse> apply(ServiceCall call, ApplyRequest request) async {
    applied = request;
    if (request.snapshot.tunnels.any((t) => t.id.contains('/'))) throw GrpcError.invalidArgument('tunnel id: bad');
    return ApplyResponse();
  }

  @override
  Future<RunLatencyResponse> runLatency(ServiceCall call, RunLatencyRequest request) async => RunLatencyResponse();
  @override
  Future<AnswerResponse> answer(ServiceCall call, AnswerRequest request) async => AnswerResponse();
  @override
  Future<TestResponse> test(ServiceCall call, TestRequest request) async => TestResponse();
  @override
  Future<ServerCountriesResponse> serverCountries(ServiceCall call, ServerCountriesRequest request) async => ServerCountriesResponse();
  @override
  Future<TrafficResponse> traffic(ServiceCall call, TrafficRequest request) async => TrafficResponse();
  @override
  Future<LogsResponse> logs(ServiceCall call, LogsRequest request) async => LogsResponse();
  @override
  Future<RouteResult> routeTest(ServiceCall call, RouteTestRequest request) async => RouteResult();
  @override
  Future<ExitIpResponse> exitIp(ServiceCall call, ExitIpRequest request) async => ExitIpResponse();
  @override
  Future<RestartResponse> restart(ServiceCall call, RestartRequest request) async => RestartResponse();
  @override
  Future<LegacyState> legacyExport(ServiceCall call, LegacyExportRequest request) async => LegacyState();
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
    await server.serve(address: InternetAddress(path, type: InternetAddressType.unix));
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

  test('a snapshot bigger than grpc\'s 4 MB default goes through, and a refusal keeps its code', () async {
    final link = DaemonLink(socketPath: path);
    final big = Snapshot(vpn: true, lists: [ListSpec(name: 'big', action: 'block', format: 'import', text: 'example.com\n' * (1 << 20))]);
    await link.supervisor.apply(ApplyRequest(snapshot: big));
    expect(fake.applied!.snapshot.lists.single.text.length, 12 << 20);
    final bad = Snapshot(tunnels: [TunnelSpec(id: 'a/b')]);
    await expectLater(
      link.supervisor.apply(ApplyRequest(snapshot: bad)),
      throwsA(isA<GrpcError>().having((e) => e.code, 'code', StatusCode.invalidArgument)),
    );
    await link.close();
  });
}
