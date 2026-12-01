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
import 'package:grpc/grpc.dart' show GrpcError;

import '../../domain/manual_server.dart';
import 'dart:async';

import 'package:drift/drift.dart' show Value;

import '../../state/app_state.dart';
import '../../state/services.dart' show repoProvider, secretsProvider;
import '../../store/database.dart' show SubscriptionsCompanion;
import '../../store/repository.dart' show StoreError;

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

  String? _error;
  bool _busy = false;

  Future<void> _add() async {
    final n = ref.read(serversProvider.notifier);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      switch (_tab) {
        case _Tab.manual:
          final r = await n.addFromText(manualOutbound(_type, _name.text.trim(), _address.text.trim(), int.tryParse(_port.text) ?? 443, _secret.text));
          if (r.added == 0) throw StoreError(r.skipped.isEmpty ? 'Nothing was added.' : r.skipped.join('\n'));
        case _Tab.paste:
          final r = await n.addFromText(_paste.text);
          if (r.added == 0) throw StoreError(r.skipped.isEmpty ? 'No server found in the text.' : r.skipped.join('\n'));
        case _Tab.subscription:
          final sub = await n.addSubscription(
            _subName.text,
            _subUrl.text,
            userAgent: _ua.text.trim(),
            max: int.tryParse(_max.text) ?? 0,
            include: _include.text.trim(),
            exclude: _exclude.text.trim(),
          );
          if (sub == null) throw StoreError(ref.read(serversProvider).message ?? 'The subscription could not be added.');
        case _Tab.file:
          return;
      }
      if (mounted) Navigator.pop(context);
    } on StoreError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on GrpcError catch (e) {
      if (mounted) setState(() => _error = e.message ?? 'The service refused it.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
        AppButton(l.add, kind: ButtonKind.solid, onPressed: _canAdd && !_busy ? _add : null),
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
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: Type.secondary.copyWith(color: c.danger)),
        ],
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
          final why = await ref.read(serversProvider.notifier).remove(s.id);
          if (!context.mounted) return;
          if (why == null) Navigator.pop(context);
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

class _SubscriptionDialog extends ConsumerStatefulWidget {
  const _SubscriptionDialog({required this.sub});
  final Subscription sub;
  @override
  ConsumerState<_SubscriptionDialog> createState() => _SubscriptionDialogState();
}

class _SubscriptionDialogState extends ConsumerState<_SubscriptionDialog> {
  late final _name = TextEditingController(text: widget.sub.name);
  late final _url = TextEditingController(text: ref.read(secretsProvider).subscriptionUrl(widget.sub.id) ?? '');
  final _ua = TextEditingController();
  final _max = TextEditingController();
  final _include = TextEditingController();
  final _exclude = TextEditingController();
  bool _show = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    ref.read(repoProvider).subscriptions().then((rows) {
      final r = rows.where((s) => s.id == widget.sub.id).firstOrNull;
      if (r == null || !mounted) return;
      _ua.text = r.userAgent;
      _max.text = r.maxServers == 0 ? '' : '${r.maxServers}';
      _include.text = r.includeFilter;
      _exclude.text = r.excludeFilter;
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _url, _ua, _max, _include, _exclude]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final url = Uri.tryParse(_url.text.trim());
    if (url == null || url.scheme != 'https' || url.host.isEmpty) {
      setState(() => _error = 'A subscription address must be an https address.');
      return;
    }
    final repo = ref.read(repoProvider);
    await repo.updateSubscription(
      widget.sub.id,
      SubscriptionsCompanion(
        name: Value(_name.text.trim().isEmpty ? widget.sub.name : _name.text.trim()),
        userAgent: Value(_ua.text.trim()),
        maxServers: Value(int.tryParse(_max.text) ?? 0),
        includeFilter: Value(_include.text.trim()),
        excludeFilter: Value(_exclude.text.trim()),
      ),
    );
    await ref.read(secretsProvider).saveSubscriptionUrl(widget.sub.id, _url.text.trim());
    if (!mounted) return;
    Navigator.pop(context);
    // The options change what the update keeps, so saving downloads it again.
    unawaited(ref.read(serversProvider.notifier).updateSubscription(widget.sub.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return AppDialog(
      title: widget.sub.name,
      subtitle: l.subscriptionInfo,
      actions: [
        AppButton(l.remove, kind: ButtonKind.danger, onPressed: () async {
          final r = await showConfirm(context, title: l.removeServerTitle, message: l.removeServerMsg, confirmLabel: l.remove, destructive: true);
          if (!r.ok || !context.mounted) return;
          final why = await ref.read(serversProvider.notifier).removeSubscription(widget.sub.id);
          if (!context.mounted) return;
          if (why == null) {
            Navigator.pop(context);
          } else {
            setState(() => _error = why);
          }
        }),
        const Spacer(),
        AppButton(l.cancel, onPressed: () => Navigator.pop(context)),
        AppButton(l.save, kind: ButtonKind.solid, onPressed: _save),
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
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(_error!, style: Type.secondary.copyWith(color: c.danger))),
      ]),
    );
  }
}
