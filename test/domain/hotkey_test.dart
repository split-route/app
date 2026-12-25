import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/hotkey.dart';

void main() {
  test('a shortcut has the Mac key code and Carbon modifiers, and survives being saved', () {
    final k = Hotkey.of(PhysicalKeyboardKey.keyC, {LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.altRight, LogicalKeyboardKey.keyC})!;
    expect([k.key, k.mods, k.label], [8, Hotkey.cmd | Hotkey.option, '⌥⌘C']);
    expect(Hotkey.of(PhysicalKeyboardKey.digit0, {LogicalKeyboardKey.controlLeft})!.label, '⌃0');
    expect(Hotkey.of(PhysicalKeyboardKey.f12, {})!.label, 'F12');
    final back = Hotkey.parse(Hotkey.encode({'toggle': k}));
    expect(back.keys, ['toggle']);
    expect(back['toggle']!.same(k), isTrue);
  });

  test('keys that people type with are refused, and a broken setting is no shortcut', () {
    expect(Hotkey.of(PhysicalKeyboardKey.keyC, {}), isNull);
    expect(Hotkey.of(PhysicalKeyboardKey.keyC, {LogicalKeyboardKey.shiftLeft}), isNull);
    expect(Hotkey.of(PhysicalKeyboardKey.escape, {LogicalKeyboardKey.metaLeft}), isNull);
    expect(Hotkey.parse('nope'), isEmpty);
    expect(Hotkey.parse('{"toggle":{"key":"8"}}'), isEmpty);
  });
}
