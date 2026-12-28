import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../control/server.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import 'tool_page.dart';

void openControl(BuildContext context, WidgetRef ref) => openTool(context, ref, Destination.control, const ControlPage());

/// The command line that comes inside the app (scripts/release_macos.sh puts it there).
String get _program => '${File(Platform.resolvedExecutable).parent.parent.path}/Helpers/splitroute';

String _quoted(String path) => RegExp(r'^[A-Za-z0-9_./-]+$').hasMatch(path) ? path : "'${path.replaceAll("'", r"'\''")}'";

/// What the app lets agents and the command line do, how to set them up, and what they are good for.
class ControlPage extends ConsumerWidget {
  const ControlPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final on = ref.pref(K.control);
    final failed = on && controlSupported ? ref.watch(controlServerProvider) : null;
    Future<void> set(PrefKey<bool> k, bool v) => ref.read(prefsProvider.notifier).set(k, v);
    const gap = SizedBox(height: 28);
    return SprPageScaffold(
      title: l.controlTitle,
      titleOnScroll: true,
      leading: const ToolBack(),
      children: [
        _Hero(
          on: on,
          failed: failed != null,
          onChanged: (v) => set(K.control, v),
          private: ref.pref(K.controlPrivate),
          onPrivate: (v) => set(K.controlPrivate, v),
        ),
        if (failed != null) ...[const SizedBox(height: 12), Text(l.controlFailed(failed), style: AppText.secondary.copyWith(color: c.danger))],
        gap,
        _Title(l.controlSetUp, l.controlSetUpHint),
        const _Install(),
        gap,
        _Title(l.controlTry, l.controlTryHint),
        _Grid([for (final (icon, tone, text) in [
          (LucideIcons.landmark, c.success, l.controlPrompt1),
          (LucideIcons.gauge, c.accent, l.controlPrompt2),
          (LucideIcons.ban, c.danger, l.controlPrompt3),
          (LucideIcons.stethoscope, c.violet, l.controlPrompt4),
        ]) _Prompt(icon, tone, text)]),
        gap,
        _Title(l.controlTerminal, l.controlTerminalHint),
        const _Terminal(),
        gap,
        _Title(l.controlSafety, l.controlSafetyHint),
        _Grid([
          _Point(LucideIcons.handshake, c.accent, l.controlAskTitle, l.controlAskText),
          _Point(LucideIcons.undo2, c.violet, l.controlUndoTitle, l.controlUndoText),
          _Point(LucideIcons.keyRound, c.success, l.controlSecretTitle, l.controlSecretText),
          _Point(LucideIcons.laptop, c.warning, l.controlLocalTitle, l.controlLocalText),
        ]),
      ],
    );
  }
}

/// What it is, an agent at work, and the switches. While the server runs the card has a green edge and says that it is ready.
class _Hero extends StatelessWidget {
  const _Hero({required this.on, required this.failed, required this.onChanged, required this.private, required this.onPrivate});

