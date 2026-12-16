import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/subscription_sync.dart';
import 'package:splitroute/store/database.dart';
import 'package:splitroute/wire/splitroute/v1/supervisor.pb.dart' as pb;

pb.Node node(String name, {String o = '{"a":1}', String protocol = 'vless'}) =>
    pb.Node(name: name, protocol: protocol, options: utf8.encode(o));

Server stored(
  String id,
  String name, {
  String o = '{"a":1}',
  String? via,
  String protocol = 'vless',
}) => Server(
  id: id,
  name: name,
  protocol: protocol,
  options: o,
  needsAuth: false,
  keyEncrypted: false,
  viaServerId: via,
  remoteOverride: '',
  country: '',
  sourceHash: hashOptions(o),
  warning: '',
  position: 0,
);

void main() {
  providerLinkTests();
  test('new servers are added, changed ones updated, vanished ones removed, the same ones left alone', () {
    final p = planSubscriptionSync(
      stored: [
        stored('t1', 'Same'),
        stored('t2', 'Changed'),
        stored('t3', 'Gone'),
      ],
      nodes: [
        node('Same'),
        node('Changed', o: '{"a":2}'),
        node('New'),
      ],
    );
    expect(p.add.map((n) => n.name), ['New']);
    expect(p.update.keys, ['t2']);
    expect(p.remove, ['t3']);
  });

  test('an unchanged server whose stored credentials are missing is written again, so they come back', () {
    final p = planSubscriptionSync(
      stored: [stored('t1', 'Intact'), stored('t2', 'Lost')],
      nodes: [node('Intact'), node('Lost')],
      lacksCredentials: (have, _) => have.id == 't2',
    );
    expect(p.update.keys, ['t2']);
    expect(p.add, isEmpty);
  });

  test('a duplicate name in one answer is taken once', () {
    final p = planSubscriptionSync(
      stored: const [],
      nodes: [node('A'), node('a'), node('B')],
    );
    expect(p.add.map((n) => n.name), ['A', 'B']);
  });

  test('filters keep and drop by name, then the maximum applies', () {
    final nodes = [
      for (final n in ['DE 1', 'DE 2', 'NL 1', 'US trial']) node(n),
    ];
    expect(
      planSubscriptionSync(
        stored: const [],
        nodes: nodes,
        include: 'de|nl',
        exclude: 'trial',
      ).add.map((n) => n.name),
      ['DE 1', 'DE 2', 'NL 1'],
    );
    expect(
      planSubscriptionSync(
        stored: const [],
        nodes: nodes,
        max: 2,
      ).add.map((n) => n.name),
      ['DE 1', 'DE 2'],
    );
    expect(
      planSubscriptionSync(stored: const [], nodes: nodes, include: '(').add,
      hasLength(4),
      reason: 'a filter that does not compile keeps everything',
    );
  });

  test(
    'a filter that would keep nothing of a non-empty answer changes nothing',
    () {
      final p = planSubscriptionSync(
        stored: [stored('t1', 'Old')],
        nodes: [node('A')],
        include: 'zzz',
      );
      expect([p.add, p.update, p.remove], everyElement(isEmpty));
      expect(p.note, isNotNull);
    },
  );

  test('a server still in use stays when the provider drops it, and so does what it goes through', () {
    final p = planSubscriptionSync(
      stored: [
        stored('t1', 'Hop'),
        stored('t2', 'Used', via: 't1'),
        stored('t3', 'Free'),
      ],
      nodes: [node('Other')],
      needed: {'t2'},
    );
    expect(p.remove, ['t3']);
    expect(p.kept.toSet(), {'t1', 't2'});
  });

  test('the usage header', () {
    final u = parseUserinfo(
      'upload=100; download=200; total=1000; expire=1893456000',
    );
    expect([u.used, u.total, u.expires?.year], [300, 1000, 2030]);
    expect(parseUserinfo(null).total, isNull);
    expect(parseUserinfo('garbage').used, isNull);
  });

  test('the provider name comes from the headers', () {
    expect(subscriptionTitle({'profile-title': 'My Provider'}), 'My Provider');
    expect(subscriptionTitle({'profile-title': 'My%20Provider%20%F0%9F%87%A9%F0%9F%87%AA'}), 'My Provider 🇩🇪');
    expect(subscriptionTitle({'profile-title': 'base64:${base64.encode(utf8.encode('Provider ✓'))}'}), 'Provider ✓');
    expect(subscriptionTitle({'profile-title': 'base64:${base64.encode(utf8.encode('No padding')).replaceAll('=', '')}'}), 'No padding');
    expect(subscriptionTitle({'profile-title': 'base64:!!!'}), isNull);
    expect(subscriptionTitle({'content-disposition': 'attachment; filename="Fast Net.yaml"'}), 'Fast Net');
    expect(subscriptionTitle({'content-disposition': "attachment; filename*=UTF-8''Caf%C3%A9.txt"}), 'Café');
    expect(subscriptionTitle({'profile-title': 'A', 'content-disposition': 'attachment; filename=b.txt'}), 'A');
    expect(subscriptionTitle({}), isNull);
    expect(subscriptionTitle({'profile-title': '   '}), isNull);
    expect(subscriptionTitle({'content-disposition': 'inline'}), isNull);
  });
}

void providerLinkTests() {
  test('provider links keep only http and https addresses', () {
    expect(providerLink({'support-url': ' https://t.me/help '}, 'support-url'), 'https://t.me/help');
    expect(providerLink({'support-url': 'http://example.com/x'}, 'support-url'), 'http://example.com/x');
    expect(providerLink({'support-url': 'javascript:alert(1)'}, 'support-url'), '');
    expect(providerLink({'support-url': 'file:///etc/passwd'}, 'support-url'), '');
    expect(providerLink({'support-url': 'tg://resolve?domain=x'}, 'support-url'), '');
    expect(providerLink(const {}, 'support-url'), '');
  });
}
