import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/drag_area.dart';
import 'package:splitroute/core/widgets/dialogs.dart';
import 'package:splitroute/features/shell/shell.dart';
import 'package:splitroute/state/app_state.dart';

import '../support/harness.dart';

/// The macOS window starts a drag from the rectangles the app reports. A page slides in while it is built, so a rectangle read when it
/// was built is where the slide began: the zone was shifted by the slide's offset until the next rebuild. This follows what is
/// reported through the channel and checks it is where each area really is, after every page change.
void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter')..addFont(Future.value(ByteData.sublistView(File('assets/fonts/Inter.ttf').readAsBytesSync())));
    await inter.load();
  });

  testWidgets('every drag area is reported where it is, after each page change', (t) async {
    DragArea.reportToWindow = true;
    addTearDown(() => DragArea.reportToWindow = Platform.isMacOS);
    final live = <int, Rect>{};
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('splitroute/native'), (call) async {
      if (call.method == 'window.dragRegion') {
        final a = call.arguments as Map;
        if (a['remove'] == true) {
          live.remove(a['id']);
        } else {
          live[a['id'] as int] = Rect.fromLTWH((a['x'] as num).toDouble(), (a['y'] as num).toDouble(), (a['w'] as num).toDouble(), (a['h'] as num).toDouble());
        }
      }
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('splitroute/native'), null));

    final h = await t.runAsync(() => harness(prefsValues: {'selectedServer': 's1'})) as Harness;
    t.view.physicalSize = const Size(1000, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(() => t.view.resetPhysicalSize());
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
    await t.pump(const Duration(milliseconds: 400));
    final c = ProviderScope.containerOf(t.element(find.byType(Shell)));

    void expectReported(String when) {
      final real = <Rect>[
        for (final e in find.byType(DragArea).evaluate())
          if (e.renderObject case final RenderBox b when b.attached && b.hasSize) b.localToGlobal(Offset.zero) & b.size,
      ];
      expect(real, isNotEmpty, reason: when);
      for (final r in real) {
        expect(live.values.any((l) => (l.topLeft - r.topLeft).distance < 0.5 && (l.size - r.size as Offset).distance < 0.5), isTrue, reason: '$when: $r is not reported; reported: ${live.values.toList()}');
      }
    }

    for (final d in [Destination.servers, Destination.routing, Destination.servers, Destination.statistics, Destination.home, Destination.general]) {
      c.read(navProvider.notifier).go(d);
      await t.pump(const Duration(milliseconds: 60)); // the slide is running
      await t.pump(const Duration(milliseconds: 600)); // and over
      await t.pump(const Duration(milliseconds: 20)); // the report after the last frame
      expectReported('after going to ${d.name}');
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
    expect(live, isEmpty, reason: 'a removed area is no longer reported');
  });

  testWidgets('a dialog blocks window dragging until it is closed', (t) async {
    final h = await t.runAsync(() => harness(prefsValues: {'selectedServer': 's1'})) as Harness;
    t.view.physicalSize = const Size(1000, 700);
    t.view.devicePixelRatio = 1;
    addTearDown(() => t.view.resetPhysicalSize());
    await t.pumpWidget(ProviderScope(overrides: [...h.overrides], child: const SplitrouteApp()));
    await t.pump(const Duration(milliseconds: 400));
    expect(DragGate.blockers, 0);
    final ctx = t.element(find.byType(Shell));
    showConfirm(ctx, title: 'Sure?', message: 'm', confirmLabel: 'Yes');
    await t.pump(const Duration(milliseconds: 400));
    expect(DragGate.blockers, 1);
    await t.tap(find.text('Yes'));
    await t.pump(const Duration(milliseconds: 400));
    expect(DragGate.blockers, 0);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(milliseconds: 10));
  });
}
