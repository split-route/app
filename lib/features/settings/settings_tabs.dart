import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/widgets/controls.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../shell/destination_meta.dart';

/// General, Advanced and About as tabs at the top of a settings page. Only on a phone, where the sidebar that lists them is
/// not there.
class SettingsTabs extends ConsumerWidget {
  const SettingsTabs({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!context.isCompact) return const SizedBox.shrink();
    final l = AppL10n.of(context);
    final page = ref.watch(navProvider).page;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 4),
      child: SegmentTabs<Destination>(
        options: settingsPages,
        selected: settingsPages.contains(page) ? page : Destination.general,
        label: (d) => d.title(l),
        expand: true,
        onChanged: (d) => ref.read(navProvider.notifier).go(d),
      ),
    );
  }
}
