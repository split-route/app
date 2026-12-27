import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitroute/app.dart';
import 'package:splitroute/core/widgets/basics.dart' show SprButton;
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

  test('what people paste is read as sites, addresses and ranges', () {
    String of(String text) {
      final r = parseSites(text);
      return [for (final m in r.matches) '${m.field} ${m.value}', for (final x in r.refused) '!$x'].join(', ');
    }

    expect(of('https://www.BitBarg.app/en?x=1'), 'domain_suffix bitbarg.app');
    expect(of('app.bitbarg.app video.example.co.uk'), 'domain app.bitbarg.app, domain video.example.co.uk', reason: 'a subdomain is only itself');
    expect(of('example.co.uk www.example.co.uk *.app.bitbarg.app'), 'domain_suffix example.co.uk, domain_suffix app.bitbarg.app');
    expect(of('a.com, b.com\nc.com،d.com  a.com'), 'domain_suffix a.com, domain_suffix b.com, domain_suffix c.com, domain_suffix d.com');
    expect(of('*.example.com .ir example.com:8443'), 'domain_suffix example.com, domain_suffix ir');
    expect(of('203.0.113.7 http://203.0.113.8:80/x 203.0.113.0/24 [2001:db8::1]:443 2001:db8::/32'),
        'ip_cidr 203.0.113.7, ip_cidr 203.0.113.8, ip_cidr 203.0.113.0/24, ip_cidr 2001:db8::1, ip_cidr 2001:db8::/32');
    expect(of('bitbarg 1.2.3 203.0.113.0/40 a..b exa_mple!.com ok.com'), 'domain_suffix ok.com, !bitbarg, !1.2.3, !203.0.113.0/40, !a..b, !exa_mple!.com');
    expect(onlyName(wholeSite('www.example.com').name).value, 'www.example.com');
  });

  test('only a plain list of sites, addresses and apps is one', () {
    expect(plainMatches({'domain': ['a.com'], 'applications': ['/Applications/Bank.app']}, const [])!.map((m) => m.name), ['a.com', 'Bank']);
    expect(plainMatches({'mode': 'and', 'domain': ['a.com']}, const []), isNull);
    expect(plainMatches({'domain': ['a.com'], 'port': [443]}, const []), isNull);
    expect(plainMatches({'domain': ['a.com']}, const ['https://x.example/a.srs']), isNull);
    expect(fieldsOf([wholeSite('www.a.com'), wholeSite('a.com'), siteMatch('203.0.113.7')]), {'domain_suffix': ['a.com'], 'ip_cidr': ['203.0.113.7']});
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
      expect(find.text(l.ruleNewProxy), findsOneWidget);
      expect(find.text(l.advanced), findsWidgets);
      await _shot('add_rule_empty_${locale}_${size.width.toInt()}');
      await t.tap(find.text(l.ruleNewBlock));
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
      expect(find.text(l.ruleNewDirect), findsNothing, reason: 'a rule there is can take it: the new ones are folded');
      await _shot('add_rule_folded_${locale}_${size.width.toInt()}');
      Future<void> unfold() async {
        await t.ensureVisible(find.text(l.ruleStartNew));
        await t.tap(find.text(l.ruleStartNew));
        await settle();
      }

      await unfold();
      expect(find.text(l.ruleNewDirect), findsOneWidget);
      expect(find.text(l.ruleNewNamed).hitTestable(), findsOneWidget, reason: 'the last of what opened is in view');
      expect(find.text(l.ruleNewBlock), findsOneWidget, reason: 'there can be a second one');
      expect(find.text(l.ruleHasIt), findsOneWidget, reason: 'the site it is under is in the block list');
      expect(find.text(l.ruleAskedAfter(l.ruleQuickBlock)), findsNWidgets(3), reason: 'Work, and a new direct or proxy rule (not another block one), come after the rule that decides');
      await _shot('add_rule_lists_${locale}_${size.width.toInt()}');
      await t.ensureVisible(find.text('Bank'));
      await t.pump();
      await t.tap(find.text('Bank'));
      await settle();
      expect(find.text('Bank').hitTestable(), findsOneWidget, reason: 'only opening scrolls, not a pick');
      expect(find.text(l.ruleHasIt), findsNothing);
      await t.ensureVisible(find.text(l.ruleQuickBlock));
      await t.tap(find.text(l.ruleQuickBlock));
      await settle();
      expect(await spec(l.ruleQuickBlock), {'domain_suffix': ['example.com'], 'applications': ['/Applications/Bank.app']});
      expect(rule(l.ruleQuickBlock).entries, 2);
      expect(jsonEncode(await spec('Work')), '{"domain":["x.com"]}');

      // A new rule with a name and an action of its own.
      await open([siteMatch('203.0.113.9')]);
      await unfold();
      await t.ensureVisible(find.text(l.ruleNewNamed));
      await t.tap(find.text(l.ruleNewNamed));
      await settle();
      await _shot('add_rule_new_${locale}_${size.width.toInt()}');
      await t.tap(find.text(l.actionTunnel).last);
      await settle();
      expect(find.text(l.ruleActiveServer), findsOneWidget, reason: 'one server can be chosen');
      await t.tap(find.text(l.save));
      await settle();
      expect(await spec('203.0.113.9'), {'ip_cidr': ['203.0.113.9']});
      expect(rule('203.0.113.9').action, RuleAction.tunnel);

      // A second block list, and a third, are numbered, and made in one tap.
      for (final i in [2, 3]) {
        await open([siteMatch('203.0.113.$i')]);
        await unfold();
        await t.ensureVisible(find.text(l.ruleNewBlock));
        await t.tap(find.text(l.ruleNewBlock));
        await settle();
        expect(await spec('${l.ruleQuickBlock} $i'), {'ip_cidr': ['203.0.113.$i']});
        expect(rule('${l.ruleQuickBlock} $i').action, RuleAction.block);
      }

      // Advanced: the full editor, filled in.
      await open([siteMatch('203.0.113.7')]);
      await t.tap(find.widgetWithText(SprButton, l.advanced));
      await settle();
      expect(find.text(l.ruleCreate), findsWidgets);
      expect(find.text('203.0.113.7'), findsWidgets);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(minutes: 2));
    });
  }
}
