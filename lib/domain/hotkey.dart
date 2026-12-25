import 'dart:convert';

import 'package:flutter/services.dart';

/// What a system-wide shortcut can do; the ids are the tray's actions.
const hotkeyActions = ['toggle', 'open', 'nextProfile'];

/// A system-wide shortcut (macOS): the key's virtual key code and the modifiers, as Carbon's `RegisterEventHotKey` takes them.
class Hotkey {
  const Hotkey(this.key, this.mods, this.label);
  final int key, mods;

  /// What the settings show: `⌥⌘C`.
  final String label;

  static const cmd = 0x0100, shift = 0x0200, option = 0x0800, control = 0x1000;

  bool same(Hotkey o) => key == o.key && mods == o.mods;

  /// The shortcut a key press makes, or null when it can't be one: a letter, a digit, a space or an arrow needs ⌘, ⌥ or ⌃ (it would be
  /// taken from every app's typing); a function key may stand alone.
  /// ponytail: a letter is named by its place on a US keyboard, so another layout (Dvorak) shows another name for the same key.
  static Hotkey? of(PhysicalKeyboardKey physical, Set<LogicalKeyboardKey> held) {
    final code = kMacOsToPhysicalKey.entries.where((e) => e.value == physical).firstOrNull?.key;
    final name = _name(physical);
    if (code == null || name == null) return null;
    bool down(LogicalKeyboardKey l, LogicalKeyboardKey r) => held.contains(l) || held.contains(r);
    var mods = 0;
    var label = '';
    for (final (on, bit, sign) in [
      (down(LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.controlRight), control, '⌃'),
      (down(LogicalKeyboardKey.altLeft, LogicalKeyboardKey.altRight), option, '⌥'),
      (down(LogicalKeyboardKey.shiftLeft, LogicalKeyboardKey.shiftRight), shift, '⇧'),
      (down(LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.metaRight), cmd, '⌘'),
    ]) {
      if (on) {
        mods |= bit;
        label += sign;
      }
    }
    if (mods & (cmd | option | control) == 0 && !name.startsWith(RegExp(r'F\d'))) return null;
    return Hotkey(code, mods, '$label$name');
  }

  static String? _name(PhysicalKeyboardKey k) {
    final usage = k.usbHidUsage;
    if (usage >= 0x70004 && usage <= 0x7001d) return String.fromCharCode(0x41 + usage - 0x70004);
    if (usage >= 0x7001e && usage <= 0x70027) return '${(usage - 0x7001d) % 10}';
    if (usage >= 0x7003a && usage <= 0x70045) return 'F${usage - 0x70039}';
    return switch (usage) { 0x7002c => 'Space', 0x7004f => '→', 0x70050 => '←', 0x70051 => '↓', 0x70052 => '↑', _ => null };
  }

  /// The saved shortcuts by action; anything unreadable is left out.
  static Map<String, Hotkey> parse(String saved) {
    try {
      final m = jsonDecode(saved) as Map;
      return {
        for (final a in hotkeyActions)
          if (m[a] case {'key': final int key, 'mods': final int mods, 'label': final String label}) a: Hotkey(key, mods, label),
      };
    } catch (_) {
      return const {};
    }
  }

  static String encode(Map<String, Hotkey> keys) =>
      keys.isEmpty ? '' : jsonEncode({for (final e in keys.entries) e.key: {'key': e.value.key, 'mods': e.value.mods, 'label': e.value.label}});
}
