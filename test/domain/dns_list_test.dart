import 'package:flutter_test/flutter_test.dart';
import 'package:splitroute/domain/dns_list.dart';

void main() {
  test('a stored list keeps its order and drops what the service would refuse, repeats, and the system resolver where it has no place', () {
    const raw = 'tcp|8.8.8.8\nsystem|\nhttps|https://dns.example.com/dns-query\nudp|not-an-address\ntcp|8.8.8.8\nbroken line\nudp|127.0.0.1';
    expect([for (final e in parseDnsList(raw, allowSystem: true)) e.encoded], ['tcp|8.8.8.8', 'system|', 'https|https://dns.example.com']);
    expect([for (final e in parseDnsList(raw, allowSystem: false)) e.encoded], ['tcp|8.8.8.8', 'https|https://dns.example.com']);
  });

  test('a list is never longer than the service accepts', () {
    final raw = [for (var i = 1; i <= 12; i++) 'udp|10.0.0.$i'].join('\n');
    expect(parseDnsList(raw, allowSystem: false), hasLength(maxDnsResolvers));
  });

  test('the tunnels\' list falls back to the one resolver the settings kept before lists', () {
    // The old default (TCP to 8.8.8.8) was never a choice: it gets the default list. Anything else the person set stays.
    expect(tunnelDnsEntries('', legacyType: 'tcp', legacyServer: '8.8.8.8'), defaultTunnelDns);
    // Every default is stored as the service accepts it.
    expect(parseDnsList(encodeDnsList(defaultTunnelDns), allowSystem: false), defaultTunnelDns);
    expect(defaultTunnelDns.map((e) => e.encoded), ['udp|1.1.1.1', 'udp|8.8.8.8', 'tcp|1.1.1.1', 'https|1.1.1.1', 'https|8.8.8.8', 'tls|1.1.1.1']);
    expect([for (final e in tunnelDnsEntries('', legacyType: 'tls', legacyServer: '9.9.9.9')) e.encoded], ['tls|9.9.9.9']);
    // No server, or one the service would refuse, is the default resolver, asked the way it was.
    expect([for (final e in tunnelDnsEntries('', legacyType: 'tls', legacyServer: '')) e.encoded], ['tls|1.1.1.1']);
    expect([for (final e in tunnelDnsEntries('', legacyType: 'udp', legacyServer: 'nope')) e.encoded], ['udp|1.1.1.1']);
    // A chosen list wins.
    expect([for (final e in tunnelDnsEntries('tls|9.9.9.9', legacyType: 'tcp', legacyServer: '8.8.8.8')) e.encoded], ['tls|9.9.9.9']);
  });

  test('the direct list is the system\'s own, then the tunnels\' default, until one is chosen', () {
    expect(directDnsEntries(''), [DnsEntry.system, ...defaultTunnelDns]);
    expect(directDnsEntries('garbage'), defaultDirectDns);
    expect(defaultDirectDns.length, lessThanOrEqualTo(maxDnsResolvers));
    expect(parseDnsList(encodeDnsList(defaultDirectDns), allowSystem: true), defaultDirectDns);
    expect(directDnsEntries('system|'), [DnsEntry.system]); // only the system's, when chosen, stays so
    expect([for (final e in directDnsEntries('system|\nudp|8.8.4.4')) e.encoded], ['system|', 'udp|8.8.4.4']);
  });
}
