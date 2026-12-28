// This is a generated file - do not edit.
//
// Generated from splitroute/v1/supervisor.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'supervisor.pb.dart' as $0;

export 'supervisor.pb.dart';

@$pb.GrpcServiceName('splitroute.v1.Supervisor')
class SupervisorClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  SupervisorClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.StatusResponse> status(
    $0.StatusRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$status, request, options: options);
  }

  /// Apply takes the whole desired state. Sending the same snapshot twice changes nothing.
  $grpc.ResponseFuture<$0.ApplyResponse> apply(
    $0.ApplyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$apply, request, options: options);
  }

  $grpc.ResponseFuture<$0.AnswerResponse> answer(
    $0.AnswerRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$answer, request, options: options);
  }

  $grpc.ResponseFuture<$0.TestResponse> test(
    $0.TestRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$test, request, options: options);
  }

  $grpc.ResponseFuture<$0.ServerCountriesResponse> serverCountries(
    $0.ServerCountriesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$serverCountries, request, options: options);
  }

  $grpc.ResponseFuture<$0.TrafficResponse> traffic(
    $0.TrafficRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$traffic, request, options: options);
  }

  /// What each program, site and server carried, while the snapshot's usage flag is on. Asking from a slot forgets what is before it.
  $grpc.ResponseFuture<$0.UsageResponse> usage(
    $0.UsageRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$usage, request, options: options);
  }

  $grpc.ResponseFuture<$0.LogsResponse> logs(
    $0.LogsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$logs, request, options: options);
  }

  $grpc.ResponseFuture<$0.RouteResult> routeTest(
    $0.RouteTestRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$routeTest, request, options: options);
  }

  /// Connections (API rev 40) is the connections the engine carries now and the ones that closed lately, for a page that asks again
  /// while it is open. What a rule blocked is apart (blocked).
  $grpc.ResponseFuture<$0.ConnectionsResponse> connections(
    $0.ConnectionsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$connections, request, options: options);
  }

  $grpc.ResponseFuture<$0.CloseConnectionsResponse> closeConnections(
    $0.CloseConnectionsRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$closeConnections, request, options: options);
  }

  $grpc.ResponseFuture<$0.ExitIpResponse> exitIp(
    $0.ExitIpRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$exitIp, request, options: options);
  }

  $grpc.ResponseFuture<$0.RunLatencyResponse> runLatency(
    $0.RunLatencyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$runLatency, request, options: options);
  }

  /// Restart makes the service exit so its supervisor (launchd, systemd) starts the updated binary.
  $grpc.ResponseFuture<$0.RestartResponse> restart(
    $0.RestartRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$restart, request, options: options);
  }

  /// Watch (API rev 34) is the service's events: the whole status first, then again after every change, the per-second speeds while
  /// recording, and a heartbeat every few seconds. It ends when the service restarts or the client falls behind; the client
  /// subscribes again and gets the whole status again, so nothing is replayed. The unary calls stay: Status is always the truth.
  $grpc.ResponseStream<$0.WatchEvent> watch(
    $0.WatchRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(_$watch, $async.Stream.fromIterable([request]),
        options: options);
  }

  /// TestStream (API rev 34) is Test with each result sent as it is ready. Cancelling the call stops the rest of the run, and
  /// what was cancelled is neither sent nor recorded.
  $grpc.ResponseStream<$0.TestEvent> testStream(
    $0.TestStreamRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$testStream, $async.Stream.fromIterable([request]),
        options: options);
  }

  /// SpeedTest (API rev 44) measures the line through the default tunnel, or without one while the VPN is off. Every event has all
  /// that is known so far; the last one's phase is done. Cancelling the call ends the test. One runs at a time.
  $grpc.ResponseStream<$0.SpeedTestEvent> speedTest(
    $0.SpeedTestRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$speedTest, $async.Stream.fromIterable([request]),
        options: options);
  }

  /// DirectIp (API rev 44) is the address the internet sees outside the VPN: what a leak would show.
  $grpc.ResponseFuture<$0.ExitIpResponse> directIp(
    $0.DirectIpRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$directIp, request, options: options);
  }

  /// WarpAccount (API rev 48) makes a Cloudflare WARP account, or gives one new keys (for the other tunnel) or a license key. The service
  /// keeps nothing of it. A refused license is INVALID_ARGUMENT, an account Cloudflare no longer knows NOT_FOUND.
  $grpc.ResponseFuture<$0.WarpAccountResponse> warpAccount(
    $0.WarpAccountRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$warpAccount, request, options: options);
  }

  /// WarpInfo (API rev 48) is what Cloudflare says of an account, WarpRemove (API rev 48) takes this device off it, which frees a place on a
  /// license key. An account Cloudflare no longer knows is NOT_FOUND for the first, and done for the second.
  $grpc.ResponseFuture<$0.WarpInfoResponse> warpInfo(
    $0.WarpInfoRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$warpInfo, request, options: options);
  }

  $grpc.ResponseFuture<$0.WarpRemoveResponse> warpRemove(
    $0.WarpRemoveRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$warpRemove, request, options: options);
  }

  /// WarpScan (API rev 48) tries the places WARP answers at, for the tunnel the keys are for, and streams each as it is known. Only while the
  /// VPN is off; turning it on ends the search.
  $grpc.ResponseStream<$0.WarpScanEvent> warpScan(
    $0.WarpScanRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$warpScan, $async.Stream.fromIterable([request]),
        options: options);
  }

  /// CheckNetwork (API rev 48) is what works around the VPN.
  $grpc.ResponseFuture<$0.CheckNetworkResponse> checkNetwork(
    $0.CheckNetworkRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$checkNetwork, request, options: options);
  }

  /// TryServers (API rev 51) sends a request through each of the given servers, with an engine of its own, and streams each result as it is
  /// known: with the VPN on or off, and nothing of the running connection changes. A server that signs in is refused (a login may be one
  /// connection, or lock the account). Not with WARP before the servers, whose address it would show. One runs at a time.
  $grpc.ResponseStream<$0.TestEvent> tryServers(
    $0.TryServersRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$tryServers, $async.Stream.fromIterable([request]),
        options: options);
  }

  // method descriptors

  static final _$status =
      $grpc.ClientMethod<$0.StatusRequest, $0.StatusResponse>(
          '/splitroute.v1.Supervisor/Status',
          ($0.StatusRequest value) => value.writeToBuffer(),
          $0.StatusResponse.fromBuffer);
  static final _$apply = $grpc.ClientMethod<$0.ApplyRequest, $0.ApplyResponse>(
      '/splitroute.v1.Supervisor/Apply',
      ($0.ApplyRequest value) => value.writeToBuffer(),
      $0.ApplyResponse.fromBuffer);
  static final _$answer =
      $grpc.ClientMethod<$0.AnswerRequest, $0.AnswerResponse>(
          '/splitroute.v1.Supervisor/Answer',
          ($0.AnswerRequest value) => value.writeToBuffer(),
          $0.AnswerResponse.fromBuffer);
  static final _$test = $grpc.ClientMethod<$0.TestRequest, $0.TestResponse>(
      '/splitroute.v1.Supervisor/Test',
      ($0.TestRequest value) => value.writeToBuffer(),
      $0.TestResponse.fromBuffer);
  static final _$serverCountries =
      $grpc.ClientMethod<$0.ServerCountriesRequest, $0.ServerCountriesResponse>(
          '/splitroute.v1.Supervisor/ServerCountries',
          ($0.ServerCountriesRequest value) => value.writeToBuffer(),
          $0.ServerCountriesResponse.fromBuffer);
  static final _$traffic =
      $grpc.ClientMethod<$0.TrafficRequest, $0.TrafficResponse>(
          '/splitroute.v1.Supervisor/Traffic',
          ($0.TrafficRequest value) => value.writeToBuffer(),
          $0.TrafficResponse.fromBuffer);
  static final _$usage = $grpc.ClientMethod<$0.UsageRequest, $0.UsageResponse>(
      '/splitroute.v1.Supervisor/Usage',
      ($0.UsageRequest value) => value.writeToBuffer(),
      $0.UsageResponse.fromBuffer);
  static final _$logs = $grpc.ClientMethod<$0.LogsRequest, $0.LogsResponse>(
      '/splitroute.v1.Supervisor/Logs',
      ($0.LogsRequest value) => value.writeToBuffer(),
      $0.LogsResponse.fromBuffer);
  static final _$routeTest =
      $grpc.ClientMethod<$0.RouteTestRequest, $0.RouteResult>(
          '/splitroute.v1.Supervisor/RouteTest',
          ($0.RouteTestRequest value) => value.writeToBuffer(),
          $0.RouteResult.fromBuffer);
  static final _$connections =
      $grpc.ClientMethod<$0.ConnectionsRequest, $0.ConnectionsResponse>(
          '/splitroute.v1.Supervisor/Connections',
          ($0.ConnectionsRequest value) => value.writeToBuffer(),
          $0.ConnectionsResponse.fromBuffer);
  static final _$closeConnections = $grpc.ClientMethod<
          $0.CloseConnectionsRequest, $0.CloseConnectionsResponse>(
      '/splitroute.v1.Supervisor/CloseConnections',
      ($0.CloseConnectionsRequest value) => value.writeToBuffer(),
      $0.CloseConnectionsResponse.fromBuffer);
  static final _$exitIp =
      $grpc.ClientMethod<$0.ExitIpRequest, $0.ExitIpResponse>(
          '/splitroute.v1.Supervisor/ExitIp',
          ($0.ExitIpRequest value) => value.writeToBuffer(),
          $0.ExitIpResponse.fromBuffer);
  static final _$runLatency =
      $grpc.ClientMethod<$0.RunLatencyRequest, $0.RunLatencyResponse>(
          '/splitroute.v1.Supervisor/RunLatency',
          ($0.RunLatencyRequest value) => value.writeToBuffer(),
          $0.RunLatencyResponse.fromBuffer);
  static final _$restart =
      $grpc.ClientMethod<$0.RestartRequest, $0.RestartResponse>(
          '/splitroute.v1.Supervisor/Restart',
          ($0.RestartRequest value) => value.writeToBuffer(),
          $0.RestartResponse.fromBuffer);
  static final _$watch = $grpc.ClientMethod<$0.WatchRequest, $0.WatchEvent>(
      '/splitroute.v1.Supervisor/Watch',
      ($0.WatchRequest value) => value.writeToBuffer(),
      $0.WatchEvent.fromBuffer);
  static final _$testStream =
      $grpc.ClientMethod<$0.TestStreamRequest, $0.TestEvent>(
          '/splitroute.v1.Supervisor/TestStream',
          ($0.TestStreamRequest value) => value.writeToBuffer(),
          $0.TestEvent.fromBuffer);
  static final _$speedTest =
      $grpc.ClientMethod<$0.SpeedTestRequest, $0.SpeedTestEvent>(
          '/splitroute.v1.Supervisor/SpeedTest',
          ($0.SpeedTestRequest value) => value.writeToBuffer(),
          $0.SpeedTestEvent.fromBuffer);
  static final _$directIp =
      $grpc.ClientMethod<$0.DirectIpRequest, $0.ExitIpResponse>(
          '/splitroute.v1.Supervisor/DirectIp',
          ($0.DirectIpRequest value) => value.writeToBuffer(),
          $0.ExitIpResponse.fromBuffer);
  static final _$warpAccount =
      $grpc.ClientMethod<$0.WarpAccountRequest, $0.WarpAccountResponse>(
          '/splitroute.v1.Supervisor/WarpAccount',
          ($0.WarpAccountRequest value) => value.writeToBuffer(),
          $0.WarpAccountResponse.fromBuffer);
  static final _$warpInfo =
      $grpc.ClientMethod<$0.WarpInfoRequest, $0.WarpInfoResponse>(
          '/splitroute.v1.Supervisor/WarpInfo',
          ($0.WarpInfoRequest value) => value.writeToBuffer(),
          $0.WarpInfoResponse.fromBuffer);
  static final _$warpRemove =
      $grpc.ClientMethod<$0.WarpRemoveRequest, $0.WarpRemoveResponse>(
          '/splitroute.v1.Supervisor/WarpRemove',
          ($0.WarpRemoveRequest value) => value.writeToBuffer(),
          $0.WarpRemoveResponse.fromBuffer);
  static final _$warpScan =
      $grpc.ClientMethod<$0.WarpScanRequest, $0.WarpScanEvent>(
          '/splitroute.v1.Supervisor/WarpScan',
          ($0.WarpScanRequest value) => value.writeToBuffer(),
          $0.WarpScanEvent.fromBuffer);
  static final _$checkNetwork =
      $grpc.ClientMethod<$0.CheckNetworkRequest, $0.CheckNetworkResponse>(
          '/splitroute.v1.Supervisor/CheckNetwork',
          ($0.CheckNetworkRequest value) => value.writeToBuffer(),
          $0.CheckNetworkResponse.fromBuffer);
  static final _$tryServers =
      $grpc.ClientMethod<$0.TryServersRequest, $0.TestEvent>(
          '/splitroute.v1.Supervisor/TryServers',
          ($0.TryServersRequest value) => value.writeToBuffer(),
          $0.TestEvent.fromBuffer);
}

