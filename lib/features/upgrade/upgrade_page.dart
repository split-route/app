import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app.dart' show appLocalizationsDelegates, themeModeOf;
import '../../core/theme/theme.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../state/prefs.dart';
import 'wait_page.dart';

/// The app while the person's data is brought up to this version, before anything else of it runs: its own [MaterialApp] in the
/// person's theme and language, read from the preferences directly.
class UpgradeApp extends StatelessWidget {
  const UpgradeApp({super.key, required this.prefs, required this.first, required this.retry, required this.onDone, this.onRunningChanged});
  final SharedPreferences prefs;
  final Future<void> first;
  final Future<void> Function() retry;
  final VoidCallback onDone;
  final ValueChanged<bool>? onRunningChanged;

  @override
  Widget build(BuildContext context) {
    final p = Prefs(prefs);
    return MaterialApp(
      title: 'Split Route',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeModeOf(p.get(K.theme)),
      locale: localeOf(p.get(K.locale)),
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: UpgradePage(first: first, retry: retry, onDone: onDone, onRunningChanged: onRunningChanged),
    );
  }
}

/// What the person sees while the app brings their data up to this version (`AppUpgrader`): it can not be closed or left until
/// that is done. A failure shows what happened, with a way to try again and to copy the details for a report.
class UpgradePage extends StatefulWidget {
  const UpgradePage({super.key, required this.first, required this.retry, required this.onDone, this.onRunningChanged});

  /// The run already under way when the page opened.
  final Future<void> first;

  /// Starts another run after a failure.
  final Future<void> Function() retry;
  final VoidCallback onDone;

  /// False when a run failed, true when another starts: what may close the window follows it.
  final ValueChanged<bool>? onRunningChanged;

  @override
  State<UpgradePage> createState() => _UpgradePageState();
}

class _UpgradePageState extends State<UpgradePage> {
  /// What stopped the last run; null while one runs.
  (Object, StackTrace)? _failure;

  @override
  void initState() {
    super.initState();
    _follow(widget.first);
  }

  void _follow(Future<void> run) {
    run.then(
      (_) => widget.onDone(),
      onError: (Object e, StackTrace s) {
        widget.onRunningChanged?.call(false);
        if (mounted) setState(() => _failure = (e, s));
      },
    );
  }

  void _retry() {
    widget.onRunningChanged?.call(true);
    setState(() => _failure = null);
    _follow(widget.retry());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final failure = _failure;
    return PopScope(
      canPop: false,
      child: failure == null
          ? WaitPage(stage: WaitStage.running, title: l.upgradeTitle, body: l.upgradeBody)
          : WaitPage(
              stage: WaitStage.failed,
              title: l.upgradeFailedTitle,
              body: l.upgradeFailedBody,
              actions: [
                SprButton(l.upgradeRetry, kind: SprButtonKind.solid, icon: LucideIcons.rotateCw, onPressed: _retry),
                SprButton(
                  l.upgradeCopyDetails,
                  icon: LucideIcons.copy,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: '${failure.$1}\n${failure.$2}'));
                    if (context.mounted) showToast(context, l.copied);
                  },
                ),
              ],
            ),
    );
  }
}
