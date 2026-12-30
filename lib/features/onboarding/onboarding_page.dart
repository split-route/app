import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart' show setTheme;
import '../../core/app_version.dart';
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
import '../../state/service_install.dart';
import '../../state/services.dart' show syncProvider;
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
  static const _introTime = Duration(milliseconds: 900);
  late final _intro = AnimationController(vsync: this, duration: _introTime);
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
    await prefs.set(D.seenVersion, kAppVersion); // new here: nothing has changed for them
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
    final link = ref.watch(syncProvider.select((s) => s.link));
    // A computer needs the service to connect at all: the one button puts it in first, then opens the app.
    final install = _needsService && link != LinkState.up;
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
                style: context.t.display.copyWith(color: c.ink),
              ),
              const SizedBox(height: 8),
              Text(
                l.onboardingSubtitle,
                textAlign: TextAlign.center,
                style: context.t.body.copyWith(color: c.inkSecondary, height: 1.45),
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
                icon: SprIconTile(icon: LucideIcons.languages, tone: c.inkSecondary),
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
                    icon: SprIconTile(icon: LucideIcons.mapPin, tone: c.inkSecondary),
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
                  style: context.t.labelStrong.copyWith(color: c.inkSecondary),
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
            !install ? l.getStarted : (link == LinkState.tooOld ? l.serviceUpdateTitle : l.serviceInstallTitle),
            kind: SprButtonKind.solid,
            busy: _busy,
            onPressed: _busy ? null : (install ? ref.read(serviceInstallProvider.notifier).run : _start),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: c.ground,
      body: Stack(
        children: [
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

/// The app's icon, flat on the page.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) =>
      ClipRRect(borderRadius: BorderRadius.circular(Radii.hero), child: Image.asset('assets/app_icon.png', width: 60, height: 60));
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
          duration: Motion.fast,
          child: Column(
            children: [
              AnimatedContainer(
                duration: Motion.medium,
                curve: Curves.easeOut,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Radii.panel + 3),
                  border: Border.all(
                    color: selected ? c.accent : (hover || focused ? c.controlOff : c.hairline),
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
                  SprRadioMark(on: selected),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: context.t.bodyStrong.copyWith(color: selected ? c.ink : c.inkSecondary),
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
                  bar(10, tone),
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
                  bar(28, p.ink, h: 5),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(Radii.control),
                        border: Border.all(color: p.hairline),
                      ),
                      padding: const EdgeInsets.all(6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar(24, p.inkSecondary),
                          const SizedBox(height: 4),
                          bar(16, p.inkSecondary.outlineTone),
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

/// Whether the service is in, which means the app reached it; the page's button installs it. One that is already in (an earlier install)
/// shows installed at once.
class _ServiceRow extends ConsumerWidget {
  const _ServiceRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final link = ref.watch(syncProvider.select((s) => s.link));
    final (icon, text, tone) = switch (link) {
      LinkState.up => (LucideIcons.circleCheck, l.serviceInstalled, c.success),
      LinkState.tooOld => (LucideIcons.circleArrowUp, l.serviceOld, c.warning),
      _ => (LucideIcons.circleDashed, l.serviceNotInstalled, c.inkSecondary),
    };
    return SprFormRow(
      icon: SprIconTile(icon: LucideIcons.shieldCheck, tone: c.inkSecondary),
      title: l.serviceRow,
      subtitle: l.serviceRowNote,
      beside: true,
      trailing: AnimatedSwitcher(
        duration: Motion.medium,
        child: Row(
          key: ValueKey(text),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: tone),
            const SizedBox(width: 6),
            Text(text, style: context.t.bodyStrong.copyWith(color: tone)),
          ],
        ),
      ),
    );
  }
}
