import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../connections/connections_page.dart' show openConnections;
import '../routing/rule_dialogs.dart' show showRouteTest;
import '../settings/settings_tabs.dart' show openSettings;

/// The live connections and the route test are the app's own. Every other tool is a website that opens in the system browser: the leak tests measure what the browser does, which only the browser can
/// show, and the speed test is a service's own. A card each: three in a row on a wide window, two beside the icon sidebar, one on a phone.
class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final tools = <_Tool>[
      _Tool(l.connections, l.toolConnectionsDesc, null, LucideIcons.activity, open: () => openConnections(context, ref)),
      _Tool(l.testRoute, l.toolRouteTestDesc, null, LucideIcons.route, open: () => showRouteTest(context)),
      _Tool(
        l.toolSpeedTest,
        l.toolSpeedTestDesc,
        'https://www.speedtest.net',
        LucideIcons.gauge,
      ),
      _Tool(
        l.toolDnsLeak,
        l.toolDnsLeakDesc,
        'https://browserleaks.com/dns',
        LucideIcons.globe,
      ),
      _Tool(
        l.toolWebrtcLeak,
        l.toolWebrtcLeakDesc,
        'https://browserleaks.com/webrtc',
        LucideIcons.radioTower,
      ),
      _Tool(
        l.toolIpCheck,
        l.toolIpCheckDesc,
        'https://browserleaks.com/ip',
        LucideIcons.mapPin,
      ),
      _Tool(
        l.toolIpv6Leak,
        l.toolIpv6LeakDesc,
        'https://test-ipv6.com',
        LucideIcons.network,
      ),
    ];
    final columns = context.isCompact ? 1 : (context.isMedium ? 2 : 3);
    const gap = 12.0;
    return SprPageScaffold(
      title: l.more,
      // A phone's bar has More where Settings was: Settings opens from here (the sidebar lists it on a wider screen).
      actions: context.isCompact
          ? SprRoundButton(icon: LucideIcons.settings, tooltip: l.settingsGroup, onPressed: () => openSettings(context, ref))
          : null,
      children: [
        for (var i = 0; i < tools.length; i += columns) ...[
          if (i > 0) const SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < columns; j++) ...[
                  if (j > 0) const SizedBox(width: gap),
                  Expanded(
                    child: i + j < tools.length
                        ? _ToolCard(tools[i + j])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          l.toolsNote,
          style: AppText.secondary.copyWith(color: c.inkSecondary),
        ),
      ],
    );
  }
}

class _Tool {
  const _Tool(this.title, this.desc, this.url, this.icon, {this.open});
  final String title, desc;

  /// The website it opens; null for what is in the app, which [open] opens.
  final String? url;
  final VoidCallback? open;
  final IconData icon;
}

class _ToolCard extends StatelessWidget {
  const _ToolCard(this.tool);
  final _Tool tool;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SprPressable(
      onTap: () => switch (tool.url) {
        final url? => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        null => tool.open?.call(),
      },
      builder: (context, hover, pressed, focused) => focusRing(
        context,
        focused,
        AnimatedContainer(
          duration: kFast,
          decoration: BoxDecoration(
            color: Color.alphaBlend(
              pressed ? c.control : (hover ? c.hover : Colors.transparent),
              c.surface,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: c.control,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        tool.icon,
                        size: 20,
                        color: c.inkSecondary,
                      ),
                    ),
                    const Spacer(),
                    if (tool.url != null)
                      Icon(
                        LucideIcons.externalLink,
                        size: 15,
                        color: c.inkSecondary,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  tool.title,
                  style: AppText.body.copyWith(
                    color: c.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tool.desc,
                  style: AppText.secondary.copyWith(color: c.inkSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