  /// The switch, and whether the server could not start with it on.
  final bool on, failed, private;
  final ValueChanged<bool> onChanged, onPrivate;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final still = MediaQuery.disableAnimationsOf(context);
    final ready = on && !failed;
    final tone = ready ? c.success : (failed ? c.danger : c.inkSecondary);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.controlHero, textAlign: TextAlign.center, style: AppText.title.copyWith(color: c.ink, fontSize: 26)),
          const SizedBox(height: 6),
          Text(l.controlHeroText, textAlign: TextAlign.center, style: AppText.body.copyWith(color: c.inkSecondary, height: 1.45)),
          const SizedBox(height: 22),
          SprPanel(
            radius: Radii.card,
            borderColor: ready ? c.success.withValues(alpha: .55) : null,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                child: Column(children: [
                  AnimatedSize(
                    duration: still ? Duration.zero : Motion.medium,
                    curve: Curves.easeOut,
                    alignment: Alignment.topCenter,
                    child: !on
                        ? const SizedBox(width: double.infinity)
                        : Padding(padding: const EdgeInsets.only(bottom: 16), child: SprStatusPill(text: failed ? l.controlStateFailed : l.controlStateOn, tone: tone, blink: ready && !still)),
                  ),
                  const _Chat(),
                ]),
              ),
              const SprHairline(),
              SprFormRow(
                icon: SprIconTile(icon: LucideIcons.bot, tone: tone, size: 34),
                title: l.controlSwitch,
                subtitle: ready ? l.controlSwitchOn : l.controlSwitchHint,
                fade: true,
                stack: false,
                onTap: () => onChanged(!on),
                trailing: IgnorePointer(child: SprSwitch(value: on, onChanged: onChanged, label: l.controlSwitch)),
              ),
              // Only means something while the server is on.
              AnimatedSize(
                duration: still ? Duration.zero : Motion.medium,
                curve: Curves.easeOut,
                alignment: Alignment.topCenter,
                child: !on
                    ? const SizedBox(width: double.infinity)
                    : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const SprHairline(indent: 16),
                        SprFormRow(
                          icon: SprIconTile(icon: private ? LucideIcons.eye : LucideIcons.eyeOff, tone: private ? c.warning : c.inkSecondary, size: 34),
                          title: l.controlPrivate,
                          subtitle: l.controlPrivateHint,
                          stack: false,
                          onTap: () => onPrivate(!private),
                          trailing: IgnorePointer(child: SprSwitch(value: private, onChanged: onPrivate, label: l.controlPrivate)),
                        ),
                      ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// A talk with an agent that plays again and again: what the person says, the action it runs, their yes, and what came of it.
class _Chat extends StatefulWidget {
  const _Chat();

  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> with SingleTickerProviderStateMixin {
  late final _play = AnimationController(vsync: this, duration: const Duration(seconds: 9));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _play
        ..stop()
        ..value = .9; // all of it, still
    } else if (!_play.isAnimating) {
      _play.repeat();
    }
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  /// A line that comes in when its turn is and goes with the others at the end. Its room is always there, so nothing under it moves.
  Widget _line(int turn, Widget child) => Padding(
    padding: EdgeInsets.only(top: turn == 0 ? 0 : 10),
    child: AnimatedBuilder(
      animation: _play,
      child: child,
      builder: (context, child) {
        final start = .02 + turn * .13;
        final come = Curves.easeOutCubic.transform(((_play.value - start) / .05).clamp(0, 1));
        final go = ((_play.value - .95) / .05).clamp(0.0, 1.0);
        return Opacity(opacity: come * (1 - go), child: Transform.translate(offset: Offset(0, 8 * (1 - come)), child: child));
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    Widget said(String text, {required bool person}) => Align(
      alignment: person ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(color: person ? c.accent.withValues(alpha: .14) : c.inset, borderRadius: BorderRadius.circular(Radii.panel)),
        child: Text(text, style: AppText.body.copyWith(color: c.ink, height: 1.4)),
      ),
    );
    Widget done(IconData icon, Color tone, String text, {bool code = false}) => Row(children: [
      SprIconTile(icon: icon, tone: tone, size: 26),
      const SizedBox(width: 10),
      Flexible(child: Text(text, textDirection: code ? TextDirection.ltr : null, style: (code ? AppText.mono(12, 500) : AppText.secondary).copyWith(color: c.inkSecondary, height: 1.4))),
    ]);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _line(0, said(l.controlPrompt1, person: true)),
          _line(1, done(LucideIcons.wrench, c.accent, 'add_rule bank.example → direct', code: true)),
          _line(2, done(LucideIcons.shieldCheck, c.success, l.controlChatAllowed)),
          _line(3, said(l.controlChatDone, person: false)),
        ]),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.title, this.hint);
  final String title, hint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: AppText.title.copyWith(fontSize: 18, color: context.c.ink)),
      const SizedBox(height: 4),
      Text(hint, style: AppText.body.copyWith(color: context.c.inkSecondary, height: 1.45)),
    ]),
  );
}

/// Two in a row where there is room, as high as each other.
class _Grid extends StatelessWidget {
  const _Grid(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= 520;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
        if (wide)
          for (var i = 0; i < children.length; i += 2)
            IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [Expanded(child: children[i]), Expanded(child: children[i + 1])]))
        else
          ...children,
      ]);
    },
  );
}

class _Badge extends StatelessWidget {
  const _Badge(this.icon, this.tone);
  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(color: tone.withValues(alpha: .14), borderRadius: BorderRadius.circular(11)),
    child: Icon(icon, size: 18, color: tone),
  );
}

class _Point extends StatelessWidget {
  const _Point(this.icon, this.tone, this.title, this.text);
  final IconData icon;
  final Color tone;
  final String title, text;

  @override
  Widget build(BuildContext context) => SprPanel(
    radius: Radii.card,
    padding: const EdgeInsets.all(16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Badge(icon, tone),
      const SizedBox(height: 12),
      Text(title, style: AppText.heading.copyWith(color: context.c.ink)),
      const SizedBox(height: 4),
      Text(text, style: AppText.secondary.copyWith(color: context.c.inkSecondary, height: 1.5)),
    ]),
  );
}

Future<void> _copy(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) showToast(context, AppL10n.of(context).copied);
}

