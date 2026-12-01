import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../domain/describe.dart';
import '../../domain/server_form.dart' as form;
import '../../domain/snapshot_builder.dart' show overrideRemote;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../../state/services.dart';
import '../../store/database.dart' as db;
import '../../store/repository.dart' show StoreError;
import 'server_dialogs.dart' show Labeled;
import 'sign_in.dart';

/// Edits a server: its name, its type, and every setting the engine has for it, in the macOS app's tabs (Connection, Transport,
/// Security) and as the JSON itself. What the form doesn't show is kept as it was. Saving checks the options through the core's
/// own importer, which applies every refusal (a key that reads a file, a detour).
Future<void> showEditServer(BuildContext context, Server s) => showAppDialog<void>(context, (_) => _ServerEditor(server: s));

class _ServerEditor extends ConsumerStatefulWidget {
  const _ServerEditor({required this.server});
  final Server server;
  @override
  ConsumerState<_ServerEditor> createState() => _ServerEditorState();
}

class _ServerEditorState extends ConsumerState<_ServerEditor> {
  late final _name = TextEditingController(text: widget.server.name);
  final _override = TextEditingController();
  final _json = TextEditingController();
  final _fieldCtl = <String, TextEditingController>{};
  db.Server? _row;
  String _kind = '';
  form.Options _opts = {};
  String _original = '';
  String? _via;
  form.Tab _tab = form.Tab.connection;
  final _open = <String>{}; // sections whose Advanced is open
  final _shown = <String>{}; // secrets that are shown
  bool _testing = false, _saving = false;
  String? _result, _error;

  bool get _openvpn => _kind == 'openvpn';

  @override
  void initState() {
    super.initState();
    ref.read(repoProvider).servers().then((rows) {
      final r = rows.where((x) => x.id == widget.server.id).firstOrNull;
      if (r == null || !mounted) return;
      setState(() {
        _row = r;
        _kind = r.protocol;
        _via = r.via;
        _override.text = r.serverOverride;
        if (!_openvpn) {
          try {
            _opts = Map<String, dynamic>.from(jsonDecode(r.options) as Map);
          } catch (_) {
            _opts = {'type': _kind};
          }
          _original = form.prettyJson(_opts);
        }
      });
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _override, _json, ..._fieldCtl.values]) {
      c.dispose();
    }
    super.dispose();
  }

  // ───────────── actions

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

  bool _readJson() {
    try {
      final j = jsonDecode(_json.text);
      if (j is! Map) throw const FormatException('The options must be a JSON object.');
      _opts = Map<String, dynamic>.from(j);
      _kind = (_opts['type'] as String?) ?? _kind;
      return true;
    } on FormatException catch (e) {
      setState(() => _error = 'JSON: ${e.message}');
      return false;
    }
  }

  void _goTab(form.Tab t) {
    if (_tab == form.Tab.json && t != form.Tab.json && !_readJson()) return;
    if (t == form.Tab.json) _json.text = form.prettyJson(_opts);
    setState(() {
      _tab = t;
      _error = null;
    });
  }

