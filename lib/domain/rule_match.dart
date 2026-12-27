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

/// The site [host] with everything under it; a "www." in front is dropped, as it is hardly ever all of a site. [RuleMatch.name] keeps
/// what was given, for [onlyName] to go back to.
RuleMatch wholeSite(String host) {
  final bare = host.startsWith('www.') ? host.substring(4) : host;
  return (name: host, field: 'domain_suffix', value: bare.contains('.') ? bare : host);
}

/// The name [host] and nothing under it.
RuleMatch onlyName(String host) {
  final name = host.replaceFirst(RegExp(r'^\.+'), '');
  return (name: name, field: 'domain', value: name);
}

final _label = RegExp(r'^[a-z0-9_-]{1,63}$'), _lastLabel = RegExp(r'^([a-z]+|xn--[a-z0-9-]+)$');

/// The host in a link or an address as people copy them ("https://user@www.example.com:8443/path"), in lower case.
String hostIn(String text) {
  var t = text.trim().toLowerCase().replaceFirst(RegExp(r'^[a-z][a-z0-9+.-]*://'), '').split(RegExp(r'[/?#]')).first.split('@').last;
  if (RegExp(r'^\[([^\]]*)\](:\d+)?$').firstMatch(t) case final m?) return m[1]!;
  if (InternetAddress.tryParse(t) == null) t = t.replaceFirst(RegExp(r':\d+$'), '');
  return t.replaceFirst(RegExp(r'\.$'), '');
}

/// The sites, addresses and ranges in [text], however they were written or pasted: links, names, "*.example.com", one a line or with
/// commas or spaces between. A site is taken with everything under it, a subdomain ("app.example.com") alone. [refused] is what is none of these.
({List<RuleMatch> matches, List<String> refused}) parseSites(String text) {
  final matches = <RuleMatch>[], refused = <String>[];
  for (final raw in text.split(RegExp(r'[\s,;،؛]+'))) {
    final token = raw.replaceAll(RegExp('^["\'<(`]+|["\'>)`]+\$'), '');
    if (token.isEmpty) continue;
    final m = _site(token);
    if (m == null) {
      refused.add(token);
    } else if (!matches.any((x) => x.field == m.field && x.value == m.value)) {
      matches.add(m);
    }
  }
  return (matches: matches, refused: refused);
}

RuleMatch? _site(String token) {
  if (RegExp(r'^([0-9a-fA-F.:]+)/(\d{1,3})$').firstMatch(token) case final m?) {
    final ip = InternetAddress.tryParse(m[1]!);
    if (ip != null) return int.parse(m[2]!) <= ip.rawAddress.length * 8 ? (name: token, field: 'ip_cidr', value: token.toLowerCase()) : null;
  }
  var host = hostIn(token);
  if (InternetAddress.tryParse(host) != null) return host.contains('%') ? null : siteMatch(host);
  // ".ir" and "*.ir" say themselves that they mean what is under a name; a bare word is more likely a mistake.
  final under = RegExp(r'^\*?\.').firstMatch(host);
  if (under != null) host = host.substring(under.end);
  final labels = host.split('.');
  if (host.length > 253 || (labels.length < 2 && under == null) || !labels.every(_label.hasMatch) || !_lastLabel.hasMatch(labels.last)) return null;
  // A subdomain was written for itself; a site's own name, or its "www.", for all of it.
  final site = mainDomain(host);
  return under != null || host == site || host == 'www.$site' ? wholeSite(host) : onlyName(host);
}

const _sites = {'domain', 'domain_suffix', 'ip_cidr'};
const _targets = {..._sites, 'domain_keyword', 'domain_regex', 'process_name', 'process_path', 'process_path_regex', 'applications'};

/// What a custom rule matches as a plain list, or null when it is more than one: sites, addresses and apps, any of which is enough.
List<RuleMatch>? plainMatches(Map<String, dynamic> spec, List<String> urls) {
  if (urls.isNotEmpty || !takesValues(spec)) return null;
  final out = <RuleMatch>[];
  for (final MapEntry(key: field, value: values) in spec.entries) {
    if (field == 'mode' || field == 'invert') continue;
    final app = field == 'applications' || field == 'process_path';
    if (values is! List || !(app || _sites.contains(field))) return null;
    for (final v in values) {
      out.add((name: app ? '$v'.split('/').lastWhere((x) => x.isNotEmpty, orElse: () => '$v').replaceFirst(RegExp(r'\.app$'), '') : '$v', field: field, value: '$v'));
    }
  }
  return out;
}

/// [matches] as a custom rule's fields.
Map<String, List<String>> fieldsOf(Iterable<RuleMatch> matches) {
  final out = <String, List<String>>{};
  for (final m in matches) {
    final values = out[m.field] ??= [];
    if (!values.contains(m.value)) values.add(m.value);
  }
  return out;
}

/// Whether a custom rule is about sites, addresses or apps somebody named, and not about a kind of traffic or a downloaded list.
bool namesTargets(Map<String, dynamic> spec, List<String> urls) {
  if (spec['invert'] == true || urls.isNotEmpty) return false;
  final fields = [for (final k in spec.keys) if (k != 'mode' && k != 'invert') k];
  return fields.isNotEmpty && (spec['mode'] == 'and' ? fields.any(_targets.contains) : fields.every(_targets.contains));
}

/// The order new rules go in by what they do: block, then direct, then the VPN.
int actionTier(String action) => switch (action) { 'block' => 0, 'direct' => 1, _ => 2 };
