import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:world_flags/world_flags.dart';

import '../../domain/describe.dart';
import '../theme/colors.dart';
import 'basics.dart' show kFast;

/// The logo, brand color and name of a network the service names by key (see `providerKey` in the core). The logos are Simple Icons
/// marks, one color, drawn white on the brand color.
const _networks = <String, (String, Color, String)>{
  'cloudflare': ('cloudflare', Color(0xFFF38020), 'Cloudflare'),
  'azure': ('microsoftazure', Color(0xFF0078D4), 'Microsoft Azure'),
  'amazon': ('amazonaws', Color(0xFF232F3E), 'Amazon'),
  'oracle': ('oracle', Color(0xFFF80000), 'Oracle'),
  'hetzner': ('hetzner', Color(0xFFD50C2D), 'Hetzner'),
  'ovh': ('ovh', Color(0xFF123F6D), 'OVH'),
  'fastly': ('fastly', Color(0xFFFF282D), 'Fastly'),
  'digitalocean': ('digitalocean', Color(0xFF0080FF), 'DigitalOcean'),
  'alibaba': ('alibabacloud', Color(0xFFFF6A00), 'Alibaba'),
  'google cloud': ('googlecloud', Color(0xFF4285F4), 'Google Cloud'), // before the shorter name it holds
  'google': ('google', Color(0xFF4285F4), 'Google'),
  'starlink': ('satellite', Color(0xFF000000), 'Starlink'),
  'apple': ('apple', Color(0xFF6E6E73), 'Apple'), // a speed test's server
};

/// A network's name as it writes it, for its key; any other text as it is.
String networkName(String key) => _networks[key]?.$3 ?? key;

/// The key of the known network in a name like "CLOUDFLARENET" or "Hetzner Online GmbH", or "" (the core's `providerKey`).
String networkKey(String name) {
  final n = name.toLowerCase().replaceAll('-', ' ');
  if (n.contains('microsoft')) return 'azure';
  return _networks.keys.where(n.contains).firstOrNull ?? '';
}

/// A network's round mark, or nothing for a key that has none.
class SprNetworkMark extends StatelessWidget {
  const SprNetworkMark(this.network, {super.key, this.size = 12});
  final String network;
  final double size;

  @override
  Widget build(BuildContext context) {
    final n = _networks[network];
    if (n == null) return const SizedBox.shrink();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: n.$2, shape: BoxShape.circle),
      child: SvgPicture.asset(
        'assets/images/orgs/${n.$1}.svg',
        width: size * 0.66,
        height: size * 0.66,
        colorFilter: const ColorFilter.mode(Color(0xFFFFFFFF), BlendMode.srcIn),
      ),
    );
  }
}

/// A server's or an address's flag, drawn (not the system's emoji, which looks different on every platform and is missing on Windows).
/// [emoji] is the flag as the app keeps it: a country flag, or something else (England's flag), which is drawn as text. [network] puts that network's mark at the flag's corner.
class SprFlagIcon extends StatelessWidget {
  const SprFlagIcon(
    this.emoji, {
    super.key,
    this.size = 22,
    this.network = '',
    this.cdn = false,
  });
  final String emoji;
  final double size;
  final String network;

  /// With no flag yet, a server icon stands in its place; a cloud when the server is behind a CDN. A test or a lookup replaces either.
  final bool cdn;

  @override
  Widget build(BuildContext context) {
    final code = flagEmojiCode(emoji);
    final country = code == null ? null : WorldCountry.maybeFromCodeShort(code);
    final Widget flag;
    if (emoji.isEmpty) {
      flag = SizedBox(
        width: size,
        height: size,
        child: Icon(
          LucideIcons.cloud,
          size: size * 0.85,
          color: context.c.inkSecondary,
        ),
      );
    } else if (country != null) {
      flag = ClipOval(
        child: CountryFlag.simplified(
          country,
          height: size,
          width: size,
          aspectRatio: 1,
        ),
      );
    } else {
      flag = SizedBox(
        width: size,
        height: size,
        child: FittedBox(child: Text(emoji)),
      );
    }
    // A flag that is found later (a test, a lookup) fades in over the empty place, and one that changes cross-fades.
    return AnimatedSwitcher(
      duration: kFast,
      child: _frame(flag, ValueKey('$emoji/$network/$cdn')),
    );
  }

  Widget _frame(Widget flag, Key key) {
    if (network.isEmpty) {
      return SizedBox(key: key, width: size, height: size, child: flag);
    }
    return SizedBox(
      key: key,
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: flag),
          PositionedDirectional(
            bottom: -size * 0.15,
            end: -size * 0.15,
            child: SprNetworkMark(network, size: size * 0.5),
          ),
        ],
      ),
    );
  }
}
