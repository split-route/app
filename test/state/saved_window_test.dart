import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitroute/core/saved_window.dart';

void main() {
  Future<SharedPreferences> prefsWith(String? v) async {
    SharedPreferences.setMockInitialValues({if (v != null) 'windowBounds': v});
    return SharedPreferences.getInstance();
  }

  const screen = Size(1440, 900);

  test('the last size and place come back', () async {
    final r = SavedWindow.read(await prefsWith('100.0,80.0,700.0,600.0'), screen: screen)!;
    expect(r.size, const Size(700, 600));
    expect(r.position, const Offset(100, 80));
  });

  test('nothing saved, garbage, or a size below the minimum gives the default', () async {
    expect(SavedWindow.read(await prefsWith(null), screen: screen), isNull);
    expect(SavedWindow.read(await prefsWith('a,b,c,d'), screen: screen), isNull);
    expect(SavedWindow.read(await prefsWith('0,0,100,100'), screen: screen), isNull);
    expect(SavedWindow.read(await prefsWith('1,2,3'), screen: screen), isNull);
  });

  test('a window bigger than the screen now is not restored; one off the screen is restored centered', () async {
    expect(SavedWindow.read(await prefsWith('0,0,2000,1200'), screen: screen), isNull);
    final r = SavedWindow.read(await prefsWith('3000.0,100.0,700.0,600.0'), screen: screen)!;
    expect(r.size, const Size(700, 600));
    expect(r.position, isNull);
  });
}
