import '../store/database.dart' show ThreatRow;

/// What one program asked of one known threat, all its requests together.
class Threat {
  const Threat({required this.app, required this.site, required this.kinds, required this.addresses, required this.ports, required this.attempts, required this.first, required this.last, required this.told});

  /// The program's path, the package on Android; empty when unknown.
  final String app;

  /// The name asked for, or the address.
  final String site;

  /// How it was asked for, each once: the network (tcp, udp, icmp) and what the traffic was read as, which can be empty.
  final Set<(String, String)> kinds;

  /// The addresses asked for that [site] does not say, and the ports.
  final Set<String> addresses;
  final Set<int> ports;
  final int attempts;

  /// A ping (ICMP) has no port, so nothing says which program sent it.
  bool get ping => app.isEmpty && kinds.isNotEmpty && kinds.every((k) => k.$1 == 'icmp');

  /// In milliseconds since 1970; [told] is 0 when the person never was.
  final int first, last, told;
  bool get byBrowser => isBrowser(app);
}

/// [rows] by program and site, the latest first.
List<Threat> threatsOf(List<ThreatRow> rows) {
  final by = <(String, String), List<ThreatRow>>{};
  for (final r in rows) {
    (by[(r.app, r.site)] ??= []).add(r);
  }
  int most(List<ThreatRow> g, int Function(ThreatRow) of) => g.map(of).reduce((a, b) => a > b ? a : b);
  return [
    for (final g in by.values)
      Threat(
        app: g.first.app,
        site: g.first.site,
        kinds: {for (final r in g) if (r.network.isNotEmpty) (r.network, r.protocol)},
        addresses: {for (final r in g) if (r.address.isNotEmpty && r.address != r.site) r.address},
        ports: {for (final r in g) if (r.port != 0) r.port},
        attempts: g.fold(0, (n, r) => n + r.attempts),
        first: -most(g, (r) => -r.first),
        last: most(g, (r) => r.last),
        told: most(g, (r) => r.told),
      ),
  ]..sort((a, b) => b.last.compareTo(a.last));
}

/// How long the person is not told again of the same program and site, and of the same program with another site.
const threatAgain = Duration(days: 1), threatAppAgain = Duration(hours: 1);

/// Which of [rows] to tell of at [now]: a program that reaches for many sites is told of once, not once a site.
List<ThreatRow> threatsToTell(List<ThreatRow> rows, DateTime now) {
  final at = now.millisecondsSinceEpoch;
  bool told(Iterable<ThreatRow> of, Duration within) => of.any((r) => r.told > 0 && at - r.told < within.inMilliseconds);
  return [
    for (final r in rows)
      if (r.last > r.told && !told(rows.where((x) => x.app == r.app), threatAppAgain) && !told(rows.where((x) => x.app == r.app && x.site == r.site), threatAgain)) r,
  ];
}

/// Whether [app] is a web browser, whose blocked threat is most often a link or an ad on a page and not a program of its own.
bool isBrowser(String app) => _browser.hasMatch(app);

// On macOS by the application's bundle (only where apps are installed: any folder can hold a "Safari.app"), and WebKit's own process, which loads Safari's
// pages; on Android by the package.
final _browser = RegExp(
  r'^/Applications/(Safari|Google Chrome( Beta| Dev| Canary)?|Chromium|Firefox( Developer Edition| Nightly)?|Microsoft Edge( Beta| Dev| Canary)?|Brave Browser|Opera( GX)?|Vivaldi|Arc|Dia|Orion|DuckDuckGo|Tor Browser|Zen|LibreWolf|Yandex)\.app/'
  r'|^/System/(Volumes/Preboot/Cryptexes/App|Cryptexes/App)?.*/(Safari\.app|WebKit\.framework)/'
  r'|^(com\.android\.chrome|com\.chrome\.(beta|dev|canary)|org\.chromium\.chrome|org\.mozilla\.(firefox|firefox_beta|fenix|focus)|com\.microsoft\.emmx|com\.brave\.browser|com\.opera\.(browser|mini\.native|gx)|com\.vivaldi\.browser|com\.duckduckgo\.mobile\.android|com\.sec\.android\.app\.sbrowser|org\.torproject\.torbrowser|com\.yandex\.browser)$',
);