/// Something to say to an agent; a click copies it.
class _Prompt extends StatelessWidget {
  const _Prompt(this.icon, this.tone, this.text);
  final IconData icon;
  final Color tone;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SprPressable(
      onTap: () => _copy(context, text),
      semanticLabel: '${AppL10n.of(context).copy}: $text',
      builder: (context, hover, pressed, focused) => focusRing(
        context,
        focused,
        SprPanel(
          radius: Radii.card,
          padding: const EdgeInsets.all(14),
          color: Color.alphaBlend(pressed ? c.control : (hover ? c.hover : Colors.transparent), c.surface),
          child: Row(children: [
            _Badge(icon, tone),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: AppText.body.copyWith(color: c.ink, height: 1.45))),
            const SizedBox(width: 8),
            Icon(LucideIcons.copy, size: 14, color: hover ? c.accent : c.inkSecondary),
          ]),
        ),
        radius: Radii.card,
      ),
    );
  }
}

/// Commands as a terminal has them, left to right in every language, with a button that copies them.
class _Code extends StatelessWidget {
  const _Code(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        decoration: BoxDecoration(color: c.inset, borderRadius: BorderRadius.circular(Radii.panel), border: Border.all(color: c.hairline)),
        child: Row(crossAxisAlignment: text.contains('\n') ? CrossAxisAlignment.start : CrossAxisAlignment.center, children: [
          Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: SelectableText(text, style: AppText.mono(12, 500).copyWith(color: c.ink, height: 1.5)))),
          const SizedBox(width: 6),
          SprRoundButton(icon: LucideIcons.copy, tooltip: AppL10n.of(context).copy, onPressed: () => _copy(context, text)),
        ]),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.number, this.text, {this.child});
  final int number;
  final String text;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.accent.withValues(alpha: .14), shape: BoxShape.circle),
          child: Text('$number', style: AppText.caption.copyWith(color: c.accent, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(padding: const EdgeInsets.only(top: 3), child: Text(text, style: AppText.body.copyWith(color: c.ink, height: 1.4))),
            if (child case final child?) ...[const SizedBox(height: 10), child],
          ]),
        ),
      ]),
    );
  }
}

/// How to connect an agent, by which one it is.
class _Install extends StatefulWidget {
  const _Install();

  @override
  State<_Install> createState() => _InstallState();
}

class _InstallState extends State<_Install> {
  var _agent = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final config = const JsonEncoder.withIndent('  ').convert({
      'mcpServers': {
        'splitroute': {'command': _program, 'args': ['mcp']},
      },
    });
    final names = [l.controlAgent1, l.controlAgent2, l.controlAgent3, l.controlAgentOther];
    return SprPanel(
      radius: Radii.card,
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SprSegmentTabs<int>(options: const [0, 1, 2, 3], selected: _agent, expand: true, label: (i) => names[i], onChanged: (i) => setState(() => _agent = i)),
        _Step(1, l.controlStepOn),
        _Step(
          2,
          switch (_agent) { 0 || 1 => l.controlStepRun, 2 => l.controlStepFile(l.controlAgent3File), _ => l.controlStepConfig },
          child: _Code(switch (_agent) { 0 => l.controlAgent1Command(_quoted(_program)), 1 => l.controlAgent2Command(_quoted(_program)), _ => config }),
        ),
        _Step(3, l.controlStepAsk),
      ]),
    );
  }
}

/// The command line: how to have it in every terminal, and what it can do.
class _Terminal extends StatelessWidget {
  const _Terminal();

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final examples = [
      ('splitroute connect', l.controlCmdConnect),
      ('splitroute sub add https://example.com/sub Work', l.controlCmdSub),
      ('splitroute rule add Bank direct bank.example', l.controlCmdRule),
      ('splitroute route youtube.com', l.controlCmdRoute),
      ('splitroute set theme dark', l.controlCmdSet),
      ('splitroute help', l.controlCmdHelp),
    ];
    return SprPanel(
      radius: Radii.card,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.controlPath, style: AppText.body.copyWith(color: c.ink, height: 1.4)),
            const SizedBox(height: 10),
            _Code('sudo mkdir -p /usr/local/bin && sudo ln -sf ${_quoted(_program)} /usr/local/bin/splitroute'),
          ]),
        ),
        for (final (command, what) in examples) ...[
          const SprHairline(),
          SprPressable(
            onTap: () => _copy(context, command),
            semanticLabel: '$what: $command',
            builder: (context, hover, pressed, focused) => Container(
              color: pressed ? c.control : (hover || focused ? c.hover : null),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(what, style: AppText.secondary.copyWith(color: c.inkSecondary)),
                const SizedBox(height: 4),
                Text(command, textDirection: TextDirection.ltr, textAlign: context.isRtl ? TextAlign.right : TextAlign.left, style: AppText.mono(12.5, 500).copyWith(color: c.ink)),
              ]),
            ),
          ),
        ],
      ]),
    );
  }
}
