import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';

const _protocols = ['VLESS', 'VMess', 'Trojan', 'Shadowsocks', 'Hysteria2', 'TUIC', 'WireGuard', 'SOCKS', 'HTTP', 'SSH'];

Future<void> showAddServers(BuildContext context) => showAppDialog<void>(context, (_) => const _AddServersDialog());
Future<void> showEditServer(BuildContext context, Server s) => showAppDialog<void>(context, (_) => _EditServerDialog(server: s));
Future<void> showSubscriptionDialog(BuildContext context, Subscription s) => showAppDialog<void>(context, (_) => _SubscriptionDialog(sub: s));

/// A caption over a field.
class Labeled extends StatelessWidget {
  const Labeled(this.label, this.child, {super.key});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(label, style: Type.secondary.copyWith(color: context.c.inkSecondary, fontWeight: FontWeight.w600))),
          child,
        ]),
      );
}

enum _Tab { paste, subscription, file, manual }

class _AddServersDialog extends ConsumerStatefulWidget {
  const _AddServersDialog();
  @override
  ConsumerState<_AddServersDialog> createState() => _AddServersDialogState();
}

class _AddServersDialogState extends ConsumerState<_AddServersDialog> {
  _Tab _tab = _Tab.paste;
  final _paste = TextEditingController();
  final _subName = TextEditingController();
  final _subUrl = TextEditingController();
  final _ua = TextEditingController();
  final _max = TextEditingController();
  final _include = TextEditingController();
  final _exclude = TextEditingController();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _port = TextEditingController(text: '443');
  final _secret = TextEditingController();
  String _type = 'VLESS';
  bool _advanced = false;

  @override
  void dispose() {
    for (final c in [_paste, _subName, _subUrl, _ua, _max, _include, _exclude, _name, _address, _port, _secret]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _canAdd => switch (_tab) {
        _Tab.paste => _paste.text.trim().isNotEmpty,
        _Tab.subscription => _subUrl.text.trim().startsWith('https://'),
        _Tab.file => false,
        _Tab.manual => _address.text.trim().isNotEmpty,
      };

  void _add() {
    final n = ref.read(serversProvider.notifier);
    final id = 'n${DateTime.now().microsecondsSinceEpoch}';
    switch (_tab) {
      case _Tab.manual:
        n.add(Server(id: id, name: _name.text.trim().isEmpty ? _address.text.trim() : _name.text.trim(), protocol: _type, flag: '🌐'));
      case _Tab.paste:
        n.add(Server(id: id, name: 'Imported server', protocol: 'VLESS', flag: '🌐'));
      default:
        break;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    String tabLabel(_Tab t) => switch (t) { _Tab.paste => l.tabPaste, _Tab.subscription => l.tabSubscription, _Tab.file => l.tabImportFile, _Tab.manual => l.tabManual };
    return AppDialog(
      title: l.addServers,
      width: 560,
      actions: [
        AppButton(l.cancel, onPressed: () => Navigator.pop(context)),
        AppButton(l.add, kind: ButtonKind.solid, onPressed: _canAdd ? _add : null),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SegmentTabs<_Tab>(options: _Tab.values, selected: _tab, label: tabLabel, onChanged: (t) => setState(() => _tab = t), expand: true),
        const SizedBox(height: 18),
        AnimatedSize(
          duration: kMed,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: kFast,
            child: KeyedSubtree(
              key: ValueKey(_tab),
              child: switch (_tab) {
                _Tab.paste => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    AppField(controller: _paste, hint: l.pasteHint, mono: true, minLines: 7, maxLines: 7, onChanged: (_) => setState(() {})),
                    const SizedBox(height: 10),
                    Row(children: [
                      AppButton(l.tabPaste, icon: LucideIcons.clipboard, compact: true, onPressed: () async {
                        final d = await Clipboard.getData(Clipboard.kTextPlain);
                        if (d?.text != null) setState(() => _paste.text = d!.text!);
                      }),
                      const SizedBox(width: 8),
                      AppButton(l.scanQr, icon: LucideIcons.qrCode, compact: true, onPressed: () {}),
                    ]),
                  ]),
                _Tab.subscription => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Labeled(l.subscriptionName, AppField(controller: _subName)),
                    Labeled(l.subscriptionUrl, AppField(controller: _subUrl, hint: 'https://', mono: true, onChanged: (_) => setState(() {}))),
                    Pressable(
                      onTap: () => setState(() => _advanced = !_advanced),
                      builder: (_, _, _, _) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(children: [
                          AnimatedRotation(turns: _advanced ? 0.25 : 0, duration: kFast, child: Icon(LucideIcons.chevronRight, size: 14, color: c.inkSecondary)),
                          const SizedBox(width: 6),
                          Text(l.advancedOptions, style: Type.bodyStrong.copyWith(color: c.inkSecondary)),
                        ]),
                      ),
                    ),
                    if (_advanced) ...[
                      Labeled(l.userAgent, AppField(controller: _ua, hint: 'Splitroute')),
                      Labeled(l.maxServers, AppField(controller: _max, hint: '∞', inputFormatters: [FilteringTextInputFormatter.digitsOnly])),
                      Labeled(l.includeFilter, AppField(controller: _include, mono: true, hint: '^(DE|NL)')),
                      Labeled(l.excludeFilter, AppField(controller: _exclude, mono: true, hint: 'test|expired')),
                    ],
                  ]),
                _Tab.file => _DropZone(label: l.dropFile, button: l.chooseFile),
                _Tab.manual => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Labeled(l.name, AppField(controller: _name)),
                    Labeled(
                      l.serverType,
                      SelectMenu<String>(options: _protocols, selected: _type, label: (v) => v, onChanged: (v) => setState(() => _type = v), width: 200),
                    ),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(flex: 3, child: Labeled(l.serverAddress, AppField(controller: _address, mono: true, onChanged: (_) => setState(() {})))),
                      const SizedBox(width: 12),
                      Expanded(child: Labeled(l.serverPort, AppField(controller: _port, mono: true, inputFormatters: [FilteringTextInputFormatter.digitsOnly]))),
                    ]),
                    Labeled(l.serverSecret, AppField(controller: _secret, mono: true, obscure: true)),
                  ]),
              },
            ),
          ),
        ),
      ]),
    );
  }
}

