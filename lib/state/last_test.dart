import 'dart:async';
import 'dart:convert';
import 'dart:io' show InternetAddress, InternetAddressType;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'prefs.dart';

/// The last finished test of one kind, kept in the preferences to show until the next one; null before the first.
class LastTest<T extends Object> extends Notifier<T?> {
  LastTest(this.key, {required this.toJson, required this.fromJson});
  final PrefKey<String> key;

  /// What is kept, with the person's own address masked (see [maskAddress]).
  final Map<String, Object?> Function(T) toJson;

  /// Null for what isn't a finished test.
  final T? Function(Object?) fromJson;

  @override
  T? build() {
    try {
      return fromJson(jsonDecode(ref.read(prefsProvider).get(key)));
    } on FormatException {
      return null;
    }
  }

  /// It is shown whether it can be kept or not.
  void set(T run) {
    state = run;
    unawaited(ref.read(prefsProvider.notifier).set(key, jsonEncode(toJson(run))).catchError((Object e) => debugPrint('${key.name} not kept: $e')));
  }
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
