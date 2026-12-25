import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../domain/hotkey.dart';
import '../../l10n/app_localizations.dart';
import '../../state/native_events.dart' show hotkeysProvider;
import '../../state/prefs.dart';

/// The system-wide shortcuts (macOS), none set at first: a press works in any app, while this one runs.
class HotkeysSection extends ConsumerWidget {
  const HotkeysSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final keys = Hotkey.parse(ref.pref(K.hotkeys));
    final refused = ref.watch(hotkeysProvider);
    String name(String a) => switch (a) { 'toggle' => l.hotkeyToggle, 'open' => l.trayOpen, _ => l.hotkeyNextProfile };

    Future<void> record(String action) async {
      final n = ref.read(hotkeysProvider.notifier);
      await n.register(paused: true);
      if (!context.mounted) return n.register();
      final r = await showAppDialog<_Recorded>(
        context,
        (_) => _Recorder(title: name(action), current: keys[action], taken: {for (final e in keys.entries) if (e.key != action) name(e.key): e.value}),
      );
      final next = {...keys};
      if (r != null) r.key == null ? next.remove(action) : next[action] = r.key!;
      await ref.read(prefsProvider.notifier).set(K.hotkeys, Hotkey.encode(next));
      // Registered again even when nothing changed: recording had put them aside.
      await n.register();
    }

    return SprSection(title: l.hotkeys, footer: l.hotkeysNote, children: [
      for (final a in hotkeyActions)
        SprFormRow(
          title: name(a),
          subtitle: refused.contains(a) ? l.hotkeyRefused : null,
          beside: true,
          trailing: SprButton(keys[a]?.label ?? l.hotkeySet, compact: true, onPressed: () => record(a)),
        ),
    ]);
  }
}

/// The answer of the recorder: a null [key] clears the shortcut.
typedef _Recorded = ({Hotkey? key});

class _Recorder extends StatefulWidget {
  const _Recorder({required this.title, required this.current, required this.taken});
  final String title;
  final Hotkey? current;

  /// The other actions' shortcuts, by the action's name.
  final Map<String, Hotkey> taken;
  @override
  State<_Recorder> createState() => _RecorderState();
}

class _RecorderState extends State<_Recorder> {
  late Hotkey? _key = widget.current;
  String? _error;

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.handled;
    final held = HardwareKeyboard.instance.logicalKeysPressed;
    // Esc closes the dialog, and Tab and Enter reach its buttons.
    if ({LogicalKeyboardKey.escape, LogicalKeyboardKey.tab, LogicalKeyboardKey.enter}.contains(e.logicalKey)) return KeyEventResult.ignored;
    if (e.logicalKey.synonyms.isNotEmpty) return KeyEventResult.handled; // a modifier alone: more is coming
    final l = AppL10n.of(context);
    final k = Hotkey.of(e.physicalKey, held);
    final other = k == null ? null : widget.taken.entries.where((x) => x.value.same(k)).firstOrNull?.key;
    setState(() {
      _error = k == null ? l.hotkeyNeedsModifier : (other == null ? null : l.hotkeyUsed(other));
      if (_error == null) _key = k;
    });
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return SprDialog(
      title: widget.title,
      width: 400,
      scrollable: false,
      actions: [
        if (widget.current != null) SprButton(l.remove, kind: SprButtonKind.danger, onPressed: () => Navigator.pop(context, (key: null))),
        const Spacer(),
        SprButton(l.cancel, onPressed: () => Navigator.pop(context)),
        SprButton(l.save, kind: SprButtonKind.solid, onPressed: _key == null ? null : () => Navigator.pop(context, (key: _key))),
      ],
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(_key?.label ?? '…', textDirection: TextDirection.ltr, style: AppText.title.copyWith(color: c.ink)),
          ),
          Text(_error ?? l.hotkeyPress, textAlign: TextAlign.center, style: AppText.secondary.copyWith(color: _error == null ? c.inkSecondary : c.danger)),
        ]),
      ),
    );
  }
}
