import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart' show setTheme;
import '../../core/platform.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/window_drag_zone.dart';
import '../../l10n/app_localizations.dart';
import '../../link/daemon_link.dart' show LinkState;
import '../../state/prefs.dart';
import '../../state/rules.dart';
import '../../state/services.dart' show installerProvider, syncProvider;
import '../routing/country_select.dart';

/// The first-run page: language, look and region. Language and look apply as they are picked; the region (the country rule's
/// country, in every profile) and the language, made the person's own choice, are saved by Get started, which also ends the page for
/// good. Shown once, to a new install and to one from before the page existed.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> with SingleTickerProviderStateMixin {
  late final _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  String? _country;
  List<String>? _countrySets; // set once another country is picked
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(
      ref.read(rulesProvider.notifier).country().then((c) {
        if (mounted) setState(() => _country ??= c);
      }),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _intro.value = 1;
    } else if (!_intro.isAnimating && _intro.value == 0) {
      unawaited(_intro.forward());
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  /// The computers, where the engine is a service of its own; on a phone it lives in the app.
  static bool get _needsService => isMacOS || isLinux;

  Future<void> _start() async {
    setState(() => _busy = true);
    final prefs = ref.read(prefsProvider.notifier);
    await prefs.set(K.locale, languageOf(ref.read(prefsProvider).get(K.locale)));
    if (_countrySets case final sets?) {
      await ref.read(rulesProvider.notifier).setCountryEverywhere(sets);
    }
    await prefs.set(K.onboarded, true);
  }

  /// Item [i] of the page rises and fades in a little after the one before it.
  Widget _rise(int i, Widget child) {
    final a = CurvedAnimation(
      parent: _intro,
      curve: Interval(i * 0.1, 0.5 + i * 0.1, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.08), end: Offset.zero).animate(a),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final serviceUp = ref.watch(syncProvider.select((s) => s.link == LinkState.up));
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    final language = languageOf(p.get(K.locale));

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _rise(0, const Center(child: _Mark())),
        const SizedBox(height: 16),
        _rise(
          1,
          Column(
            children: [
              Text(
                l.onboardingTitle,
                textAlign: TextAlign.center,
                style: AppText.title.copyWith(color: c.ink, fontSize: 26),
              ),
              const SizedBox(height: 8),
              Text(
                l.onboardingSubtitle,
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: c.inkSecondary, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _rise(
          2,
          SprSection(
            children: [
              SprFormRow(
                icon: const SprIconTile(icon: LucideIcons.languages, tone: AppColors.tileGeneral),
                title: l.language,
                beside: true,
                trailing: SprSelect<String>(
                  key: const ValueKey('onboarding-language'),
                  options: const ['en', 'fa'],
                  selected: language,
                  label: languageName,
                  title: l.language,
                  onChanged: (v) => set(K.locale, v),
                ),
              ),
              // The note under the whole row: the title and the picker keep one line.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SprFormRow(
                    icon: const SprIconTile(icon: LucideIcons.mapPin, tone: AppColors.tileRouting),
                    title: l.region,
                    subtitle: l.regionNote,
                    beside: true,
                    trailing: CountrySelect(
                      key: const ValueKey('onboarding-region'),
                      selected: _country,
                      title: l.region,
                      width: null,
                      onChanged: (code, sets) => setState(() {
                        _country = code;
                        _countrySets = sets;
                      }),
                    ),
                  ),
                ],
              ),
              if (_needsService) const _ServiceRow(),
            ],
          ),
        ),
        _rise(
          3,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
                child: Text(
                  l.appearance,
                  style: AppText.secondary.copyWith(color: c.inkSecondary, fontWeight: FontWeight.w600),
                ),
              ),
              Row(
                children: [
                  for (final (i, t) in const ['system', 'light', 'dark'].indexed) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(
                      child: _ThemeChoice(
                        theme: t,
                        label: switch (t) {
                          'light' => l.themeLight,
                          'dark' => l.themeDark,
                          _ => l.themeSystem,
                        },
                        selected: p.get(K.theme) == t,
                        onTap: (tile) => setTheme(tile, ref, t),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _rise(
          4,
          SprButton(
            l.getStarted,
            kind: SprButtonKind.solid,
            height: 44,
            busy: _busy,
            // A computer needs the service to connect at all: the app opens once it is in.
            onPressed: _busy || (_needsService && !serviceUp) ? null : _start,
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: c.ground,
      body: Stack(
        children: [
          // A soft glow of the accent behind the mark: tone, no blur.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -1.1),
                  radius: 1.1,
                  colors: [
                    c.accent.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.16 : 0.10),
                    c.ground.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: body),
              ),
            ),
          ),
          if (isDesktop) const PositionedDirectional(top: 0, start: 0, end: 0, height: 40, child: SprWindowDragZone()),
        ],
      ),
    );
  }
}

/// The app's icon, raised off the page by a shadow in the accent's tone.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(Radii.hero),
      boxShadow: [BoxShadow(color: context.c.accent.withValues(alpha: 0.28), blurRadius: 28, offset: const Offset(0, 10))],
    ),
    child: ClipRRect(borderRadius: BorderRadius.circular(Radii.hero), child: Image.asset('assets/app_icon.png', width: 60, height: 60)),
  );
}

