import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/builtin_rules.dart';
import 'package:splitroute/net/http.dart';
import 'package:splitroute/state/rules.dart';
import 'package:splitroute/state/services.dart';
import 'package:splitroute/store/database.dart' show RulesCompanion;

import '../support/harness.dart';

/// Answers the addresses it has, 404 to the rest, and records what was asked.
class _Release implements Fetcher {
  _Release(this.has);
  final Set<String> has;
  final asked = <String>[];

  @override
  Future<FetchResult> get(Uri url, {int limit = 8 << 20, String? userAgent, Map<String, String> headers = const {}, void Function(double?)? progress, bool allowHttp = false}) async {
    asked.add('$url');
    return FetchResult(has.contains('$url') ? 200 : 404, Uint8List.fromList([1]), const {});
  }
}

void main() {
  test("a country's address set is required, its sites set is not: most countries have none; no checksum file is asked for", () async {
    final id = BuiltinRule.country.idIn('p1');
    Future<(bool, String)> fetch(Set<String> has) async {
      final h = await harness(fetcher: _Release(has));
      // Germany's sets, written straight to the database: setCountry would also start a download, which this test does itself.
      await (h.db.update(h.db.rules)..where((r) => r.id.equals(id))).write(RulesCompanion(url: Value(countryRuleSets('de').join('\n'))));
      final c = ProviderContainer(overrides: h.overrides);
      addTearDown(c.dispose);
      c.listen(rulesProvider, (_, _) {});
      final ok = await c.read(rulesProvider.notifier).download(id);
      final rule = (await c.read(repoProvider).rules('p1')).firstWhere((r) => r.id == id);
      expect((c.read(fetcherProvider) as _Release).asked, isNot(contains(endsWith('SHA256SUMS'))));
      return (ok, rule.lastError);
    }

    final [ip, sites] = countryRuleSets('de');
    expect(await fetch({ip}), (true, ''), reason: 'no sites set for Germany');
    expect(await fetch({ip, sites}), (true, ''));
    final (ok, error) = await fetch({sites});
    expect(ok, isFalse);
    expect(error, contains('404'));
  });
}
