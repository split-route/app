import 'dart:io' show InternetAddress;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/colors.dart';
import '../theme/text_styles.dart';

/// A site's icon ([picture]), or its first letter on a color that is always the same for it. A globe when [site] is no name or an address.
class SprSiteIcon extends StatelessWidget {
  const SprSiteIcon(this.site, {super.key, this.picture, this.size = 24});
  final String site;
  final Uint8List? picture;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (picture case final picture?) {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        // White in both themes: icons are drawn for a browser's light tab.
        decoration: BoxDecoration(color: const Color(0xFFFFFFFF), shape: BoxShape.circle, border: Border.all(color: c.hairline)),
        child: Image.memory(picture, width: size * 0.62, height: size * 0.62, fit: BoxFit.contain, gaplessPlayback: true, filterQuality: FilterQuality.medium),
      );
    }
    // An international name's ASCII form starts with the same letters for all of them, and an address has no letter of its own.
    if (InternetAddress.tryParse(site) != null || !RegExp('^[a-z0-9]').hasMatch(site) || site.startsWith('xn--')) return Icon(LucideIcons.globe, size: size * 0.75, color: c.inkSecondary);
    final tones = [c.accent, c.success, c.warning, c.violet, c.danger];
    final tone = tones[site.codeUnits.fold(0, (a, b) => (a * 31 + b) & 0xFFFFFF) % tones.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: tone.withValues(alpha: 0.16), shape: BoxShape.circle),
      child: ExcludeSemantics(child: Text(site[0].toUpperCase(), textScaler: TextScaler.noScaling, style: fontStyle(size * 0.5, 600, tone, 0, 1))),
    );
  }
}