/// One look to pick: a small picture of the app in it (System: light and dark, split on the diagonal) and its name under it.
class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({required this.theme, required this.label, required this.selected, required this.onTap});
  final String theme;
  final String label;
  final bool selected;

  /// Given the tile's own context: the new look is revealed from it.
  final void Function(BuildContext tile) onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    const light = _Preview(AppColors.light);
    const dark = _Preview(AppColors.dark);
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: SprPressable(
        onTap: () => onTap(context),
        builder: (context, hover, pressed, focused) => AnimatedScale(
          scale: pressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          child: Column(
            children: [
              AnimatedContainer(
                duration: kMed,
                curve: Curves.easeOut,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Radii.panel + 3),
                  border: Border.all(
                    color: selected ? c.accent : (hover || focused ? c.inkSecondary.withValues(alpha: 0.5) : c.hairline),
                    width: 2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.panel - 2),
                  child: AspectRatio(
                    aspectRatio: context.isCompact ? 1.35 : 1.9, // a phone's tiles are narrow: taller, or the picture has no room
                    child: switch (theme) {
                      'light' => light,
                      'dark' => dark,
                      _ => Stack(
                        fit: StackFit.expand,
                        children: [
                          light,
                          ClipPath(clipper: _Diagonal(), child: dark),
                        ],
                      ),
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: kMed,
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? c.accent : Colors.transparent,
                      border: Border.all(color: selected ? c.accent : c.inkSecondary.withValues(alpha: 0.5), width: 1.5),
                    ),
                    child: selected ? const Icon(LucideIcons.check, size: 11, color: Colors.white) : null,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyStrong.copyWith(color: selected ? c.ink : c.inkSecondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The lower-right half, under the diagonal from the top right to the bottom left.
class _Diagonal extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(s.width, 0)
    ..lineTo(s.width, s.height)
    ..lineTo(0, s.height)
    ..close();

  @override
  bool shouldReclip(_Diagonal old) => false;
}

/// The app in miniature, in one palette: a sidebar with its items, and a page with a card and the accent's connect button.
class _Preview extends StatelessWidget {
  const _Preview(this.p);
  final AppColors p;

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, Color color, {double h = 4}) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(h)),
    );
    return ColoredBox(
      color: p.ground,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 22,
            color: p.sidebar,
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
            child: Column(
              children: [
                for (final tone in [p.accent, p.inkSecondary, p.inkSecondary]) ...[
                  bar(10, tone.withValues(alpha: 0.7)),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(28, p.ink.withValues(alpha: 0.75), h: 5),
                  const SizedBox(height: 7),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: p.hairline),
                      ),
                      padding: const EdgeInsets.all(6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar(24, p.inkSecondary.withValues(alpha: 0.6)),
                          const SizedBox(height: 4),
                          bar(16, p.inkSecondary.withValues(alpha: 0.35)),
                          const Spacer(),
                          Align(alignment: AlignmentDirectional.centerEnd, child: bar(20, p.accent, h: 8)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The service: installed here, with the system's password prompt. Installed means the app reached it, not that the installer
/// ended: until then a bar runs. A service that is already in (an earlier install) shows installed at once.
class _ServiceRow extends ConsumerStatefulWidget {
  const _ServiceRow();

  @override
  ConsumerState<_ServiceRow> createState() => _ServiceRowState();
}

class _ServiceRowState extends ConsumerState<_ServiceRow> {
  bool _installing = false;
  String? _error;

  Future<void> _install() async {
    final l = AppL10n.of(context);
    setState(() {
      _installing = true;
      _error = null;
    });
    final why = await ref.read(installerProvider).install();
    if (!mounted) return;
    if (why != null) {
      setState(() {
        _installing = false;
        _error = why == 'canceled' ? null : (why == 'missing' ? l.serviceMissing : l.serviceInstallFailed(why));
      });
      return;
    }
    // Installed: the bar runs until the app hears from the service, which starts on its own.
    final deadline = DateTime.now().add(const Duration(seconds: 20));
    while (mounted && ref.read(syncProvider).link != LinkState.up && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    if (!mounted) return;
    setState(() {
      _installing = false;
      if (ref.read(syncProvider).link != LinkState.up) _error = l.serviceNoAnswer;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final up = ref.watch(syncProvider.select((s) => s.link == LinkState.up));
    final Widget trailing;
    if (up) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.circleCheck, size: 16, color: c.success),
          const SizedBox(width: 6),
          Text(l.serviceInstalled, style: AppText.bodyStrong.copyWith(color: c.success)),
        ],
      );
    } else if (_installing) {
      trailing = SizedBox(
        width: 90,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(minHeight: 4, color: c.accent, backgroundColor: c.hairline),
        ),
      );
    } else {
      trailing = SprButton(l.serviceInstall, kind: SprButtonKind.solid, compact: true, onPressed: _install);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SprFormRow(
          icon: const SprIconTile(icon: LucideIcons.shieldCheck, tone: AppColors.tileServers),
          title: l.serviceRow,
          subtitle: l.serviceRowNote,
          beside: true,
          trailing: AnimatedSwitcher(
            duration: kMed,
            child: KeyedSubtree(key: ValueKey((up, _installing)), child: trailing),
          ),
        ),
        if (_error case final e?)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(56, 0, 16, 12),
            child: Text(e, style: AppText.secondary.copyWith(color: c.danger)),
          ),
      ],
    );
  }
}