class _DropZone extends StatelessWidget {
  const _DropZone({required this.label, required this.button});
  final String label, button;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return CustomPaint(
      foregroundPainter: _DashedBorder(c.inkSecondary.withValues(alpha: 0.5)),
      child: Container(
        height: 170,
        width: double.infinity,
        decoration: BoxDecoration(color: c.inset, borderRadius: BorderRadius.circular(12)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(LucideIcons.fileUp, size: 28, color: c.inkSecondary),
          const SizedBox(height: 10),
          Text(label, style: Type.body.copyWith(color: c.inkSecondary)),
          const SizedBox(height: 12),
          AppButton(button, compact: true, onPressed: () {}),
        ]),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, (d + 5).clamp(0, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

class _EditServerDialog extends ConsumerStatefulWidget {
  const _EditServerDialog({required this.server});
  final Server server;
  @override
  ConsumerState<_EditServerDialog> createState() => _EditServerDialogState();
}

class _EditServerDialogState extends ConsumerState<_EditServerDialog> {
  late final _name = TextEditingController(text: widget.server.name);
  final _address = TextEditingController(text: 'edge.example.net');
  final _port = TextEditingController(text: '443');
  final _secret = TextEditingController(text: '3f1c9a52-7d0e-4b18-9a63-0c2f77b1e4aa');
  bool _show = false;
  bool _testing = false;
  String? _result;

  @override
  void dispose() {
    for (final c in [_name, _address, _port, _secret]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _test() async {
    setState(() {
      _testing = true;
      _result = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) {
      setState(() {
        _testing = false;
        _result = '${80 + (widget.server.name.length * 13) % 200} ms';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final s = widget.server;
    return AppDialog(
      title: s.name,
      subtitle: s.protocol,
      leading: Text(s.flag, style: const TextStyle(fontSize: 26)),
      width: 520,
      actions: [
        AppButton(l.remove, kind: ButtonKind.danger, onPressed: () async {
          final r = await showConfirm(context, title: l.removeServerTitle, message: l.removeServerMsg, confirmLabel: l.remove, destructive: true);
          if (!r.ok || !context.mounted) return;
          ref.read(serversProvider.notifier).remove(s.id);
          Navigator.pop(context);
        }),
        const Spacer(),
        AppButton(l.cancel, onPressed: () => Navigator.pop(context)),
        AppButton(l.save, kind: ButtonKind.solid, onPressed: () => Navigator.pop(context)),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Labeled(l.name, AppField(controller: _name)),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 3, child: Labeled(l.serverAddress, AppField(controller: _address, mono: true))),
          const SizedBox(width: 12),
          Expanded(child: Labeled(l.serverPort, AppField(controller: _port, mono: true))),
        ]),
        Labeled(
          l.serverSecret,
          AppField(
            controller: _secret,
            mono: true,
            obscure: !_show,
            suffix: IconButton(onPressed: () => setState(() => _show = !_show), icon: Icon(_show ? LucideIcons.eyeOff : LucideIcons.eye, size: 16, color: c.inkSecondary)),
          ),
        ),
        Row(children: [
          AppButton(l.test, icon: LucideIcons.activity, busy: _testing, compact: true, onPressed: _test),
          const SizedBox(width: 12),
          if (_result != null) Chip2(_result!, mono: true, tone: c.success),
        ]),
      ]),
    );
  }
}

class _SubscriptionDialog extends StatefulWidget {
  const _SubscriptionDialog({required this.sub});
  final Subscription sub;
  @override
  State<_SubscriptionDialog> createState() => _SubscriptionDialogState();
}

class _SubscriptionDialogState extends State<_SubscriptionDialog> {
  late final _name = TextEditingController(text: widget.sub.name);
  final _url = TextEditingController(text: 'https://sub.example.net/api/v1/6f3a9c1e22b7');
  final _ua = TextEditingController();
  final _max = TextEditingController();
  final _include = TextEditingController();
  final _exclude = TextEditingController();
  bool _show = false;

  @override
  void dispose() {
    for (final c in [_name, _url, _ua, _max, _include, _exclude]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return AppDialog(
      title: widget.sub.name,
      subtitle: l.subscriptionInfo,
      actions: [
        AppButton(l.cancel, onPressed: () => Navigator.pop(context)),
        AppButton(l.save, kind: ButtonKind.solid, onPressed: () => Navigator.pop(context)),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Labeled(l.name, AppField(controller: _name)),
        Labeled(
          l.subscriptionUrl,
          AppField(
            controller: _url,
            mono: true,
            obscure: !_show,
            suffix: IconButton(onPressed: () => setState(() => _show = !_show), icon: Icon(_show ? LucideIcons.eyeOff : LucideIcons.eye, size: 16, color: c.inkSecondary)),
          ),
        ),
        Labeled(l.userAgent, AppField(controller: _ua, hint: 'Splitroute')),
        Labeled(l.maxServers, AppField(controller: _max, hint: '∞', inputFormatters: [FilteringTextInputFormatter.digitsOnly])),
        Labeled(l.includeFilter, AppField(controller: _include, mono: true)),
        Labeled(l.excludeFilter, AppField(controller: _exclude, mono: true)),
      ]),
    );
  }
}
