import 'dart:math' as math;

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app.dart' show appLocalizationsDelegates, localeOf, themeModeOf;
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../state/prefs.dart';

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
    final c = context.c;
    final failure = _failure;
    final failed = failure != null;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: c.ground,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Space.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    failed ? _FailedMark(color: c.danger) : const _Gears(),
                    const SizedBox(height: Space.xxl),
                    Text(
                      failed ? l.upgradeFailedTitle : l.upgradeTitle,
                      style: AppText.title.copyWith(color: c.ink),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: Space.m),
                    Text(
                      failed ? l.upgradeFailedBody : l.upgradeBody,
                      style: AppText.body.copyWith(color: c.inkSecondary, height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: Space.xl),
                    if (failed)
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: Space.s,
                        runSpacing: Space.s,
                        children: [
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
                      )
                    else
                      SizedBox(
                        width: 160,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(minHeight: 3, color: c.accent, backgroundColor: c.control),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two meshed gears on the accent tile, turning; still when the system asks for reduced motion.
class _Gears extends StatefulWidget {
  const _Gears();

  @override
  State<_Gears> createState() => _GearsState();
}

class _GearsState extends State<_Gears> with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(vsync: this, duration: const Duration(seconds: 6));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // Like meshed gears: the small one turns the other way, and faster.
    Widget gear(double size, double speed, Alignment at) => Align(
      alignment: at,
      child: AnimatedBuilder(
        animation: _turn,
        builder: (_, child) => Transform.rotate(angle: _turn.value * speed * 2 * math.pi, child: child),
        child: Icon(LucideIcons.cog, size: size, color: c.accent),
      ),
    );
    return Semantics(
      image: true,
      child: Container(
        width: 132,
        height: 132,
        decoration: BoxDecoration(color: c.accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(Radii.hero + 10)),
        padding: const EdgeInsets.all(Space.l),
        child: Stack(
          children: [
            gear(64, 1, const Alignment(-0.45, -0.45)),
            gear(42, -1.5, const Alignment(0.62, 0.62)),
          ],
        ),
      ),
    );
  }
}

class _FailedMark extends StatelessWidget {
  const _FailedMark({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 132,
    height: 132,
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(Radii.hero + 10)),
    child: Icon(LucideIcons.triangleAlert, size: 56, color: color),
  );
}
