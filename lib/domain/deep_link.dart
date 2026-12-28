import 'names.dart';

/// What a link asks the app to add: [data] is a subscription address or, for our own link, anything the Paste tab takes (share
/// links, a sing-box or WireGuard configuration); [name] is the name the link suggests, or ''.
typedef LinkImport = ({String data, String name});

/// The schemes other clients register (Hiddify, the sing-box, Clash and V2Ray families): `<scheme>://install-config?url=<address>`.
const foreignLinkSchemes = {'hiddify', 'v2ray', 'v2rayn', 'v2rayng', 'clash', 'clashmeta', 'sing-box'};

/// A link this big is not a share link or an address.
const maxLinkBytes = 256 * 1024;

/// What [raw] asks for, or null when it is not a link of ours or of one of the families above, or asks for nothing.
///
/// - `splitroute://servers/import?data=<text>&name=<name>`: ours. `data` is whatever the Paste tab takes. Later `routing/rules/import`
///   follows the same shape.
/// - `hiddify://import/<address>#<name>` and `hiddify://install-config?url=<address>#<name>`: Hiddify's.
/// - `v2ray`, `v2rayn`, `v2rayng`, `clash`, `clashmeta`, `sing-box`: `<scheme>://<anything>?url=<address>&name=<name>`; the name may
///   also come in the fragment, as `sing-box://import-remote-profile?url=<address>#<name>` has it.
///
/// A link only asks. The foreign ones carry a subscription address and nothing else: it must be http or https.
LinkImport? parseDeepLink(String raw) {
  final text = raw.trim();
  if (text.isEmpty || text.length > maxLinkBytes) return null;
  final uri = Uri.tryParse(text);
  if (uri == null || !uri.hasScheme) return null;
  final scheme = uri.scheme.toLowerCase();
  final q = _query(uri);

  String? data;
  String? name;
  if (scheme == 'splitroute') {
    if (uri.host.toLowerCase() != 'servers' || uri.path != '/import') return null;
    data = q['data'];
    name = q['name'];
  } else if (foreignLinkSchemes.contains(scheme)) {
    data = q['url'];
    if (data == null && scheme == 'hiddify' && uri.path.length > 1) {
      // hiddify://import/<address>#name: the address is the path, and its own query stays with it.
      data = uri.path.substring(1) + (uri.hasQuery ? '?${uri.query}' : '');
    }
    name = (q['name']?.isNotEmpty ?? false) ? q['name'] : _decode(uri.fragment);
    if (data == null || !isSubscriptionLink(data)) return null;
  } else {
    return null;
  }
  data = data?.trim();
  if (data == null || data.isEmpty) return null;
  return (data: data, name: cleanLinkName(name ?? ''));
}

/// What a link or a shortcut can have the app do. [link] is the link's host and path.
enum AppAction {
  open('open'),
  connect('connect'),
  disconnect('disconnect'),
  toggle('toggle'),
  pause('pause'),
  server('servers/use'),
  profile('routing/profile'),
  updateSubs('update-subs'),
  test('test');

  const AppAction(this.link);
  final String link;

  static AppAction? of(String link) => values.where((a) => a.link == link).firstOrNull;
}

/// [name] is the server's, the profile's or the page's to open, else ''; [minutes] is a pause's.
typedef AppCommand = ({AppAction action, String name, int minutes});

const defaultPauseMinutes = 15, maxPauseMinutes = 24 * 60;

/// The command in a link of ours, or null when it is none: `splitroute://open` (shows the app; `open?page=<name>` one of its pages), `connect`, `disconnect`, `toggle`, `pause?minutes=<1-1440>`,
/// `servers/use?name=<name>`, `routing/profile?name=<name>`, `update-subs`, `test`.
AppCommand? parseCommandLink(String raw) {
  final text = raw.trim();
  if (text.length > maxLinkBytes) return null;
  final uri = Uri.tryParse(text);
  if (uri == null || uri.scheme.toLowerCase() != 'splitroute') return null;
  final action = AppAction.of('${uri.host}${uri.path}'.toLowerCase().replaceFirst(RegExp(r'/$'), ''));
  if (action == null) return null;
  final q = _query(uri);
  final name = cleanLinkName(q[action == AppAction.open ? 'page' : 'name'] ?? '');
  if ((action == AppAction.server || action == AppAction.profile) && name.isEmpty) return null;
  final minutes = q['minutes'] == null ? defaultPauseMinutes : int.tryParse(q['minutes']!);
  if (minutes == null || minutes < 1 || minutes > maxPauseMinutes) return null;
  return (action: action, name: name, minutes: minutes);
}