  Future<void> _save() async {
    final r = _row;
    if (r == null) return;
    if (_tab == form.Tab.json && !_readJson()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(repoProvider);
      var changed = false;
      if (_name.text.trim().isNotEmpty && _name.text.trim() != r.name) await repo.renameServer(r.id, _name.text);
      if (_openvpn) {
        final o = _override.text.trim();
        if (o != r.serverOverride) {
          if (o.isNotEmpty) overrideRemote(r.options, o);
          await repo.updateServer(r.id, db.ServersCompanion(serverOverride: Value(o), country: const Value(''), countryAt: const Value(null)));
          changed = true;
        }
      } else if (form.prettyJson(_opts) != _original || _kind != r.protocol) {
        final why = form.problem(_kind, _opts);
        if (why != null) throw StoreError(why);
        final nodes = await ref.read(apiProvider).parseLinks(form.wrapped(form.normalized(_opts)));
        if (nodes.nodes.isEmpty) throw StoreError(nodes.skipped.isEmpty ? 'These options are not valid.' : nodes.skipped.map((x) => x.reason).join('\n'));
        await repo.updateServer(r.id, db.ServersCompanion(protocol: Value(nodes.nodes.first.protocol), options: Value(utf8.decode(nodes.nodes.first.options)), country: const Value(''), countryAt: const Value(null)));
        changed = true;
      }
      if (_via != r.via) {
        await repo.updateServer(r.id, db.ServersCompanion(via: Value(_via)));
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

  void _changeKind(String k) {
    setState(() {
      _opts = form.converted(_opts, k);
      _kind = k;
      _fieldCtl.clear();
      if (!form.sections(k).any((s) => s.tab == _tab)) _tab = form.Tab.connection;
    });
  }

  // ───────────── fields

  TextEditingController _ctl(String key, String text) {
    final c = _fieldCtl.putIfAbsent(key, () => TextEditingController(text: text));
    // Another field changed this key (a conversion, the JSON tab): the box follows, unless the person is typing in it.
    if (c.text != text && !_focused.contains(key)) c.text = text;
    return c;
  }

  final _focused = <String>{};

  Widget _fieldRow(AppL10n l, form.Field f, String id) {
    final c = context.c;
    final label = Text(f.title, style: Type.body.copyWith(color: c.ink));
    final hint = f.hint == null ? null : Padding(padding: const EdgeInsets.only(top: 2), child: Text(f.hint!, style: Type.caption.copyWith(color: c.inkSecondary)));
    Widget control;
    switch (f.kind) {
      case form.Kind.toggle:
        control = AppSwitch(value: form.boolean(_opts, f.path), label: f.title, onChanged: (v) => setState(() => form.setBool(_opts, f.path, v)));
      case form.Kind.choice:
        final choices = form.choicesOf(f, _opts);
        final cur = form.current(f, _opts);
        control = SelectMenu<String>(
          options: [for (final x in choices) x.value],
          selected: choices.any((x) => x.value == cur) ? cur : (choices.isEmpty ? '' : choices.first.value),
          label: (v) => choices.firstWhere((x) => x.value == v, orElse: () => form.Choice(v, v)).label,
          onChanged: (v) => setState(() => form.choose(f, v, _opts)),
          width: 220,
        );
      case form.Kind.segmented:
        final choices = form.choicesOf(f, _opts);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            label,
            const SizedBox(height: 8),
            SegmentTabs<String>(
              options: [for (final x in choices) x.value],
              selected: form.current(f, _opts),
              label: (v) => choices.firstWhere((x) => x.value == v, orElse: () => form.Choice(v, v)).label,
              onChanged: (v) => setState(() => form.choose(f, v, _opts)),
            ),
            ?hint,
          ]),
        );
      case form.Kind.chips:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            label,
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final v in form.chipValues(f, _opts))
                Pressable(
                  onTap: () => setState(() => form.toggleChip(_opts, f.path, v)),
                  builder: (_, hover, _, _) {
                    final on = form.listOf(_opts, f.path).contains(v);
                    return AnimatedContainer(
                      duration: kFast,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: on ? c.accent.withValues(alpha: 0.16) : (hover ? c.hover : c.control), borderRadius: BorderRadius.circular(14)),
                      child: Text(v, style: Type.mono(12, 600).copyWith(color: on ? c.accent : c.inkSecondary)),
                    );
                  },
                ),
            ]),
          ]),
        );
      case form.Kind.stepper:
        final v = form.value(_opts, f.path);
        control = Row(mainAxisSize: MainAxisSize.min, children: [
          RoundButton(icon: LucideIcons.minus, size: 28, tooltip: '−', onPressed: () => setState(() => form.stepBy(_opts, f, -1))),
          SizedBox(width: 64, child: Center(child: Text(v is int ? '$v' : '—', style: Type.mono(13, 600).copyWith(color: c.ink)))),
          RoundButton(icon: LucideIcons.plus, size: 28, tooltip: '+', onPressed: () => setState(() => form.stepBy(_opts, f, 1))),
        ]);
      case form.Kind.pem:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            label,
            const SizedBox(height: 6),
            _textField(id, f, form.pemText(_opts, f.path), (t) => form.setPem(_opts, f.path, t), lines: 4),
            ?hint,
          ]),
        );
      default:
        final text = switch (f.kind) {
          form.Kind.list => form.listText(_opts, f.path),
          _ => form.string(_opts, f.path),
        };
        void write(String t) => switch (f.kind) {
              form.Kind.int => form.setInt(_opts, f.path, t),
              form.Kind.list => form.setList(_opts, f.path, t, ints: f.ints),
              _ => form.setString(_opts, f.path, t),
            };
        control = SizedBox(
          width: 250,
          child: _textField(id, f, text, write, secret: f.kind == form.Kind.secret, digits: f.kind == form.Kind.int),
        );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [label, ?hint])),
        const SizedBox(width: 12),
        control,
      ]),
    );
  }

  Widget _textField(String id, form.Field f, String text, void Function(String) write, {bool secret = false, bool digits = false, int lines = 1}) {
    final c = context.c;
    final ctl = _ctl(id, text);
    return Focus(
      onFocusChange: (has) => has ? _focused.add(id) : _focused.remove(id),
      child: AppField(
        controller: ctl,
        mono: true,
        hint: f.placeholder,
        obscure: secret && !_shown.contains(id),
        minLines: lines,
        maxLines: lines == 1 ? 1 : lines + 2,
        suffix: secret
            ? IconButton(
                onPressed: () => setState(() => _shown.contains(id) ? _shown.remove(id) : _shown.add(id)),
                icon: Icon(_shown.contains(id) ? LucideIcons.eyeOff : LucideIcons.eye, size: 16, color: c.inkSecondary),
              )
            : null,
        onChanged: (t) => setState(() => write(t)),
      ),
    );
  }

  Widget _section(AppL10n l, form.Section s, int index) {
    final c = context.c;
    final fields = [for (final f in s.fields) if (f.visible(_opts)) f];
    if (fields.isEmpty) return const SizedBox.shrink();
    final main = fields.where((f) => !f.advanced).toList(), adv = fields.where((f) => f.advanced).toList();
    final key = '${s.title}$index';
    // A WireGuard peer or the multiplex card of a server that has none yet starts folded: its Advanced is the whole card.
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Panel(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 4, bottom: 2), child: Text(s.title, style: Type.secondary.copyWith(color: c.inkSecondary, fontWeight: FontWeight.w600))),
            for (final f in main) _fieldRow(l, f, '$key/${f.path.join('.')}/${f.title}'),
            if (adv.isNotEmpty) ...[
              Pressable(
                onTap: () => setState(() => _open.contains(key) ? _open.remove(key) : _open.add(key)),
                builder: (_, _, _, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    AnimatedRotation(turns: _open.contains(key) ? 0.25 : 0, duration: kFast, child: Icon(LucideIcons.chevronRight, size: 14, color: c.inkSecondary)),
                    const SizedBox(width: 6),
                    Text(l.advancedOptions, style: Type.bodyStrong.copyWith(color: c.inkSecondary)),
                  ]),
                ),
              ),
              if (_open.contains(key)) for (final f in adv) _fieldRow(l, f, '$key/${f.path.join('.')}/${f.title}'),
            ],
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final s = widget.server;
    final r = _row;
    final others = ref.watch(serversProvider).servers.where((x) => x.id != s.id).toList();
    final secs = _openvpn ? const <form.Section>[] : form.sections(_kind);
    final tabs = [form.Tab.connection, if (secs.any((x) => x.tab == form.Tab.transport)) form.Tab.transport, if (secs.any((x) => x.tab == form.Tab.security)) form.Tab.security, form.Tab.json];
    String tabLabel(form.Tab t) => switch (t) { form.Tab.connection => l.tabConnection, form.Tab.transport => l.tabTransport, form.Tab.security => l.tabSecurity, form.Tab.json => 'JSON' };
    return AppDialog(
      title: s.name,
      subtitle: describeProtocol(_kind.isEmpty ? '' : _kind, r?.options ?? '{}'),
      leading: Text(s.flag, style: const TextStyle(fontSize: 26)),
      width: 640,
      actions: [
        AppButton(l.remove, kind: ButtonKind.danger, onPressed: () async {
          final ok = await showConfirm(context, title: l.removeServerTitle, message: l.removeServerMsg, confirmLabel: l.remove, destructive: true);
          if (!ok.ok || !context.mounted) return;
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
        if (_openvpn) ...[
          Labeled(l.serverOverride, AppField(controller: _override, mono: true, hint: 'vpn.example.com:443')),
          if (widget.server.needsAuth) Padding(padding: const EdgeInsets.only(bottom: 14), child: AppButton(l.signInTitle, compact: true, onPressed: () => showSignIn(context, s.id))),
        ] else if (r != null) ...[
          Labeled(
            l.serverType,
            SelectMenu<String>(
              options: form.order.contains(_kind) ? form.order : [_kind, ...form.order],
              selected: _kind,
              label: (k) => describeProtocol(k, '{}'),
              onChanged: _changeKind,
              width: 220,
            ),
          ),
          SegmentTabs<form.Tab>(options: tabs, selected: _tab, label: tabLabel, onChanged: _goTab, expand: true),
          const SizedBox(height: 16),
          if (_tab == form.Tab.json)
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppField(controller: _json, mono: true, minLines: 12, maxLines: 20),
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.serverOptionsNote, style: Type.secondary.copyWith(color: c.inkSecondary))),
            ])
          else
            for (var i = 0; i < secs.length; i++)
              if (secs[i].tab == _tab) _section(l, secs[i], i),
          if (_tab == form.Tab.connection && const {'vless', 'vmess', 'trojan', 'shadowsocks'}.contains(_kind))
            Labeled(
              l.connectThrough,
              SelectMenu<String?>(
                options: [null, ...others.map((x) => x.id)],
                selected: _via,
                label: (id) => id == null ? l.connectDirect : others.firstWhere((x) => x.id == id).name,
                onChanged: (v) => setState(() => _via = v),
                width: 260,
              ),
            ),
        ],
        const SizedBox(height: 4),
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
