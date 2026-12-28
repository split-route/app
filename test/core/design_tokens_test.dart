import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/core/theme/colors.dart';

/// What a widget must take from the theme (DESIGN.md).
final _leaks = {
  'color': RegExp(r'Color\(0x|Colors\.(white|black)'),
  'alpha': RegExp(r'withValues\(alpha:'),
  'radius': RegExp(r'Radius\.circular\(\s*[\d.]+'),
  'style': RegExp(r'\bfontStyle\(|\bAppText\.'),
  'fontSize': RegExp(r'\bfontSize:'),
  'fontWeight': RegExp(r'\bfontWeight:'),
  'duration': RegExp(r'Duration\(milliseconds: \d'),
};

/// Named beside the motion that repeats: DESIGN.md asks for exactly that.
final _named = RegExp(r'^\s*(static )?const \w+ = .*Duration\(milliseconds: \d');

/// Lines that are right as they are.
const _exempt = [
  ('core/widgets/flag_icon.dart', 'Color(0x', "the networks' own brand colors, and their marks in white"),
  ('core/widgets/site_icon.dart', 'Color(0xFFFFFFFF)', 'white behind a site\'s icon, which is drawn for a white page'),
  ('features/servers/share_dialog.dart', 'Color(0xFF0F172A)', 'the QR code: scanners need dark on white'),
  ('features/upgrade/wait_page.dart', 'Color(0xFF000000)', 'a mask, where only the opacity counts'),
  ('features/more/speed_widgets.dart', 'Color(0xFF000000)', 'a mask, where only the opacity counts'),
];

/// How many each file still has. It only goes down: `LOWER=1 flutter test test/core/design_tokens_test.dart` writes the new counts, and
/// never a higher one.
final _allowance = File('test/core/design_allowance.json');

void main() {
  test('the features take their colors, sizes and durations from the theme', () {
    final now = <String, Map<String, int>>{};
    for (final dir in ['lib/core/widgets', 'lib/features']) {
      for (final f in Directory(dir).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
        final path = f.path.substring('lib/'.length);
        for (final line in f.readAsLinesSync()) {
          if (line.trimLeft().startsWith('//')) continue;
          if (_exempt.any((e) => path == e.$1 && line.contains(e.$2))) continue;
          for (final MapEntry(key: leak, value: pattern) in _leaks.entries) {
            if (leak == 'duration' && _named.hasMatch(line)) continue;
            final n = pattern.allMatches(line).length;
            if (n > 0) now.putIfAbsent(path, () => {}).update(leak, (v) => v + n, ifAbsent: () => n);
          }
        }
      }
    }
    final allowed = {
      for (final MapEntry(:key, :value) in (jsonDecode(_allowance.readAsStringSync()) as Map<String, dynamic>).entries) key: Map<String, int>.from(value as Map),
    };
    final up = [
      for (final MapEntry(key: path, value: leaks) in now.entries)
        for (final MapEntry(key: leak, value: n) in leaks.entries)
          if (n > (allowed[path]?[leak] ?? 0)) '$path: $leak $n, allowed ${allowed[path]?[leak] ?? 0}',
    ];
    expect(up, isEmpty, reason: 'use a token (DESIGN.md)');
    final sorted = {for (final k in now.keys.toList()..sort()) k: now[k]!};
    if (Platform.environment['LOWER'] == '1') {
      _allowance.writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(sorted)}\n');
      return;
    }
    expect(sorted, allowed, reason: 'fewer than allowed: lower the allowance (LOWER=1)');
  });

  double channel(double v) => v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  double light(Color c) => 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
  double contrast(Color a, Color b) {
    final (x, y) = (light(a), light(b));
    return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
  }

  for (final (name, c) in [('dark', AppColors.dark), ('light', AppColors.light)]) {
    test('text can be read on what it is on, and marks be seen ($name)', () {
      Color on(Color over, Color under) => Color.alphaBlend(over, under);
      final onSurface = {'surface': c.surface, 'control': on(c.control, c.surface), 'inset': on(c.inset, c.surface)};
      final everywhere = {...onSurface, 'ground': c.ground, 'control on ground': on(c.control, c.ground)};
      void least(double ratio, String what, Color fg, Map<String, Color> grounds) {
        for (final MapEntry(key: where, value: bg) in grounds.entries) {
          expect(contrast(fg, bg), greaterThanOrEqualTo(ratio), reason: '$what on $where');
        }
      }

      least(4.5, 'ink', c.ink, everywhere);
      least(4.5, 'inkSecondary', c.inkSecondary, {...everywhere, 'connected card': on(c.success.tintSubtle, c.surface), 'bar': c.bar, 'sidebar': c.sidebar});
      final tones = {'accentText': c.accentText, 'success': c.success, 'warning': c.warning, 'danger': c.danger, 'dataDown': c.dataDown, 'dataUp': c.dataUp, 'routeDirect': c.routeDirect, 'auto': c.auto};
      for (final MapEntry(key: what, value: tone) in tones.entries) {
        least(4.5, what, tone, {'surface': c.surface, 'ground': c.ground, 'its tint': on(tone.tint, c.surface), 'its subtle tint': on(tone.tintSubtle, c.surface)});
      }
      least(4.5, 'success', c.success, {'its tint on the connected card': on(c.success.tint, on(c.success.tintSubtle, c.surface))});
      least(4.5, 'onAccent', AppColors.onAccent, {'accentFill': c.accentFill, 'under the pointer': c.accentFillHover});
      least(4.5, 'onSuccess', c.onSuccess, {'success': c.success});
      least(4.5, 'onBarPill', c.onBarPill, {'barPill': c.barPill});
      least(3, 'accent', c.accent, {...everywhere, 'its tint': on(c.accent.tint, c.surface)});
      least(3, 'a switch that is off', c.controlOff, {'surface': c.surface});
    });
  }
}
