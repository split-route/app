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
      };

  IconData get icon => switch (this) {
        Destination.home => LucideIcons.house,
        Destination.servers => LucideIcons.shield,
        Destination.routing => LucideIcons.gitBranch,
        Destination.statistics => LucideIcons.chartNoAxesColumn,
        Destination.more => LucideIcons.shieldEllipsis,
        Destination.general => LucideIcons.settings,
        Destination.advanced => LucideIcons.slidersHorizontal,
        Destination.about => LucideIcons.info,
        Destination.connections => LucideIcons.activity,
      };
}
