import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:splitroute/core/app_window.dart';

void main() {
  Future<SharedPreferences> prefsWith(String? v) async {
    SharedPreferences.setMockInitialValues({'windowBounds': ?v});
    return SharedPreferences.getInstance();
  }

  // A 1440x900 main screen (its menu bar off the top), and a second one to its right, standing higher.
  const main = Rect.fromLTWH(0, 25, 1440, 875), second = Rect.fromLTWH(1440, -300, 1920, 1080);
  const screens = [main, second];

  test('the last size and place come back', () async {
    final r = SavedWindow.read(await prefsWith('100.0,80.0,700.0,600.0'), screens: screens)!;
    expect(r.size, const Size(700, 600));
    expect(r.position, const Offset(100, 80));
  });

  test('a window on the second screen comes back there, even above the main one', () async {
    final r = SavedWindow.read(await prefsWith('2000.0,-200.0,1200.0,1000.0'), screens: screens)!;
    expect(r.position, const Offset(2000, -200));
    expect(r.size, const Size(1200, 1000), reason: 'bigger than the main screen, but it fits the one it is on');
  });

  test('nothing saved, garbage, or a size below the minimum gives the default', () async {
    expect(SavedWindow.read(await prefsWith(null), screens: screens), isNull);
    expect(SavedWindow.read(await prefsWith('a,b,c,d'), screens: screens), isNull);
    expect(SavedWindow.read(await prefsWith('0,0,100,100'), screens: screens), isNull);
    expect(SavedWindow.read(await prefsWith('1,2,3'), screens: screens), isNull);
  });

  test('a screen that is gone: centered on the main one, and the default size if it no longer fits', () async {
    final r = SavedWindow.read(await prefsWith('3500.0,100.0,700.0,600.0'), screens: screens)!;
    expect(r.size, const Size(700, 600));
    expect(r.position, isNull);
    expect(SavedWindow.read(await prefsWith('1500.0,0.0,1600.0,1000.0'), screens: [main]), isNull);
  });

  test('a window hanging mostly off the edge, with too little of its top left to grab, is centered', () async {
    expect(SavedWindow.read(await prefsWith('1380.0,100.0,700.0,600.0'), screens: [main])!.position, isNull);
    expect(SavedWindow.read(await prefsWith('1200.0,100.0,700.0,600.0'), screens: [main])!.position, const Offset(1200, 100));
  });

  test('screens unknown: the bounds are taken as they are', () async {
    expect(SavedWindow.read(await prefsWith('5000.0,5000.0,700.0,600.0'))!.position, const Offset(5000, 5000));
  });
}
