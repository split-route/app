import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/domain/release_notes.dart';
import 'package:splitroute/domain/updates.dart';
import 'package:splitroute/state/prefs.dart';
import 'package:splitroute/state/updates.dart';
import 'package:splitroute/state/whats_new.dart';

import '../support/harness.dart';

const _notes = [
  ReleaseNotes('0.20.0', en: ['Old'], fa: ['قدیمی']),
  ReleaseNotes('0.21.0', en: ['Skipped'], fa: ['ردشده']),
  ReleaseNotes('0.22.0', en: ['Newest'], fa: ['تازه‌ترین']),
];

class _Found extends UpdateNotifier {
  @override
  UpdateState build() => const UpdateState(info: UpdateInfo('0.22.0', releasesPage));
}

/// With SHOTS=/some/dir and --update-goldens, what is on screen is saved there as NAME.png, for a look at it.
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

void main() {
  setUpAll(() async {
    for (final (family, file) in [('Inter', 'Inter.ttf'), ('Vazirmatn', 'Vazirmatn-NL.ttf')]) {
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(File('assets/fonts/$file').readAsBytesSync())))).load();
    }
  });

  Future<ProviderContainer> open(WidgetTester t, {Map<String, Object> prefs = const {}, String? running, bool found = false, List<ReleaseNotes> notes = const [], Size size = const Size(1100, 800)}) async {
    final h = await t.runAsync(() => harness(prefsValues: prefs)) as Harness;
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(overrides: [
      ...h.overrides,
      runningVersionProvider.overrideWithValue(running),
      bundledNotesProvider.overrideWith((_) => _notes),
      if (found) updateProvider.overrideWith(_Found.new),
      if (found) updateNotesProvider.overrideWith((_) => notes),
    ], child: const SplitrouteApp()));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    return ProviderScope.containerOf(t.element(find.byType(MaterialApp)));
  }

  Future<void> end(WidgetTester t) async {
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 1));
  }

  testWidgets('after an update: what changed since the version used last, until it is closed', (t) async {
    final c = await open(t, prefs: {D.seenVersion.name: '0.20.0'}, running: '0.22.0');
    expect(find.text("What's new"), findsOneWidget);
    expect(find.text('Newest'), findsOneWidget);
    expect(find.text('Skipped'), findsOneWidget);
    expect(find.text('Old'), findsNothing);
    expect(c.read(prefsProvider).get(D.seenVersion), '0.20.0', reason: 'not seen until it is closed');
    await t.tap(find.text('Close'));
    await t.pump(const Duration(seconds: 1));
    expect(c.read(prefsProvider).get(D.seenVersion), '0.22.0');
    await end(t);
  });

  testWidgets('updated from a version that did not note it: only the changes of this one', (t) async {
    await open(t, running: '0.22.0');
    expect(find.text('Newest'), findsOneWidget);
    expect(find.text('Skipped'), findsNothing);
    await end(t);
  });

  testWidgets('nothing when they were seen, and none in a development build', (t) async {
    await open(t, prefs: {D.seenVersion.name: '0.22.0'}, running: '0.22.0');
    expect(find.text("What's new"), findsNothing);
    await end(t);
    await open(t);
    expect(find.text("What's new"), findsNothing);
    await end(t);
  });

  testWidgets('a version with no notes is noted without a dialog', (t) async {
    final c = await open(t, prefs: {D.seenVersion.name: '0.22.0'}, running: '0.22.1');
    expect(find.text("What's new"), findsNothing);
    expect(c.read(prefsProvider).get(D.seenVersion), '0.22.1');
    await end(t);
  });

  for (final (name, locale, size, label, line) in [
    ('desktop', 'en', const Size(1100, 800), "What's new", 'Newest'),
    ('phone', 'fa', const Size(393, 852), 'تازه‌ها', 'تازه‌ترین'),
  ]) {
    testWidgets('the update box opens what the update changes ($name, $locale)', (t) async {
      await open(t, prefs: {'locale': locale}, found: true, notes: [_notes.last], size: size);
      await _shot('box_$name');
      await t.tap(find.text(label));
      await t.pump(const Duration(milliseconds: 100));
      await t.pump(const Duration(seconds: 1));
      await _shot('dialog_$name');
      expect(find.text(line), findsOneWidget);
      await end(t);
    });
  }

  testWidgets('without notes the update is offered as before', (t) async {
    await open(t, found: true);
    expect(find.text('New version available'), findsOneWidget);
    expect(find.text("What's new"), findsNothing);
    await end(t);
  });

  testWidgets('the notes in changes/ are in the app', (t) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final notes = await t.runAsync(() => c.read(bundledNotesProvider.future));
    expect(notes!.length, Directory('changes').listSync().length);
  });
}
