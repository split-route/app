import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/state/prefs.dart';

void main() {
  test('the test address presets have unique names and addresses, and are http or https', () {
    final names = [for (final e in testUrlPresets) e.$1];
    final urls = [for (final e in testUrlPresets) e.$2];
    expect(names.toSet().length, names.length);
    expect(urls.toSet().length, urls.length);
    for (final u in urls) {
      expect(Uri.parse(u).scheme, anyOf('http', 'https'), reason: u);
      expect(Uri.parse(u).host, isNotEmpty);
    }
    expect(urls, contains(K.testUrl.def));
  });
}
