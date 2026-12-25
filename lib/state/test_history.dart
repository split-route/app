import 'dart:async';
import 'dart:convert';
import 'dart:io' show InternetAddress, InternetAddressType;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../store/repository.dart';
import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'services.dart';

/// The finished tests of one kind, the newest first, as the database keeps them.
class TestHistory<T extends Object> extends Notifier<List<T>> {
  TestHistory(this.kind, {required this.at, required this.toJson, required this.fromJson});

  /// The rows' kind.
  final String kind;

  /// When one finished: no two of a kind have the same.
  final int Function(T) at;

  /// What is kept, with the person's own address masked (see [maskAddress]).
  final Map<String, Object?> Function(T) toJson;

  /// Null for what isn't a finished test.
  final T? Function(Object?) fromJson;

  Repository get _repo => ref.read(repoProvider);

  @override
  List<T> build() {
    unawaited(_load());
    return const [];
  }

  Future<void> _load() async {
    final rows = await _repo.testRuns(kind);
    if (!ref.mounted) return;
    // One kept before addresses were masked is written again.
    for (final r in rows) {
      final run = _parse(r);
      final masked = run == null ? r : jsonEncode(toJson(run));
      if (run != null && masked != r) _keep(_repo.updateTestRun(kind, at(run), masked));
    }
    final now = {for (final r in state) at(r)}; // finished while this was read
    state = [...state, for (final r in rows) if (_parse(r) case final run? when !now.contains(at(run))) run].take(Repository.mostTestRuns).toList();
  }

  T? _parse(String text) {
    try {
      return fromJson(jsonDecode(text));
    } on FormatException {
      return null;
    }
  }

  void add(T run) {
    state = [run, ...state.take(Repository.mostTestRuns - 1)];
    _keep(_repo.addTestRun(kind, at(run), jsonEncode(toJson(run))));
  }

  /// Nothing when [run] was deleted since.
  void replace(T run, T by) {
    state = [for (final r in state) identical(r, run) ? by : r];
    _keep(_repo.updateTestRun(kind, at(run), jsonEncode(toJson(by))));
  }

  void remove(T run) {
    state = [for (final r in state) if (!identical(r, run)) r];
    _keep(_repo.deleteTestRuns(kind, at: at(run)));
  }

  void clear() {
    state = const [];
    _keep(_repo.deleteTestRuns(kind));
  }

  /// They are shown whether they can be kept or not.
  void _keep(Future<void> write) => unawaited(write.catchError((Object e) => debugPrint('$kind not kept: $e')));
}

/// The first half of an IPv4 address and the first two groups of an IPv6 one, which name the provider's network and not the person's
/// line: "198.51.*.*", "2a01:4f8:*". Text that isn't an address stays.
String maskAddress(String text) {
  final a = InternetAddress.tryParse(text);
  if (a == null) return text;
  final b = a.rawAddress;
  return a.type == InternetAddressType.IPv4 ? '${b[0]}.${b[1]}.*.*' : '${(b[0] << 8 | b[1]).toRadixString(16)}:${(b[2] << 8 | b[3]).toRadixString(16)}:*';
}

pb.ExitIpResponse? maskedAddress(pb.ExitIpResponse? r) => r == null ? null : pb.ExitIpResponse(ip: maskAddress(r.ip), country: r.country, provider: r.provider);

Map<String, String>? addressToJson(pb.ExitIpResponse? r) => r == null ? null : {'ip': r.ip, 'country': r.country, 'provider': r.provider};

pb.ExitIpResponse? addressFromJson(Object? j) => switch (j) {
  {'ip': final String ip, 'country': final String country, 'provider': final String provider} => pb.ExitIpResponse(ip: ip, country: country, provider: provider),
  _ => null,
};
