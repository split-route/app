import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';

extension DestinationMeta on Destination {
  String title(AppL10n l) => switch (this) {
        Destination.home => l.home,
        Destination.servers => l.servers,
        Destination.routing => l.routing,
        Destination.statistics => l.statistics,
        Destination.more => l.more,
        Destination.general => l.general,
        Destination.advanced => l.advanced,
        Destination.about => l.about,
        Destination.connections => l.connections,
        Destination.speedTest => l.toolSpeedTest,
        Destination.leakTest => l.leakTest,
        Destination.warp => 'WARP',
        Destination.diagnosis => l.whyTitle,
        Destination.licenses => l.licenses,
        Destination.logs => l.logs,
        Destination.usage => l.usageCardTitle,
        Destination.control => l.controlTitle,
        Destination.threats => l.threatsTitle,
        Destination.security => l.secTitle,
      };

  IconData get icon => switch (this) {
        Destination.home => LucideIcons.house,
        Destination.servers => LucideIcons.shield,
        Destination.routing => LucideIcons.gitBranch,
        Destination.statistics => LucideIcons.chartNoAxesColumn,
        Destination.more => LucideIcons.layoutGrid,
        Destination.general => LucideIcons.settings,
        Destination.advanced => LucideIcons.slidersHorizontal,
        Destination.about => LucideIcons.info,
        Destination.connections => LucideIcons.activity,
        Destination.speedTest => LucideIcons.gauge,
        Destination.leakTest => LucideIcons.scanSearch,
        Destination.warp => LucideIcons.cloud,
        Destination.diagnosis => LucideIcons.stethoscope,
        Destination.licenses => LucideIcons.scale,
        Destination.logs => LucideIcons.scrollText,
        Destination.usage => LucideIcons.chartNoAxesColumn,
        Destination.control => LucideIcons.bot,
        Destination.threats => LucideIcons.shieldAlert,
        Destination.security => LucideIcons.shieldCheck,
      };
}
