import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:world_flags/world_flags.dart';

import '../../domain/describe.dart';
import '../theme/colors.dart';
import 'basics.dart' show kFast;

/// The logo and brand color of a network the service names by key (see `providerKey` in the core). The logos are Simple Icons marks,
/// one color, drawn white on the brand color.
const _networks = <String, (String, Color)>{
  'cloudflare': ('cloudflare', Color(0xFFF38020)),
  'azure': ('microsoftazure', Color(0xFF0078D4)),
  'amazon': ('amazonaws', Color(0xFF232F3E)),
  'oracle': ('oracle', Color(0xFFF80000)),
  'hetzner': ('hetzner', Color(0xFFD50C2D)),
  'ovh': ('ovh', Color(0xFF123F6D)),
  'fastly': ('fastly', Color(0xFFFF282D)),
  'digitalocean': ('digitalocean', Color(0xFF0080FF)),
  'alibaba': ('alibabacloud', Color(0xFFFF6A00)),
  'google': ('googlecloud', Color(0xFF4285F4)),
  'starlink': ('satellite', Color(0xFF000000)),
};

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
