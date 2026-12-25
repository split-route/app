import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';
import 'package:splitroute/domain/snapshot_builder.dart';
import 'package:splitroute/domain/sync.dart';
import 'package:splitroute/link/daemon_link.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

class FakeService implements ServiceApi {
  String bootId = 'b1';
  int apiRev = requiredApiRev;
  bool down = false;
  Exception? failApply;
  final applied = <pb.Snapshot>[];
  Completer<void>? hold;
  void Function(pb.Snapshot)? onApply;

  @override
  Future<pb.StatusResponse?> status() async => down ? null : pb.StatusResponse(bootId: bootId, apiRev: apiRev);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);

  @override
  Future<void> apply(pb.Snapshot s) async {
    if (hold != null) await hold!.future;
    if (failApply != null) throw failApply!;
    onApply?.call(s);
    applied.add(s);
  }
}

void main() {
  late FakeService svc;
  late SupervisorSync sync;
  var built = 0;
  final retries = <Set<String>>[];

  setUp(() {
    svc = FakeService();
    built = 0;
    retries.clear();
    sync = SupervisorSync(svc, (retry, loadAll, rev) async {
      built++;
      retries.add({...retry});
      return BuiltSnapshot(pb.Snapshot(vpn: true, retry: retry, loadAll: loadAll), const {});
    }, settle: const Duration(milliseconds: 10));
  });
  tearDown(() => sync.dispose());

  test('nothing is pushed before the service has answered', () async {
    svc.down = true;
    sync.markDirty();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    await sync.poll();
    expect(svc.applied, isEmpty);
    expect(built, 0);
    expect(sync.state.link, LinkState.down);
    svc.down = false;
    await sync.poll();
    expect(svc.applied, hasLength(1));
    expect(sync.state.heard, isTrue);
  });

  test('a status that arrives on the service\'s stream is handled like a polled one: a new boot gets the snapshot', () async {
    await sync.poll();
    expect(svc.applied, hasLength(1));
    await sync.onStatus(pb.StatusResponse(bootId: 'b1', apiRev: requiredApiRev));
    expect(svc.applied, hasLength(1));
    await sync.onStatus(pb.StatusResponse(bootId: 'b9', apiRev: requiredApiRev));
    expect(svc.applied, hasLength(2));
  });

  test('a restarted service (new boot id) and an updated one (new revision) get the snapshot again; the same one does not', () async {
    await sync.poll();
    await sync.poll();
    expect(svc.applied, hasLength(1));
    svc.bootId = 'b2';
    await sync.poll();
    expect(svc.applied, hasLength(2));
    svc.apiRev = requiredApiRev + 1;
    await sync.poll();
    expect(svc.applied, hasLength(3));
  });

  test('a service older than the app needs is heard but never sent anything', () async {
    svc.apiRev = requiredApiRev - 1;
    await sync.poll();
    expect(sync.state.link, LinkState.tooOld);
    expect(sync.state.heard, isTrue);
    expect(svc.applied, isEmpty);
  });

  test('retry goes out once and is cleared only after a push that went through', () async {
    await sync.poll();
    svc.failApply = GrpcError.unavailable('gone');
    sync.retry(['t1']);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(sync.state.error, isNotNull);
    expect(svc.applied, hasLength(1), reason: 'the failed push applied nothing');
    svc.failApply = null;
    await sync.poll(); // the failed push is sent again, still asking for the retry
    expect(svc.applied.last.retry, ['t1']);
    await sync.poll();
    sync.markDirty();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(svc.applied.last.retry, isEmpty, reason: 'the next snapshot must not retry a failed sign-in again');
  });

  test('a change made while a push is in flight is sent when it ends, never in parallel', () async {
    await sync.poll();
    svc.hold = Completer<void>();
    sync.markDirty();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    sync.markDirty(); // in flight
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(built, 2, reason: 'one push is building or waiting; the second is not started');
    svc.hold!.complete();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(svc.applied.length, 3);
  });

  test('off and on again within one push: the service is told of the off first', () async {
    await sync.poll();
    sync.retry(['*']);
    sync.turnedOff();
    sync.markDirty();
    expect(sync.offDue, isTrue);
    final sent = <bool>[];
    svc.onApply = (s) => sent.add(s.vpn);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(sent, [false, true]);
    expect(retries.last, {'*'}, reason: 'the retry goes with the on');
    expect(sync.offDue, isFalse);
  });

  test('a burst of changes is one push', () async {
    await sync.poll();
    final before = svc.applied.length;
    for (var i = 0; i < 5; i++) {
      sync.markDirty();
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(svc.applied.length, before + 1);
  });
}
