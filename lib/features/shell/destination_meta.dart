import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';

extension DestinationMeta on Destination {
  String title(AppL10n l) => switch (this) {
        Destination.home => l.home,
        Destination.servers => l.servers,
        Destination.routing => l.routing,
        Destination.statistics => l.statistics,
        Destination.tools => l.tools,
        Destination.general => l.general,
        Destination.advanced => l.advanced,
        Destination.about => l.about,
      };

  IconData get icon => switch (this) {
        Destination.home => LucideIcons.house,
        Destination.servers => LucideIcons.shield,
        Destination.routing => LucideIcons.gitBranch,
        Destination.statistics => LucideIcons.chartNoAxesColumn,
        Destination.tools => LucideIcons.wrench,
        Destination.general => LucideIcons.settings,
        Destination.advanced => LucideIcons.slidersHorizontal,
        Destination.about => LucideIcons.info,
      };

  Color get tile => switch (this) {
        Destination.home => AppColors.tileHome,
        Destination.servers => AppColors.tileServers,
        Destination.routing => AppColors.tileRouting,
        Destination.statistics => AppColors.tileStats,
        Destination.tools => AppColors.tileTools,
        Destination.general => AppColors.tileGeneral,
        Destination.advanced => AppColors.tileAdvanced,
        Destination.about => AppColors.tileAbout,
      };
}