@$pb.GrpcServiceName('splitroute.v1.Supervisor')
abstract class SupervisorServiceBase extends $grpc.Service {
  $core.String get $name => 'splitroute.v1.Supervisor';

  SupervisorServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.StatusRequest, $0.StatusResponse>(
        'Status',
        status_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.StatusRequest.fromBuffer(value),
        ($0.StatusResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ApplyRequest, $0.ApplyResponse>(
        'Apply',
        apply_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ApplyRequest.fromBuffer(value),
        ($0.ApplyResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.AnswerRequest, $0.AnswerResponse>(
        'Answer',
        answer_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.AnswerRequest.fromBuffer(value),
        ($0.AnswerResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.TestRequest, $0.TestResponse>(
        'Test',
        test_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.TestRequest.fromBuffer(value),
        ($0.TestResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ServerCountriesRequest,
            $0.ServerCountriesResponse>(
        'ServerCountries',
        serverCountries_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ServerCountriesRequest.fromBuffer(value),
        ($0.ServerCountriesResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.TrafficRequest, $0.TrafficResponse>(
        'Traffic',
        traffic_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.TrafficRequest.fromBuffer(value),
        ($0.TrafficResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.UsageRequest, $0.UsageResponse>(
        'Usage',
        usage_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.UsageRequest.fromBuffer(value),
        ($0.UsageResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.LogsRequest, $0.LogsResponse>(
        'Logs',
        logs_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.LogsRequest.fromBuffer(value),
        ($0.LogsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RouteTestRequest, $0.RouteResult>(
        'RouteTest',
        routeTest_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.RouteTestRequest.fromBuffer(value),
        ($0.RouteResult value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ConnectionsRequest, $0.ConnectionsResponse>(
            'Connections',
            connections_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ConnectionsRequest.fromBuffer(value),
            ($0.ConnectionsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CloseConnectionsRequest,
            $0.CloseConnectionsResponse>(
        'CloseConnections',
        closeConnections_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CloseConnectionsRequest.fromBuffer(value),
        ($0.CloseConnectionsResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ExitIpRequest, $0.ExitIpResponse>(
        'ExitIp',
        exitIp_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ExitIpRequest.fromBuffer(value),
        ($0.ExitIpResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RunLatencyRequest, $0.RunLatencyResponse>(
        'RunLatency',
        runLatency_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.RunLatencyRequest.fromBuffer(value),
        ($0.RunLatencyResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RestartRequest, $0.RestartResponse>(
        'Restart',
        restart_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.RestartRequest.fromBuffer(value),
        ($0.RestartResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.WatchRequest, $0.WatchEvent>(
        'Watch',
        watch_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.WatchRequest.fromBuffer(value),
        ($0.WatchEvent value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.TestStreamRequest, $0.TestEvent>(
        'TestStream',
        testStream_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.TestStreamRequest.fromBuffer(value),
        ($0.TestEvent value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.SpeedTestRequest, $0.SpeedTestEvent>(
        'SpeedTest',
        speedTest_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.SpeedTestRequest.fromBuffer(value),
        ($0.SpeedTestEvent value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.DirectIpRequest, $0.ExitIpResponse>(
        'DirectIp',
        directIp_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.DirectIpRequest.fromBuffer(value),
        ($0.ExitIpResponse value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.WarpAccountRequest, $0.WarpAccountResponse>(
            'WarpAccount',
            warpAccount_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.WarpAccountRequest.fromBuffer(value),
            ($0.WarpAccountResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.WarpInfoRequest, $0.WarpInfoResponse>(
        'WarpInfo',
        warpInfo_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.WarpInfoRequest.fromBuffer(value),
        ($0.WarpInfoResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.WarpRemoveRequest, $0.WarpRemoveResponse>(
        'WarpRemove',
        warpRemove_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.WarpRemoveRequest.fromBuffer(value),
        ($0.WarpRemoveResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.WarpScanRequest, $0.WarpScanEvent>(
        'WarpScan',
        warpScan_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.WarpScanRequest.fromBuffer(value),
        ($0.WarpScanEvent value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.CheckNetworkRequest, $0.CheckNetworkResponse>(
            'CheckNetwork',
            checkNetwork_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.CheckNetworkRequest.fromBuffer(value),
            ($0.CheckNetworkResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.TryServersRequest, $0.TestEvent>(
        'TryServers',
        tryServers_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.TryServersRequest.fromBuffer(value),
        ($0.TestEvent value) => value.writeToBuffer()));
  }

  $async.Future<$0.StatusResponse> status_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.StatusRequest> $request) async {
    return status($call, await $request);
  }

  $async.Future<$0.StatusResponse> status(
      $grpc.ServiceCall call, $0.StatusRequest request);

  $async.Future<$0.ApplyResponse> apply_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.ApplyRequest> $request) async {
    return apply($call, await $request);
  }

  $async.Future<$0.ApplyResponse> apply(
      $grpc.ServiceCall call, $0.ApplyRequest request);

  $async.Future<$0.AnswerResponse> answer_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.AnswerRequest> $request) async {
    return answer($call, await $request);
  }

  $async.Future<$0.AnswerResponse> answer(
      $grpc.ServiceCall call, $0.AnswerRequest request);

  $async.Future<$0.TestResponse> test_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.TestRequest> $request) async {
    return test($call, await $request);
  }

  $async.Future<$0.TestResponse> test(
      $grpc.ServiceCall call, $0.TestRequest request);

  $async.Future<$0.ServerCountriesResponse> serverCountries_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ServerCountriesRequest> $request) async {
    return serverCountries($call, await $request);
  }

  $async.Future<$0.ServerCountriesResponse> serverCountries(
      $grpc.ServiceCall call, $0.ServerCountriesRequest request);

  $async.Future<$0.TrafficResponse> traffic_Pre($grpc.ServiceCall $call,
      $async.Future<$0.TrafficRequest> $request) async {
    return traffic($call, await $request);
  }

  $async.Future<$0.TrafficResponse> traffic(
      $grpc.ServiceCall call, $0.TrafficRequest request);

  $async.Future<$0.UsageResponse> usage_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.UsageRequest> $request) async {
    return usage($call, await $request);
  }

  $async.Future<$0.UsageResponse> usage(
      $grpc.ServiceCall call, $0.UsageRequest request);

  $async.Future<$0.LogsResponse> logs_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.LogsRequest> $request) async {
    return logs($call, await $request);
  }

  $async.Future<$0.LogsResponse> logs(
      $grpc.ServiceCall call, $0.LogsRequest request);

  $async.Future<$0.RouteResult> routeTest_Pre($grpc.ServiceCall $call,
      $async.Future<$0.RouteTestRequest> $request) async {
    return routeTest($call, await $request);
  }

  $async.Future<$0.RouteResult> routeTest(
      $grpc.ServiceCall call, $0.RouteTestRequest request);

  $async.Future<$0.ConnectionsResponse> connections_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ConnectionsRequest> $request) async {
    return connections($call, await $request);
  }

  $async.Future<$0.ConnectionsResponse> connections(
      $grpc.ServiceCall call, $0.ConnectionsRequest request);

  $async.Future<$0.CloseConnectionsResponse> closeConnections_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.CloseConnectionsRequest> $request) async {
    return closeConnections($call, await $request);
  }

  $async.Future<$0.CloseConnectionsResponse> closeConnections(
      $grpc.ServiceCall call, $0.CloseConnectionsRequest request);

  $async.Future<$0.ExitIpResponse> exitIp_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.ExitIpRequest> $request) async {
    return exitIp($call, await $request);
  }

  $async.Future<$0.ExitIpResponse> exitIp(
      $grpc.ServiceCall call, $0.ExitIpRequest request);

  $async.Future<$0.RunLatencyResponse> runLatency_Pre($grpc.ServiceCall $call,
      $async.Future<$0.RunLatencyRequest> $request) async {
    return runLatency($call, await $request);
  }

  $async.Future<$0.RunLatencyResponse> runLatency(
      $grpc.ServiceCall call, $0.RunLatencyRequest request);

  $async.Future<$0.RestartResponse> restart_Pre($grpc.ServiceCall $call,
      $async.Future<$0.RestartRequest> $request) async {
    return restart($call, await $request);
  }

  $async.Future<$0.RestartResponse> restart(
      $grpc.ServiceCall call, $0.RestartRequest request);

  $async.Stream<$0.WatchEvent> watch_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.WatchRequest> $request) async* {
    yield* watch($call, await $request);
  }

  $async.Stream<$0.WatchEvent> watch(
      $grpc.ServiceCall call, $0.WatchRequest request);

  $async.Stream<$0.TestEvent> testStream_Pre($grpc.ServiceCall $call,
      $async.Future<$0.TestStreamRequest> $request) async* {
    yield* testStream($call, await $request);
  }

  $async.Stream<$0.TestEvent> testStream(
      $grpc.ServiceCall call, $0.TestStreamRequest request);

  $async.Stream<$0.SpeedTestEvent> speedTest_Pre($grpc.ServiceCall $call,
      $async.Future<$0.SpeedTestRequest> $request) async* {
    yield* speedTest($call, await $request);
  }

  $async.Stream<$0.SpeedTestEvent> speedTest(
      $grpc.ServiceCall call, $0.SpeedTestRequest request);

  $async.Future<$0.ExitIpResponse> directIp_Pre($grpc.ServiceCall $call,
      $async.Future<$0.DirectIpRequest> $request) async {
    return directIp($call, await $request);
  }

  $async.Future<$0.ExitIpResponse> directIp(
      $grpc.ServiceCall call, $0.DirectIpRequest request);

  $async.Future<$0.WarpAccountResponse> warpAccount_Pre($grpc.ServiceCall $call,
      $async.Future<$0.WarpAccountRequest> $request) async {
    return warpAccount($call, await $request);
  }

  $async.Future<$0.WarpAccountResponse> warpAccount(
      $grpc.ServiceCall call, $0.WarpAccountRequest request);

  $async.Future<$0.WarpInfoResponse> warpInfo_Pre($grpc.ServiceCall $call,
      $async.Future<$0.WarpInfoRequest> $request) async {
    return warpInfo($call, await $request);
  }

  $async.Future<$0.WarpInfoResponse> warpInfo(
      $grpc.ServiceCall call, $0.WarpInfoRequest request);

  $async.Future<$0.WarpRemoveResponse> warpRemove_Pre($grpc.ServiceCall $call,
      $async.Future<$0.WarpRemoveRequest> $request) async {
    return warpRemove($call, await $request);
  }

  $async.Future<$0.WarpRemoveResponse> warpRemove(
      $grpc.ServiceCall call, $0.WarpRemoveRequest request);

  $async.Stream<$0.WarpScanEvent> warpScan_Pre($grpc.ServiceCall $call,
      $async.Future<$0.WarpScanRequest> $request) async* {
    yield* warpScan($call, await $request);
  }

  $async.Stream<$0.WarpScanEvent> warpScan(
      $grpc.ServiceCall call, $0.WarpScanRequest request);

  $async.Future<$0.CheckNetworkResponse> checkNetwork_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.CheckNetworkRequest> $request) async {
    return checkNetwork($call, await $request);
  }

  $async.Future<$0.CheckNetworkResponse> checkNetwork(
      $grpc.ServiceCall call, $0.CheckNetworkRequest request);

  $async.Stream<$0.TestEvent> tryServers_Pre($grpc.ServiceCall $call,
      $async.Future<$0.TryServersRequest> $request) async* {
    yield* tryServers($call, await $request);
  }

  $async.Stream<$0.TestEvent> tryServers(
      $grpc.ServiceCall call, $0.TryServersRequest request);
}

/// Tools are stateless: the parsers live in the core, so the app asks. They need no engine.
@$pb.GrpcServiceName('splitroute.v1.Tools')
class ToolsClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  ToolsClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.TunnelCheck> checkProfile(
    $0.CheckProfileRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$checkProfile, request, options: options);
  }

  $grpc.ResponseFuture<$0.Nodes> parseLinks(
    $0.ParseLinksRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$parseLinks, request, options: options);
  }

  $grpc.ResponseFuture<$0.Entries> parseEntries(
    $0.ParseEntriesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$parseEntries, request, options: options);
  }

  $grpc.ResponseFuture<$0.CheckRulesResponse> checkRules(
    $0.CheckRulesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$checkRules, request, options: options);
  }

  $grpc.ResponseFuture<$0.RuleSetInfo> checkRuleSet(
    $0.CheckRuleSetRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$checkRuleSet, request, options: options);
  }

  $grpc.ResponseFuture<$0.CanonEntriesResponse> canonEntries(
    $0.CanonEntriesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$canonEntries, request, options: options);
  }

  // method descriptors

  static final _$checkProfile =
      $grpc.ClientMethod<$0.CheckProfileRequest, $0.TunnelCheck>(
          '/splitroute.v1.Tools/CheckProfile',
          ($0.CheckProfileRequest value) => value.writeToBuffer(),
          $0.TunnelCheck.fromBuffer);
  static final _$parseLinks =
      $grpc.ClientMethod<$0.ParseLinksRequest, $0.Nodes>(
          '/splitroute.v1.Tools/ParseLinks',
          ($0.ParseLinksRequest value) => value.writeToBuffer(),
          $0.Nodes.fromBuffer);
  static final _$parseEntries =
      $grpc.ClientMethod<$0.ParseEntriesRequest, $0.Entries>(
          '/splitroute.v1.Tools/ParseEntries',
          ($0.ParseEntriesRequest value) => value.writeToBuffer(),
          $0.Entries.fromBuffer);
  static final _$checkRules =
      $grpc.ClientMethod<$0.CheckRulesRequest, $0.CheckRulesResponse>(
          '/splitroute.v1.Tools/CheckRules',
          ($0.CheckRulesRequest value) => value.writeToBuffer(),
          $0.CheckRulesResponse.fromBuffer);
  static final _$checkRuleSet =
      $grpc.ClientMethod<$0.CheckRuleSetRequest, $0.RuleSetInfo>(
          '/splitroute.v1.Tools/CheckRuleSet',
          ($0.CheckRuleSetRequest value) => value.writeToBuffer(),
          $0.RuleSetInfo.fromBuffer);
  static final _$canonEntries =
      $grpc.ClientMethod<$0.CanonEntriesRequest, $0.CanonEntriesResponse>(
          '/splitroute.v1.Tools/CanonEntries',
          ($0.CanonEntriesRequest value) => value.writeToBuffer(),
          $0.CanonEntriesResponse.fromBuffer);
}

@$pb.GrpcServiceName('splitroute.v1.Tools')
abstract class ToolsServiceBase extends $grpc.Service {
  $core.String get $name => 'splitroute.v1.Tools';

  ToolsServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.CheckProfileRequest, $0.TunnelCheck>(
        'CheckProfile',
        checkProfile_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CheckProfileRequest.fromBuffer(value),
        ($0.TunnelCheck value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ParseLinksRequest, $0.Nodes>(
        'ParseLinks',
        parseLinks_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.ParseLinksRequest.fromBuffer(value),
        ($0.Nodes value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ParseEntriesRequest, $0.Entries>(
        'ParseEntries',
        parseEntries_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ParseEntriesRequest.fromBuffer(value),
        ($0.Entries value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CheckRulesRequest, $0.CheckRulesResponse>(
        'CheckRules',
        checkRules_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.CheckRulesRequest.fromBuffer(value),
        ($0.CheckRulesResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CheckRuleSetRequest, $0.RuleSetInfo>(
        'CheckRuleSet',
        checkRuleSet_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CheckRuleSetRequest.fromBuffer(value),
        ($0.RuleSetInfo value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.CanonEntriesRequest, $0.CanonEntriesResponse>(
            'CanonEntries',
            canonEntries_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.CanonEntriesRequest.fromBuffer(value),
            ($0.CanonEntriesResponse value) => value.writeToBuffer()));
  }

  $async.Future<$0.TunnelCheck> checkProfile_Pre($grpc.ServiceCall $call,
      $async.Future<$0.CheckProfileRequest> $request) async {
    return checkProfile($call, await $request);
  }

  $async.Future<$0.TunnelCheck> checkProfile(
      $grpc.ServiceCall call, $0.CheckProfileRequest request);

  $async.Future<$0.Nodes> parseLinks_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ParseLinksRequest> $request) async {
    return parseLinks($call, await $request);
  }

  $async.Future<$0.Nodes> parseLinks(
      $grpc.ServiceCall call, $0.ParseLinksRequest request);

  $async.Future<$0.Entries> parseEntries_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ParseEntriesRequest> $request) async {
    return parseEntries($call, await $request);
  }

  $async.Future<$0.Entries> parseEntries(
      $grpc.ServiceCall call, $0.ParseEntriesRequest request);

  $async.Future<$0.CheckRulesResponse> checkRules_Pre($grpc.ServiceCall $call,
      $async.Future<$0.CheckRulesRequest> $request) async {
    return checkRules($call, await $request);
  }

  $async.Future<$0.CheckRulesResponse> checkRules(
      $grpc.ServiceCall call, $0.CheckRulesRequest request);

  $async.Future<$0.RuleSetInfo> checkRuleSet_Pre($grpc.ServiceCall $call,
      $async.Future<$0.CheckRuleSetRequest> $request) async {
    return checkRuleSet($call, await $request);
  }

  $async.Future<$0.RuleSetInfo> checkRuleSet(
      $grpc.ServiceCall call, $0.CheckRuleSetRequest request);

  $async.Future<$0.CanonEntriesResponse> canonEntries_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.CanonEntriesRequest> $request) async {
    return canonEntries($call, await $request);
  }

  $async.Future<$0.CanonEntriesResponse> canonEntries(
      $grpc.ServiceCall call, $0.CanonEntriesRequest request);
}
