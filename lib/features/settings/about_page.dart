import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import 'settings_tabs.dart';
import '../../state/prefs.dart';

const kAppVersion = '0.1.0';

class AboutPage extends ConsumerStatefulWidget {
  const AboutPage({super.key});
  @override
  ConsumerState<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends ConsumerState<AboutPage> {
  bool _checking = false;
  bool _checked = false;

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _checked = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (mounted) {
      setState(() {
        _checking = false;
        _checked = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    return PageScaffold(
      title: l.about,
      children: [
        const SettingsTabs(),
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Panel(
            radius: Radii.card,
            padding: const EdgeInsets.all(24),
            child: Row(children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.accentLight, c.accentDeep]),
                  boxShadow: [BoxShadow(color: c.accent.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 4))],
                ),
                child: const Icon(LucideIcons.shieldCheck, size: 34, color: Colors.white),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.appName, style: Type.title.copyWith(color: c.ink)),
                  const SizedBox(height: 2),
                  Text(l.version(kAppVersion), style: Type.body.copyWith(color: c.inkSecondary)),
                  const SizedBox(height: 8),
                  Text(l.aboutTagline, style: Type.body.copyWith(color: c.inkSecondary)),
                ]),
              ),
            ]),
          ),
        ),
        SettingsSection(title: l.about, children: [
          FormRow(
            title: l.checkUpdates,
            subtitle: _checked ? l.upToDate : null,
            trailing: AppButton(l.checkUpdates, busy: _checking, compact: true, onPressed: _check),
          ),
          ToggleRow(title: l.autoCheck, value: p.get(K.autoUpdateCheck), onChanged: (v) => set(K.autoUpdateCheck, v)),
          ToggleRow(title: l.autoDownload, value: p.get(K.autoUpdateDownload), enabled: p.get(K.autoUpdateCheck), onChanged: (v) => set(K.autoUpdateDownload, v)),
        ]),
        Padding(padding: const EdgeInsetsDirectional.only(start: 4), child: Text(l.geoCredit, style: Type.secondary.copyWith(color: c.inkSecondary))),
      ],
    );
  }
}
