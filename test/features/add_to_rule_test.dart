import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/domain/rule_match.dart';
import 'package:splitroute/features/routing/add_to_rule.dart';
import 'package:splitroute/l10n/app_localizations.dart';
import 'package:splitroute/models/models.dart';
import 'package:splitroute/native/installed_apps.dart';
import 'package:splitroute/state/app_state.dart';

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
  });

  test('a name can be matched alone or with its whole site, and starts with the one that is meant', () {
    // The suggested one has a star.
    String of(String host) {
      final all = hostMatches(host);
      return [for (final m in all) '${m == suggestedMatch(all) ? '*' : ''}${m.field} ${m.value}'].join(', ');
    }

    expect(of('Example.com.'), 'domain example.com, *domain_suffix example.com');
    expect(of('www.example.com'), 'domain www.example.com, *domain_suffix example.com');
    expect(of('a.b.example.com'), '*domain a.b.example.com, domain_suffix example.com');
    expect(of('example.co.uk'), 'domain example.co.uk, *domain_suffix example.co.uk');
    expect(of('video.example.co.uk'), '*domain video.example.co.uk, domain_suffix example.co.uk');
    expect(of('203.0.113.7'), '*ip_cidr 203.0.113.7');
    expect(of('2001:db8::7'), '*ip_cidr 2001:db8::7');
    expect(hostMatches(''), isEmpty);
  });

  test('what a rule has already, also through a site it is under', () {
    final spec = {'domain_suffix': ['Example.com', '.under.org'], 'ip_cidr': ['203.0.113.7']};
    expect(hasMatch(spec, siteMatch('example.com')), isTrue);
    expect(hasMatch(spec, hostMatches('a.example.com').first), isTrue);
    expect(hasMatch(spec, siteMatch('badexample.com')), isFalse);
    expect(hasMatch(spec, siteMatch('under.org')), isFalse, reason: 'only what is under it');
    expect(hasMatch(spec, hostMatches('a.under.org').first), isTrue);
    expect(hasMatch(spec, siteMatch('203.0.113.7')), isTrue);
    expect(hasMatch({'domain': ['example.com']}, siteMatch('example.com')), isFalse, reason: 'the site is more than its name');
  });

  for (final (locale, size) in [('en', const Size(1000, 760)), ('en', const Size(393, 852)), ('fa', const Size(393, 852))]) {
    testWidgets('one tap adds to a new list, then to the lists there are, $locale ${size.width.toInt()}', (t) async {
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
      c.read(navProvider.notifier).go(Destination.statistics);
      await settle();
      final page = t.element(find.byType(Scaffold).first);
      final l = AppL10n.of(page);
      final n = c.read(rulesProvider.notifier);
      RoutingRule rule(String name) => c.read(rulesProvider).rules.firstWhere((r) => r.name == name);
      // Started here and waited for by pumping: the database answers this zone's clock.
      Future<T> done<T>(Future<T> work) async {
        T? got;
        unawaited(work.then((v) => got = v));
        await settle();
        return got as T;
      }

      Future<Map<String, dynamic>> spec(String name) async => (await done(n.builderOf(rule(name).id)))!.$1;
      Future<void> open(List<RuleMatch> m, {RoutingRule? decidedBy}) async {
        unawaited(showAddToRule(page, m, decidedBy: decidedBy));
        await settle();
      }

      // None yet: the two lists, and by hand.
      await open(hostMatches('example.com'));
      expect(find.text(l.ruleStartFirst), findsOneWidget);
      expect(find.text(l.ruleByHand), findsOneWidget);
      await _shot('add_rule_empty_${locale}_${size.width.toInt()}');
      await t.tap(find.text(l.ruleQuickBlock));
      await settle();
      expect(find.text(l.ruleAddTo), findsNothing, reason: 'done');
      expect(find.text(l.ruleAddedTo(l.ruleQuickBlock)), findsOneWidget);
      expect(await spec(l.ruleQuickBlock), {'domain_suffix': ['example.com']});
      expect(rule(l.ruleQuickBlock).action, RuleAction.block);
      expect([for (final r in c.read(rulesProvider).rules.take(2)) r.name], ['Block IPv6', l.ruleQuickBlock], reason: 'ahead of the lists that would decide first; Block IPv6 is always first');

      // Rules that a value would narrow or turn around are not offered.
      expect(await done(n.addCustom('Every', {'mode': 'and', 'domain': ['x.com'], 'port': [443]}, const [], action: RuleAction.direct)), isNull);
      expect(await done(n.addCustom('Not', {'invert': true, 'domain': ['x.com']}, const [], action: RuleAction.direct)), isNull);
      expect(await done(n.addCustom('Work', {'domain': ['x.com']}, const [], action: RuleAction.tunnel)), isNull);
      await settle();
      final block = rule(l.ruleQuickBlock);
      const app = (name: 'Bank', field: 'applications', value: '/Applications/Bank.app');
      await open([...hostMatches('video.example.com'), app], decidedBy: block);
      expect(find.text('Every'), findsNothing);
      expect(find.text('Not'), findsNothing);
      expect(find.text(l.ruleQuickDirect), findsOneWidget);
      expect(find.text(l.ruleHasIt), findsOneWidget, reason: 'the site it is under is in the block list');
      expect(find.text(l.ruleAskedAfter(l.ruleQuickBlock)), findsOneWidget, reason: 'Work comes after the rule that decides');
      await _shot('add_rule_lists_${locale}_${size.width.toInt()}');
      await t.tap(find.text('Bank'));
      await settle();
      expect(find.text(l.ruleHasIt), findsNothing);
      await t.ensureVisible(find.text(l.ruleQuickBlock));
      await t.tap(find.text(l.ruleQuickBlock));
      await settle();
      expect(await spec(l.ruleQuickBlock), {'domain_suffix': ['example.com'], 'applications': ['/Applications/Bank.app']});
      expect(rule(l.ruleQuickBlock).entries, 2);
      expect(jsonEncode(await spec('Work')), '{"domain":["x.com"]}');

      // By hand: the rule's own dialog, filled in.
      await open([siteMatch('203.0.113.7')]);
      await t.ensureVisible(find.text(l.ruleByHand));
      await t.tap(find.text(l.ruleByHand));
      await settle();
      expect(find.text(l.ruleCreate), findsWidgets);
      expect(find.text('203.0.113.7'), findsWidgets);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 2));
    });
  }
}
