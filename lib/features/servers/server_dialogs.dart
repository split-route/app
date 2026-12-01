import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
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
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;

import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../../state/services.dart' show apiProvider, repoProvider, secretsProvider, syncProvider;
import '../../store/database.dart' as db show Server;
import '../../store/database.dart' show ServersCompanion, SubscriptionsCompanion;
import '../../domain/snapshot_builder.dart' show overrideRemote;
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
        _Tab.file => _fileText != null,
        _Tab.manual => _address.text.trim().isNotEmpty,
      };

  String? _error;
  bool _busy = false;
  String? _fileName;
  String? _fileText;

  /// Reads a picked or dropped file: text only, and no more than a subscription's size.
  Future<void> _load(String path) async {
    final name = path.split(RegExp(r'[\\/]')).last;
    try {
      final f = File(path);
      if (await f.length() > 8 << 20) throw const StoreError('The file is larger than 8 MB.');
      final text = utf8.decode(await f.readAsBytes(), allowMalformed: true);
      if (!mounted) return;
      setState(() {
        _fileName = name;
        _fileText = text;
        _error = null;
      });
    } on StoreError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on FileSystemException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _choose() async {
    final r = await FilePicker.pickFiles(type: FileType.any);
    final path = r.firstOrNull?.path;
    if (path != null) await _load(path);
  }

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
          final text = _fileText!;
          final base = _fileName!.replaceFirst(RegExp(r'\.[^.]*$'), '');
          // An OpenVPN profile has its own steps; everything else (share links, a WireGuard file, sing-box JSON) is read like pasted text.
          if (_fileName!.toLowerCase().endsWith('.ovpn')) {
            await n.addOpenVpn(base, text);
          } else {
            final r = await n.addFromText(text);
            if (r.added == 0) throw StoreError(r.skipped.isEmpty ? 'No server found in the file.' : r.skipped.join('\n'));
          }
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
                _Tab.file => _DropZone(label: _fileName ?? l.dropFile, button: l.chooseFile, onChoose: _choose, onDrop: _load, picked: _fileName != null),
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

class _DropZone extends StatefulWidget {
  const _DropZone({required this.label, required this.button, required this.onChoose, required this.onDrop, this.picked = false});
  final String label, button;
  final VoidCallback onChoose;
  final void Function(String path) onDrop;
  final bool picked;

  @override
  State<_DropZone> createState() => _DropZoneState();
}

class _DropZoneState extends State<_DropZone> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return DropTarget(
      onDragEntered: (_) => setState(() => _over = true),
      onDragExited: (_) => setState(() => _over = false),
      onDragDone: (d) {
        setState(() => _over = false);
        if (d.files.isNotEmpty) widget.onDrop(d.files.first.path);
      },
      child: CustomPaint(
        foregroundPainter: _DashedBorder((_over ? c.accent : c.inkSecondary).withValues(alpha: _over ? 0.9 : 0.5)),
        child: Container(
          height: 170,
          width: double.infinity,
          decoration: BoxDecoration(color: _over ? c.accent.withValues(alpha: 0.08) : c.inset, borderRadius: BorderRadius.circular(12)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(widget.picked ? LucideIcons.fileCheck : LucideIcons.fileUp, size: 28, color: widget.picked ? c.success : c.inkSecondary),
            const SizedBox(height: 10),
            Text(widget.label, style: Type.body.copyWith(color: widget.picked ? c.ink : c.inkSecondary)),
            const SizedBox(height: 12),
            AppButton(widget.button, compact: true, onPressed: widget.onChoose),
          ]),
        ),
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
  final _options = TextEditingController();
  final _override = TextEditingController();
  db.Server? _row;
  String? _via;
  bool _testing = false;
  bool _saving = false;
  String? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    ref.read(repoProvider).servers().then((rows) {
      final r = rows.where((x) => x.id == widget.server.id).firstOrNull;
      if (r == null || !mounted) return;
      setState(() {
        _row = r;
        _via = r.via;
        _override.text = r.serverOverride;
        _options.text = r.protocol == 'openvpn' ? '' : _pretty(r.options);
      });
    });
  }

  String _pretty(String json) {
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(json));
    } catch (_) {
      return json;
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _options, _override]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _test() async {
    final p = ref.read(prefsProvider);
    setState(() {
      _testing = true;
      _result = null;
    });
    String text;
    try {
      final method = p.get(K.testMethod);
      final r = await ref.read(apiProvider).test([widget.server.id], method: method == 'connect' ? '' : method, url: p.get(K.testUrl), timeoutMs: p.get(K.testTimeout) * 1000);
      final t = r.results[widget.server.id];
      text = t != null && t.error.isEmpty && t.ms > 0 ? '${t.ms} ms' : (t?.error.isNotEmpty ?? false ? t!.error : 'Timeout');
    } on GrpcError catch (e) {
      text = e.message ?? 'The service could not test it.';
    }
    if (mounted) {
      setState(() {
        _testing = false;
        _result = text;
      });
    }
  }

  /// Checks options the way an import does: as the one outbound of a sing-box configuration, through the core's importer, which
  /// applies every refusal. Returns the canonical options.
  Future<String> _validated(db.Server r) async {
    final raw = jsonDecode(_options.text) as Map<String, dynamic>;
    final key = const {'wireguard', 'openconnect'}.contains(r.protocol) ? 'endpoints' : 'outbounds';
    final nodes = await ref.read(apiProvider).parseLinks(jsonEncode({key: [{...raw, 'tag': r.name}]}));
    if (nodes.nodes.isEmpty) throw StoreError(nodes.skipped.isEmpty ? 'These options are not valid.' : nodes.skipped.map((x) => x.reason).join('\n'));
    return utf8.decode(nodes.nodes.first.options);
  }

  Future<void> _save() async {
    final r = _row;
    if (r == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(repoProvider);
      var changed = false;
      if (_name.text.trim().isNotEmpty && _name.text.trim() != r.name) await repo.renameServer(r.id, _name.text);
      if (r.protocol == 'openvpn') {
        final o = _override.text.trim();
        if (o != r.serverOverride) {
          if (o.isNotEmpty) overrideRemote(r.options, o);
          await repo.updateServer(r.id, ServersCompanion(serverOverride: Value(o), country: const Value(''), countryAt: const Value(null)));
          changed = true;
        }
      } else if (_pretty(r.options) != _options.text.trim()) {
        final canonical = await _validated(r);
        await repo.updateServer(r.id, ServersCompanion(options: Value(canonical), country: const Value(''), countryAt: const Value(null)));
        changed = true;
      }
      if (_via != r.via) {
        await repo.updateServer(r.id, ServersCompanion(via: Value(_via)));
        changed = true;
      }
      // A server that failed on its old options is tried again with the new ones.
      if (changed) ref.read(syncProvider.notifier).sync.retry([r.id]);
      if (mounted) Navigator.pop(context);
    } on StoreError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on FormatException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on GrpcError catch (e) {
      if (mounted) setState(() => _error = e.message ?? 'The service refused it.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final s = widget.server;
    final r = _row;
    final others = ref.watch(serversProvider).servers.where((x) => x.id != s.id).toList();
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
          if (why == null) {
            Navigator.pop(context);
          } else {
            setState(() => _error = why);
          }
        }),
        const Spacer(),
        AppButton(l.cancel, onPressed: () => Navigator.pop(context)),
        AppButton(l.save, kind: ButtonKind.solid, busy: _saving, onPressed: r == null ? null : _save),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Labeled(l.name, AppField(controller: _name)),
        if (r != null && r.protocol == 'openvpn')
          Labeled(l.serverOverride, AppField(controller: _override, mono: true, hint: 'vpn.example.com:443'))
        else if (r != null)
          Labeled(l.serverOptions, AppField(controller: _options, mono: true, minLines: 8, maxLines: 14)),
        if (r != null && r.protocol != 'openvpn' && const {'vless', 'vmess', 'trojan', 'shadowsocks'}.contains(r.protocol))
          Labeled(
            l.connectThrough,
            SelectMenu<String?>(
              options: [null, ...others.map((x) => x.id)],
              selected: _via,
              label: (id) => id == null ? l.connectDirect : others.firstWhere((x) => x.id == id).name,
              onChanged: (v) => setState(() => _via = v),
              width: 240,
            ),
          ),
        Row(children: [
          AppButton(l.test, icon: LucideIcons.activity, busy: _testing, compact: true, onPressed: _test),
          const SizedBox(width: 12),
          if (_result != null) Chip2(_result!, mono: true, tone: c.success),
        ]),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: Type.secondary.copyWith(color: c.danger))),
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
