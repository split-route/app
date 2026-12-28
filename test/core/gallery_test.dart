// Every shared component in every state, on one sheet: at both densities, in both themes, in Persian and with large text.
// `SHOTS=/some/dir flutter test test/core/gallery_test.dart --update-goldens` also writes the sheets as images.
import 'dart:io';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/core/responsive.dart';
import 'package:splitroute/core/theme/colors.dart';
import 'package:splitroute/core/theme/text_styles.dart';
import 'package:splitroute/core/theme/theme.dart';
import 'package:splitroute/core/widgets/app_menu.dart';
import 'package:splitroute/core/widgets/basics.dart';
import 'package:splitroute/core/widgets/controls.dart';
import 'package:splitroute/core/widgets/dialogs.dart';
import 'package:splitroute/core/widgets/page_scaffold.dart';
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:text_roller/text_roller.dart';

import '../support/fonts.dart';

void _nothing() {}

class _Gallery extends StatelessWidget {
  const _Gallery();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final (word, long) = (l.homeConnected, l.leakNote);
    Widget group(String name, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: Space.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.s,
            children: [Text(name, style: context.t.label.copyWith(color: c.inkSecondary)), Wrap(spacing: Space.m, runSpacing: Space.m, crossAxisAlignment: WrapCrossAlignment.center, children: children)],
          ),
        );
    return ColoredBox(
      color: c.ground,
      child: Padding(
        padding: const EdgeInsets.all(Space.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final kind in SprButtonKind.values)
              group('SprButton ${kind.name}: large, medium, small, icon, busy, off', [
                for (final size in SprSize.values.reversed) SprButton(word, key: ValueKey('${kind.name} ${size.name}'), kind: kind, size: size, onPressed: _nothing),
                SprButton(word, kind: kind, icon: LucideIcons.plus, onPressed: _nothing),
                SprButton(word, kind: kind, busy: true, onPressed: _nothing),
                SprButton(word, kind: kind),
              ]),
            group('SprRoundButton: sizes, active, solid, busy, off, in a bar', [
              for (final size in SprSize.values.reversed) SprRoundButton(icon: LucideIcons.pencil, tooltip: size.name, size: size, onPressed: _nothing),
              const SprRoundButton(icon: LucideIcons.pencil, tooltip: 'active', active: true, onPressed: _nothing),
              const SprRoundButton(icon: LucideIcons.plus, tooltip: 'solid', solid: true, onPressed: _nothing),
              const SprRoundButton(icon: LucideIcons.pencil, tooltip: 'busy', busy: true, onPressed: _nothing),
              const SprRoundButton(icon: LucideIcons.pencil, tooltip: 'off', onPressed: null),
              const SprQuietButtons(child: SprRoundButton(icon: LucideIcons.pencil, tooltip: 'in a bar', onPressed: _nothing)),
            ]),
            group('SprSwitch: on, off, pending, disabled. SprCheckbox', [
              SprSwitch(value: true, label: 'on', onChanged: (_) {}),
              SprSwitch(value: false, label: 'off', onChanged: (_) {}),
              SprSwitch(value: true, label: 'pending', pending: true, onChanged: (_) {}),
              const SprSwitch(value: true, label: 'disabled on', onChanged: null),
              const SprSwitch(value: false, label: 'disabled off', onChanged: null),
              const SprCheckbox(value: true),
              const SprCheckbox(value: false),
            ]),
            group('SprPill: status, blinking, no dot, value, mono, menu', [
              for (final tone in [c.success, c.warning, c.danger, c.inkSecondary]) SprPill.status(word, tone: tone),
              SprPill.status(word, tone: c.warning, blink: true),
              SprPill.status(word, tone: c.success, dot: false),
              SprPill('12', tone: c.inkSecondary),
              SprPill('VLESS', tone: c.accentText),
              SprPill('10.0.0.1', tone: c.inkSecondary, mono: true),
              SprMenuButton<int>(entries: const [SprMenuOption(1, 'One')], onSelected: (_) {}, builder: (context, open, hover) => SprPill.menu(word, icon: LucideIcons.shield, tone: c.routeProxy, open: open, hover: hover)),
              SprPill.menu(word, tone: c.routeProxy, open: true),
            ]),
            group('SprSelect, SprSearchField, SprSegmentTabs', [
              SprSelect<String>(options: const ['a', 'b'], selected: 'a', label: (_) => word, onChanged: (_) {}),
              SprSelect<String>(options: const ['a', 'b'], selected: 'a', label: (_) => word, onChanged: (_) {}, enabled: false),
              SizedBox(width: 220, child: SprSearchField(value: '', hint: word, onChanged: (_) {})),
              SizedBox(width: 260, child: SprSegmentTabs<int>(options: const [0, 1], selected: 0, label: (i) => i == 0 ? word : 'VPN', expand: true, onChanged: (_) {})),
            ]),
            group('SprTextField: empty, filled, mono, invalid', [
              for (final (text, mono, invalid) in [('', false, false), (word, false, false), ('10.0.0.1', true, false), ('10.0.0', true, true)])
                SizedBox(width: 220, child: SprTextField(controller: TextEditingController(text: text), hint: word, mono: mono, invalid: invalid)),
            ]),
            group('SprAlert: warning, error, with actions', [
              SprAlert(long),
              SprAlert(long, error: true),
              SprAlert(long, error: true, actions: [(word, _nothing), (word, _nothing)]),
            ]),
            group('SprCard: metric, no value yet, total, tinted, opens something', [
              for (final (value, role) in [('128.4', MetricRole.live), (null, MetricRole.live), ('1.84', MetricRole.total)])
                SizedBox(
                  width: 170,
                  child: SprCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.s, children: [
                      SprCardHeader(word, icon: LucideIcons.arrowDown, tone: c.dataDown, quiet: true),
                      SprMetric(value, 'MB/s', role: role),
                      SprFigure(word, value == null ? null : '$value MB'),
                    ]),
                  ),
                ),
              SprCard(tone: c.warning, child: SprCardHeader(word, icon: LucideIcons.triangleAlert, tone: c.warning, hint: long)),
              SprCard(onTap: _nothing, label: 'card', child: SprCardHeader(word, icon: LucideIcons.shield, hint: long, trailing: SprPill.status(word, tone: c.success))),
            ]),
            group('SprRow: plain, selected, with all its parts, two long texts', [
              SprPanel(
                child: Column(children: [
                  SprRow(title: word, divider: true),
                  SprRow(title: word, selected: true, onTap: _nothing, label: 'selected row', divider: true),
                  SprRow(title: word, subtitle: 'example.com', leading: SprIconTile(icon: LucideIcons.globe, tone: c.inkSecondary), onTap: _nothing, label: 'switch row', trailing: IgnorePointer(child: SprSwitch(value: true, inRow: true, onChanged: (_) {})), divider: true),
                  SprRow(title: long, subtitle: long, leading: SprIconTile(icon: LucideIcons.globe, tone: c.accent), trailing: const SprChevron(), onTap: _nothing, label: 'row'),
                ]),
              ),
            ]),
            SprSection(title: 'SprSection, SprFormRow, SprToggleRow', children: [
              SprFormRow(title: word, subtitle: long, trailing: SprRowValue(word), onTap: _nothing),
              SprToggleRow(title: word, subtitle: long, value: true, onChanged: (_) {}),
              SprToggleRow(title: word, value: false, enabled: false, onChanged: (_) {}),
            ]),
            SprPanel(
              child: SprEmptyState(icon: LucideIcons.inbox, title: word, message: long, actions: [SprButton(word, kind: SprButtonKind.solid, onPressed: _nothing)]),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _show(WidgetTester t, {required Density density, Brightness brightness = Brightness.dark, String locale = 'en', double scale = 1, Widget child = const _Gallery()}) async {
  // Flutter has no Persian for Cupertino's widgets, which the app does not use.
  final onError = FlutterError.onError;
  FlutterError.onError = (d) {
    if (!'${d.exception}'.startsWith("Warning: This application's locale")) onError!(d);
  };
  addTearDown(() => FlutterError.onError = onError);
  t.view.physicalSize = Size(density == Density.touch ? 393 : 900, 6000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(brightness),
    locale: Locale(locale),
    supportedLocales: AppL10n.supportedLocales,
    localizationsDelegates: const [AppL10n.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
    builder: (context, page) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
      child: SprDensity(density: density, child: page!),
    ),
    home: Material(child: SingleChildScrollView(child: RepaintBoundary(key: const ValueKey('sheet'), child: child))),
  ));
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> _end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(loadAppFonts);
  final dir = Platform.environment['SHOTS'];
  Future<void> shot(String name) async {
    if (dir != null) await expectLater(find.byKey(const ValueKey('sheet')), matchesGoldenFile('$dir/gallery_$name.png'));
  }

  for (final density in Density.values) {
    for (final (brightness, locale, scale) in [
      (Brightness.dark, 'en', 1.0),
      (Brightness.light, 'en', 1.0),
      (Brightness.dark, 'fa', 1.0),
      (Brightness.dark, 'en', 1.3),
      (Brightness.dark, 'fa', 1.3),
      (Brightness.dark, 'en', 2.0),
    ]) {
      final name = '${density.name}_${brightness.name}_${locale}_$scale';
      testWidgets('every component fits: $name', (t) async {
        await _show(t, density: density, brightness: brightness, locale: locale, scale: scale);
        expect(t.takeException(), isNull);
        await shot(name);
        await _end(t);
      });
    }

    testWidgets('under the pointer and pressed: ${density.name}', (t) async {
      await _show(t, density: density);
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
      final targets = find.byType(SprPressable);
      final n = targets.evaluate().length;
      final mice = <TestPointer>[];
      for (var i = 0; i < n; i++) {
        // A device each: one mouse is at one place.
        final mouse = TestPointer(100 + i, PointerDeviceKind.mouse, 100 + i);
        await t.sendEventToBinding(mouse.addPointer(location: t.getCenter(targets.at(i))));
        await t.sendEventToBinding(mouse.hover(t.getCenter(targets.at(i))));
        mice.add(mouse);
      }
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull);
      final cursors = [for (final m in mice) t.binding.mouseTracker.debugDeviceActiveCursor(m.device)];
      expect(cursors, contains(SystemMouseCursors.click));
      await shot('${density.name}_hover');
      for (final m in mice) {
        await t.sendEventToBinding(m.removePointer());
      }
      final fingers = [for (var i = 0; i < n; i++) await t.startGesture(t.getCenter(targets.at(i)), pointer: 1000 + i)];
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull);
      await shot('${density.name}_pressed');
      for (final f in fingers) {
        await f.cancel();
      }
      await _end(t);
    });
  }

  testWidgets('a finger has 44 by 44 for everything that can be tapped', (t) async {
    await _show(t, density: Density.touch);
    final small = <String>[];
    for (final e in find.byType(SprPressable).evaluate()) {
      final w = e.widget as SprPressable;
      final size = e.size!;
      // What is in a row that is tapped as a whole needs no room of its own.
      if (e.findAncestorWidgetOfExactType<SprSwitch>()?.inRow ?? false) continue;
      if (w.onTap != null && (size.width < 44 || size.height < 44)) small.add('${w.semanticLabel ?? e.findAncestorWidgetOfExactType<SprSwitch>()?.label ?? '?'}: $size');
    }
    expect(small, isEmpty);
    await _end(t);
  });

  for (final density in Density.values) {
    testWidgets('controls of one size are as tall as each other: ${density.name}', (t) async {
      const word = 'Word';
      await _show(t, density: density, child: Row(children: [
        const SprButton(word, onPressed: _nothing),
        const SprButton(word, busy: true, onPressed: _nothing),
        Expanded(child: SprTextField(controller: TextEditingController(text: word))),
      ]));
      final large = (density == Density.touch ? ControlSize.touch : ControlSize.pointer).large;
      expect([for (final e in find.byType(SprButton).evaluate()) e.size!.height, t.getSize(find.byType(SprTextField)).height], everyElement(large));
      await _end(t);
    });
  }

  testWidgets('a number keeps its room: whatever it says, and before it is there', (t) async {
    final sizes = <Size>{};
    for (final v in ['0', '1023.9', null]) {
      await _show(t, density: Density.touch, child: SizedBox(width: 120, child: SprMetric(v, 'MB/s')));
      sizes.add(t.getSize(find.byType(SprMetric)));
    }
    expect(sizes, hasLength(1));
    await _end(t);
  });

  testWidgets('a rolling number has the room of its letters after the text size changes', (t) async {
    double width() => t.getSize(find.byType(TextRoller)).width;
    const child = Row(children: [SprRollText('128.4', style: TextStyle(fontSize: 20))]);
    await _show(t, density: Density.pointer, scale: 2, child: child);
    final fresh = width();
    await _end(t);
    await _show(t, density: Density.pointer, child: child);
    expect(width(), lessThan(fresh));
    await _show(t, density: Density.pointer, scale: 2, child: child);
    await t.pump(const Duration(seconds: 1));
    expect(width(), closeTo(fresh, 0.5));
    await _end(t);
  });

  testWidgets('the keyboard reaches a card, a row and a button, shows where it is, and presses it', (t) async {
    var taps = 0;
    await _show(t, density: Density.pointer, child: Column(children: [
      SprCard(onTap: () => taps++, label: 'card', child: const Text('card')),
      SprRow(title: 'row', onTap: () => taps++),
      SprButton('button', onPressed: () => taps++),
    ]));
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
    int rings() => find.byWidgetPredicate((w) => w is DecoratedBox && w.position == DecorationPosition.foreground && (w.decoration as BoxDecoration).border?.top.color == AppColors.dark.accent).evaluate().length;
    expect(rings(), 0);
    for (var i = 1; i <= 3; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(rings(), 1, reason: 'stop $i');
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, i);
    }
    await _end(t);
  });
}
