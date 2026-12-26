import 'dart:io' show InternetAddress;

/// One value a custom rule can hold: its field (sing-box's name) and what is in it. [name] is what people know it by.
typedef RuleMatch = ({String name, String field, String value});

/// The main domain of a host name: its last two labels, or three under a short second-level one (example.co.uk). The service groups
/// connections by the same rule; no public suffix list is used, so a few names are read as one level too short.
String mainDomain(String host) {
  final labels = host.split('.');
  final n = labels.length;
  if (n <= 2) return host;
  final take = labels[n - 1].length == 2 && labels[n - 2].length <= 3 ? 3 : 2;
  return labels.sublist(n - take).join('.');
}

/// A site with everything under it, or an address.
RuleMatch siteMatch(String site) => (name: site, field: InternetAddress.tryParse(site) == null ? 'domain_suffix' : 'ip_cidr', value: site);

/// What a rule about [host] can match: the name alone, or its site with everything under it. An address is only itself.
List<RuleMatch> hostMatches(String host) {
  final name = host.toLowerCase().replaceFirst(RegExp(r'\.$'), '');
  if (name.isEmpty) return const [];
  if (InternetAddress.tryParse(name) != null) return [siteMatch(name)];
  return [(name: name, field: 'domain', value: name), siteMatch(mainDomain(name))];
}

/// The one of [matches] to start with: the first, but the whole site for a site's own name or its "www.", which is hardly ever all of it
/// (Statistics counts what is under a site as the site).
RuleMatch suggestedMatch(List<RuleMatch> matches) {
  final first = matches.first;
  if (first.field != 'domain' || matches.length < 2) return first;
  final site = matches[1];
  return first.value == site.value || first.value == 'www.${site.value}' ? site : first;
}

/// Whether a value can be added to a custom rule's fields and only widen it: one that needs every field to match would match less, and
/// one that is turned around would let go of what is added.
bool takesValues(Map<String, dynamic> spec) => spec['mode'] != 'and' && spec['invert'] != true;

/// Whether [spec] matches [m] already: it has the value, or a site it is under.
bool hasMatch(Map<String, dynamic> spec, RuleMatch m) {
  List<String> values(String field) => [for (final v in spec[field] as List? ?? const []) '$v'.toLowerCase()];
  final value = m.value.toLowerCase();
  if (values(m.field).contains(value)) return true;
  if (m.field != 'domain' && m.field != 'domain_suffix') return false;
  return values('domain_suffix').any((s) => s.startsWith('.') ? value.endsWith(s) : value == s || value.endsWith('.$s'));
}
