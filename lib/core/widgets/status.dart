import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/colors.dart';
import '../theme/text_styles.dart';
import 'basics.dart';

/// How long the dot of a pill takes to go out, and to come back.
const _blinkTime = Duration(milliseconds: 900);

/// A short word in a capsule: what state something is in ([SprPill.status]), a value or a count ([SprPill.new]), or what a menu is set to
/// ([SprPill.menu], inside an `SprMenuButton`).
class SprPill extends StatelessWidget {
  const SprPill(this.text, {super.key, required this.tone, this.mono = false})
      : _small = true,
        blink = false,
        dot = false,
        icon = null,
        open = null,
        hover = false;
  const SprPill.status(this.text, {super.key, required this.tone, this.dot = true, this.blink = false})
      : _small = false,
        mono = false,
        icon = null,
        open = null,
        hover = false;
  const SprPill.menu(this.text, {super.key, required this.tone, this.icon, required bool this.open, this.hover = false})
      : _small = false,
        mono = false,
        blink = false,
        dot = false;

  final bool _small;
  final String text;
  final Color tone;

  /// An address or a key.
  final bool mono;

  /// A dot before the word, which [blink]s while the state is on its way to another.
  final bool dot, blink;
  final IconData? icon;

  /// Of the menu; null when it is none.
  final bool? open;
  final bool hover;


  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final small = _small;
    final style = (mono ? t.mono : (small ? t.caption.tabular : t.labelStrong)).copyWith(color: tone);
    return AnimatedContainer(
      duration: Motion.medium,
      padding: small ? const EdgeInsets.symmetric(horizontal: Space.s, vertical: Space.hair) : const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.tight),
      decoration: BoxDecoration(color: hover || (open ?? false) ? tone.tintStrong : tone.tint, borderRadius: BorderRadius.circular(small ? Radii.control : Radii.full)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[_Dot(tone, blink: blink), const SizedBox(width: Space.s)],
          if (icon != null) ...[Icon(icon, size: IconSize.s, color: tone), const SizedBox(width: Space.tight)],
          Flexible(child: SprFadeText(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
          if (open case final open?) ...[
            const SizedBox(width: Space.xs),
            AnimatedRotation(turns: open ? 0.5 : 0, duration: Motion.fast, child: Icon(LucideIcons.chevronDown, size: IconSize.s, color: tone)),
          ],
        ],
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  const _Dot(this.tone, {required this.blink});
  final Color tone;
  final bool blink;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final _ctl = AnimationController(vsync: this, duration: _blinkTime);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Dot old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final on = widget.blink && !MediaQuery.disableAnimationsOf(context);
    if (on == _ctl.isAnimating) return;
    if (on) {
      _ctl.repeat(reverse: true);
    } else {
      _ctl
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween(begin: 1.0, end: 0.25).animate(_ctl),
        child: AnimatedContainer(
          duration: Motion.medium,
          width: Space.s,
          height: Space.s,
          decoration: BoxDecoration(color: widget.tone, shape: BoxShape.circle),
        ),
      );
}

/// How far something is; without a [value], only that it goes on.
class SprProgressBar extends StatelessWidget {
  const SprProgressBar(this.value, {super.key});
  final double? value;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(Radii.full),
        child: LinearProgressIndicator(value: value, minHeight: Space.xs, color: context.c.accent, backgroundColor: context.c.control),
      );
}

/// Something about what is around it that the person should know, and what can be done about it. A warning, or an [error].
class SprAlert extends StatelessWidget {
  const SprAlert(this.text, {super.key, this.error = false, this.icon = LucideIcons.triangleAlert, this.actions = const []});
  final String text;
  final bool error;
  final IconData icon;
  final List<(String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tone = error ? c.danger : c.warning;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.xs),
        decoration: BoxDecoration(
          color: tone.tintSubtle,
          borderRadius: BorderRadius.circular(Radii.panel),
          border: Border.all(color: tone.outlineTone),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            // Two buttons beside the text leave it no room on a phone.
            final below = box.maxWidth < 420 && actions.isNotEmpty;
            // Low enough beside the text for the box to be as high as one without buttons.
            final buttons = [for (final (label, onTap) in actions) SprButton(label, size: below ? SprSize.medium : SprSize.small, onPressed: onTap)];
            final message = Row(
              children: [
                Icon(icon, size: IconSize.m, color: tone),
                const SizedBox(width: Space.m),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.s),
                    child: Text(text, style: context.t.body.copyWith(color: c.ink)),
                  ),
                ),
                if (!below) for (final b in buttons) Padding(padding: const EdgeInsetsDirectional.only(start: Space.s), child: b),
              ],
            );
            if (!below) return message;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                message,
                Wrap(alignment: WrapAlignment.end, spacing: Space.s, runSpacing: Space.s, children: buttons),
                const SizedBox(height: Space.s),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Nothing here: why, and what to do about it.
class SprEmptyState extends StatelessWidget {
  const SprEmptyState({super.key, required this.icon, required this.title, required this.message, this.actions = const []});
  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final t = context.t;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xxxl, horizontal: Space.xl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: c.accent.tint, borderRadius: BorderRadius.circular(Radii.card)),
                child: Icon(icon, color: c.accent, size: IconSize.xl),
              ),
              const SizedBox(height: Space.l),
              Text(title, style: t.heading.copyWith(color: c.ink), textAlign: TextAlign.center),
              const SizedBox(height: Space.xs),
              Text(message, style: t.body.copyWith(color: c.inkSecondary), textAlign: TextAlign.center),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: Space.l),
                Wrap(alignment: WrapAlignment.center, spacing: Space.s, runSpacing: Space.s, children: actions),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
