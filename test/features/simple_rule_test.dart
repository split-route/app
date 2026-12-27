import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart' show SprButton, SprTextField;
import 'package:splitroute/core/widgets/dialogs.dart' show SprDialog;
import 'package:splitroute/features/routing/add_to_rule.dart';
import 'package:splitroute/features/routing/rule_dialogs.dart';
import 'package:splitroute/features/routing/rule_parts.dart' show usualAction;
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/native/installed_apps.dart';
import 'package:splitroute/state/app_state.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

import '../support/harness.dart';

/// With SHOTS=/some/dir and --update-goldens, what is on screen is saved there as NAME.png, for a look at it.
Future<void> _shot(String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir != null) await expectLater(find.byType(MaterialApp), matchesGoldenFile('$dir/$name.png'));
}

void main() {
  setUpAll(() async {
    Future<void> font(String name, String file) => (FontLoader(name)..addFont(Future.value(ByteData.sublistView(File(file).readAsBytesSync())))).load();
    await font('Inter', 'assets/fonts/Inter.ttf');
    for (final f in Directory('assets/fonts').listSync().whereType<File>()) {
      if (f.path.contains('Vazirmatn')) await font('Vazirmatn', f.path);
    }
    // The icons, so that the pictures show them.
    if (Platform.environment['SHOTS'] != null) {
      for (final f in Directory('${Platform.environment['HOME']}/.pub-cache/hosted/pub.dev').listSync().whereType<Directory>().where((d) => d.path.contains('lucide_icons_flutter'))) {
        for (final ttf in Directory('${f.path}/assets').listSync(recursive: true).whereType<File>().where((x) => x.path.endsWith('lucide.ttf'))) {
          await font('packages/lucide_icons_flutter/Lucide', ttf.path);
        }
      }
    }
  });

  for (final (locale, size) in [('en', const Size(1000, 900)), ('en', const Size(393, 852)), ('fa', const Size(393, 852))]) {
    testWidgets('sites are typed, put in a rule, and edited there, $locale ${size.width.toInt()}', (t) async {
      final h = await t.runAsync(() => harness(prefsValues: {'locale': locale}, seeded: false)) as Harness;
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      Future<void> settle() async {
        for (var i = 0; i < 10; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await t.pumpWidget(ProviderScope(overrides: [...h.overrides, installedAppsProvider.overrideWith((ref) async => const [])], child: const SplitrouteApp()));
      await settle();
      final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
      c.read(navProvider.notifier).go(Destination.routing);
      await settle();
      final page = t.element(find.byType(Scaffold).first);
      final l = AppL10n.of(page);
      final n = c.read(rulesProvider.notifier);
      RoutingRule rule(String name) => c.read(rulesProvider).rules.firstWhere((r) => r.name == name);
      Future<(Map<String, dynamic>, List<String>)> spec(String name) async {
        (Map<String, dynamic>, List<String>)? got;
        unawaited(n.builderOf(rule(name).id).then((v) => got = v));
        await settle();
        return got!;
      }

      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pump();
        await t.tap(f);
        await settle();
      }

      final fields = find.descendant(of: find.byType(SprDialog), matching: find.byType(EditableText));
      final tag = '${locale}_${size.width.toInt()}';

      // What is not matched goes through the VPN, so a new rule starts with Direct; and the other way round.
      expect(usualAction(c.read(rulesProvider)), RuleAction.direct);
      unawaited(n.setFinal(RuleAction.direct, null));
      await settle();
      expect(usualAction(c.read(rulesProvider)), RuleAction.tunnel);
      unawaited(n.setFinal(RuleAction.tunnel, null));
      await settle();

      // Nothing, then a word that is no address: it stays, with why.
      unawaited(showAddSites(page));
      await settle();
      await tap(find.text(l.ruleNext));
      expect(find.text(l.ruleSitesNone), findsOneWidget);
      await t.enterText(fields.first, 'https://www.bitbarg.app/en, 203.0.113.0/24 bitbarg');
      await settle();
      expect(find.text('bitbarg.app'), findsOneWidget);
      expect(find.text(l.ruleSitesRefused('bitbarg')), findsOneWidget);
      await _shot('simple_sites_$tag');
      await tap(find.text(l.ruleNext));
      expect(find.text(l.ruleSitesHelp), findsOneWidget, reason: 'still here');

      // What is left in the field counts without pressing Add. The country rule decides it now: a new rule goes ahead of that.
      h.service.route = pb.RouteResult(kind: 'list', action: 'direct', list: 'Sites in a country');
      await t.enterText(fields.first, 'video.example.com');
      await tap(find.text(l.ruleNext));
      expect(h.service.routeAsked, isNotNull);
      expect(find.text(l.ruleAskedAfter(l.builtinCountry)), findsNothing);
      await _shot('simple_pick_$tag');
      await tap(find.text(l.ruleNewProxy));
      expect(find.byType(SprDialog), findsNothing);
      expect((await spec(l.ruleQuickProxy)).$1, {'domain': ['video.example.com'], 'domain_suffix': ['bitbarg.app'], 'ip_cidr': ['203.0.113.0/24']});
      expect([for (final r in c.read(rulesProvider).rules.take(3)) r.builtin ?? r.name], ['ipv6', l.ruleQuickProxy, 'threats']);

      // Its editor is the simple one: one site is only its name, one goes, and it is blocked.
      unawaited(showEditRule(page, rule(l.ruleQuickProxy)));
      await settle();
      await _shot('simple_edit_$tag');
      await tap(find.text(l.ruleMatchSite).last);
      await tap(find.text(l.ruleMatchAddress).last);
      await tap(find.byTooltip('${l.remove} video.example.com'));
      await tap(find.text(l.actionBlock).last);
      await tap(find.widgetWithText(SprButton, l.save));
      expect((await spec(l.ruleQuickProxy)).$1, {'domain': ['bitbarg.app'], 'ip_cidr': ['203.0.113.0/24']});
      expect(rule(l.ruleQuickProxy).action, RuleAction.block);

      // Advanced has what was changed and not saved yet.
      unawaited(showEditRule(page, rule(l.ruleQuickProxy)));
      await settle();
      await t.enterText(fields.at(1), 'more.example');
      await tap(find.widgetWithText(SprButton, l.advanced));
      expect(find.text('more.example'), findsOneWidget);
      await _shot('simple_advanced_$tag');
      await tap(find.widgetWithText(SprButton, l.save));
      expect((await spec(l.ruleQuickProxy)).$1, {'domain': ['bitbarg.app'], 'domain_suffix': ['more.example'], 'ip_cidr': ['203.0.113.0/24']});
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 2));
    });
  }

  testWidgets('a website among the rule-sets, and fields that never match together, are said and put right', (t) async {
    final h = await t.runAsync(() => harness(seeded: false)) as Harness;
    t.view.physicalSize = const Size(1000, 1800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(ProviderScope(overrides: h.overrides, child: const SplitrouteApp()));
    await settle();
    final c = ProviderScope.containerOf(t.element(find.byType(SplitrouteApp)));
    c.read(navProvider.notifier).go(Destination.routing);
    await settle();
    final n = c.read(rulesProvider.notifier);
    unawaited(n.addCustom('bitbarg', {'mode': 'and', 'domain': ['www.bitbarg.app'], 'domain_keyword': ['bitbarg']}, const ['https://bitbarg.app'], action: RuleAction.tunnel));
    await settle();
    final page = t.element(find.byType(Scaffold).first);
    final l = AppL10n.of(page);
    unawaited(showEditRule(page, c.read(rulesProvider).rules.firstWhere((r) => r.name == 'bitbarg')));
    await settle();
    expect(find.text(l.ruleEveryWarning), findsOneWidget);
    expect(find.textContaining(l.ruleSetIsSite), findsOneWidget);
    await _shot('advanced_wrong');
    await t.tap(find.text(l.ruleAnyField));
    await settle();
    await t.ensureVisible(find.text(l.ruleSetMove));
    await t.tap(find.text(l.ruleSetMove));
    await settle();
    expect(find.text(l.ruleEveryWarning), findsNothing);
    expect(find.textContaining(l.ruleSetIsSite), findsNothing);
    expect([for (final f in t.widgetList<SprTextField>(find.byType(SprTextField))) f.controller?.text], containsAll(['www.bitbarg.app', 'bitbarg.app', 'bitbarg']));
    await t.tap(find.widgetWithText(SprButton, l.save));
    await settle();
    (Map<String, dynamic>, List<String>)? got;
    unawaited(n.builderOf(c.read(rulesProvider).rules.firstWhere((r) => r.name == 'bitbarg').id).then((v) => got = v));
    await settle();
    expect(got!.$1, {'domain': ['www.bitbarg.app'], 'domain_suffix': ['bitbarg.app'], 'domain_keyword': ['bitbarg']});
    expect(got!.$2, isEmpty);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 2));
  });
}
