import 'dart:async';
import 'dart:io';

import 'package:grpc/grpc.dart';

import '../core/platform.dart';
import '../wire/splitroute/v1/supervisor.pbgrpc.dart';

/// The control API revision this app needs (`APIRevision` in core's supervisor/api). A service older than it would drop fields
/// silently (proto3 ignores what it doesn't know), so the app refuses to send it a snapshot.
const requiredApiRev = 33;

/// The revision that has Watch and TestStream. An older service is polled and asked with unary calls, as before.
const streamApiRev = 34;

/// The revision that can list the connections it carries, and the requests its rules blocked. With an older service the page says that the service needs an update.
const connectionsApiRev = 41;

/// The revision that measures the line and looks up the address outside the VPN (the speed test and the leak test).
const lineTestApiRev = 44;

/// The revision that can record which app, site and server the traffic belonged to.
const usageApiRev = 49;

/// The revision that tries servers beside the connection, and tells a network's sign-in page and a wrong clock.
const tryServersApiRev = 51;

/// One message either way: a snapshot carries every list's entries. The same bound as the service (`api.MaxMessage`).
const maxMessage = 64 << 20;

/// Where the desktop service listens. `splitroute-next` is the new service's name, kept apart from the Swift app's
/// (`splitroute`) until the release that replaces it.
const serviceName = 'splitroute-next';
/// Android: the core runs inside the app and listens on a socket in the app's private directory (`main` sets it). Never an
/// abstract socket or a localhost port: any app on the phone could connect to those, and this API drives the VPN.
String? androidSocketDir;

String defaultSocketPath() => isAndroid
    ? '${androidSocketDir ?? ''}/splitroute.sock'
    : (isMacOS ? '/var/run/$serviceName.sock' : '/run/$serviceName.sock');

enum LinkState { down, up, tooOld }

/// The app's way to the privileged service: gRPC over a local socket (macOS, Linux). The channel redials by itself; a call on a
/// dead one fails with `UNAVAILABLE`, which callers treat as "the service isn't there".
class DaemonLink {
  DaemonLink({String? socketPath, ClientChannel? channel})
      : _channel = channel ?? _dial(socketPath ?? defaultSocketPath()) {
    supervisor = SupervisorClient(_channel);
    tools = ToolsClient(_channel);
  }

  final ClientChannel _channel;
  late final SupervisorClient supervisor;
  late final ToolsClient tools;

  static Duration _soon(Duration? _) => const Duration(milliseconds: 250);

  static ClientChannel _dial(String path) => ClientChannel(
        InternetAddress(path, type: InternetAddressType.unix),
        options: const ChannelOptions(
          credentials: ChannelCredentials.insecure(),
          // A local socket: nothing to keep alive, and a service that restarts must be noticed at the next call.
          idleTimeout: Duration(minutes: 5),
          // The default waits longer after every try, up to two minutes: a service that came back went unnoticed for seconds.
          backoffStrategy: _soon,
        ),
      );

  /// The service's status, or null when it can't be reached or doesn't answer this API.
  Future<StatusResponse?> status() async {
    try {
      return await supervisor.status(StatusRequest(), options: CallOptions(timeout: const Duration(seconds: 5)));
    } on GrpcError {
      // Any refusal means there is no usable service at that address (down, another program, another protocol): never an
      // exception the poller would die of.
      return null;
    }
  }

  /// Whether the service can be driven by this app.
  static LinkState stateOf(StatusResponse? s) {
    if (s == null) return LinkState.down;
    return s.apiRev < requiredApiRev ? LinkState.tooOld : LinkState.up;
  }

  Future<void> close() => _channel.shutdown();
}