Map<String, String> _query(Uri uri) {
  try {
    return uri.queryParameters;
  } on FormatException {
    return const {};
  }
}

String _decode(String s) {
  try {
    return Uri.decodeComponent(s);
  } on ArgumentError {
    return s;
  }
}

/// Text that is one http or https address: a subscription. Anything else (share links, sing-box JSON, a WireGuard file) is for the
/// core's importer.
bool isSubscriptionLink(String text) {
  final t = text.trim();
  if (t.contains(RegExp(r'\s'))) return false;
  final u = Uri.tryParse(t);
  return u != null && (u.scheme == 'http' || u.scheme == 'https') && u.host.isNotEmpty;
}

/// A name from a link, as it may be shown and stored: no control or direction-changing characters (they can make a name read as
/// something else), trimmed, and cut to the service's limit.
String cleanLinkName(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final control = r < 0x20 || (r >= 0x7f && r < 0xa0);
    final bidi = (r >= 0x202a && r <= 0x202e) || (r >= 0x2066 && r <= 0x2069) || r == 0x200e || r == 0x200f || r == 0x061c;
    if (!control && !bidi) b.writeCharCode(r);
  }
  return capName(b.toString().trim());
}

/// The host of a web address in ASCII, with a non-ASCII label as `xn--…`: what is shown to confirm a link, so a letter that only
/// looks like another one can not pass for it. Null when [url] has no host.
String? asciiHostOf(String url) {
  var host = Uri.tryParse(url.trim())?.host;
  if (host == null || host.isEmpty) return null;
  // Uri keeps a host in another script percent-encoded.
  host = _decode(host);
  return host.toLowerCase().split('.').map(_toAsciiLabel).join('.');
}

String _toAsciiLabel(String label) {
  if (label.runes.every((r) => r < 0x80)) return label;
  return 'xn--${_punycode(label.runes.toList())}';
}

/// RFC 3492, the encoder only.
String _punycode(List<int> input) {
  const base = 36, tMin = 1, tMax = 26, skew = 38, damp = 700;
  int adapt(int delta, int numPoints, bool first) {
    delta = first ? delta ~/ damp : delta ~/ 2;
    delta += delta ~/ numPoints;
    var k = 0;
    while (delta > ((base - tMin) * tMax) ~/ 2) {
      delta ~/= base - tMin;
      k += base;
    }
    return k + (base - tMin + 1) * delta ~/ (delta + skew);
  }

  String digit(int d) => String.fromCharCode(d < 26 ? d + 0x61 : d - 26 + 0x30);

  final out = StringBuffer();
  for (final c in input) {
    if (c < 0x80) out.writeCharCode(c);
  }
  final basic = out.length;
  var h = basic;
  if (basic > 0) out.write('-');
  var n = 0x80, delta = 0, bias = 72;
  while (h < input.length) {
    var m = 0x7fffffff;
    for (final c in input) {
      if (c >= n && c < m) m = c;
    }
    delta += (m - n) * (h + 1);
    n = m;
    for (final c in input) {
      if (c < n) delta++;
      if (c == n) {
        var q = delta;
        for (var k = base;; k += base) {
          final t = k <= bias ? tMin : (k >= bias + tMax ? tMax : k - bias);
          if (q < t) break;
          out.write(digit(t + (q - t) % (base - t)));
          q = (q - t) ~/ (base - t);
        }
        out.write(digit(q));
        bias = adapt(delta, h + 1, h == basic);
        delta = 0;
        h++;
      }
    }
    delta++;
    n++;
  }
  return out.toString();
}
