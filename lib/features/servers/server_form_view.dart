import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../domain/describe.dart';
import '../../domain/server_form.dart' as form;
import '../../l10n/app_localizations.dart';
import 'server_dialogs.dart' show Labeled;

/// The options being edited and the type they are for: shared by the edit dialog and the Manual tab of the add dialog, which show the
/// same form.
class ServerFormController extends ChangeNotifier {
  ServerFormController(this.kind, form.Options opts) : opts = Map<String, dynamic>.from(opts);
  String kind;
  form.Options opts;

  /// Set by the view: reads the options back into [opts] while they are edited as JSON. False when the text is not JSON.
  bool Function() flush = () => true;
  String? jsonError;

  void changed() => notifyListeners();

  void changeKind(String k) {
    opts = form.converted(opts, k);
    kind = k;
    notifyListeners();
  }
}

class ServerFormView extends ConsumerStatefulWidget {
  const ServerFormView({super.key, required this.controller});
  final ServerFormController controller;
  @override
  ConsumerState<ServerFormView> createState() => _ServerFormViewState();
}

class _ServerFormViewState extends ConsumerState<ServerFormView> {
  final _json = TextEditingController();
  final _fieldCtl = <String, TextEditingController>{};
  final _focused = <String>{};
  final _open = <String>{}; // sections whose Advanced is open
  final _shown = <String>{}; // secrets that are shown
  bool _asJson = false;
  String? _jsonError;

  ServerFormController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _c.addListener(_onChange);
    _c.flush = _readJson;
  }

  @override
  void dispose() {
    _c.removeListener(_onChange);
    _json.dispose();
    for (final c in _fieldCtl.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  bool _readJson() {
    if (!_asJson) return true;
    try {
      final j = jsonDecode(_json.text);
      if (j is! Map) throw const FormatException('The options must be a JSON object.');
      _c.opts = Map<String, dynamic>.from(j);
      _c.kind = form.kindOf((_c.opts['type'] as String?) ?? _c.kind);
      setState(() => _jsonError = null);
      return true;
    } on FormatException catch (e) {
      setState(() => _jsonError = 'JSON: ${e.message}');
      return false;
    }
  }

  void _toggleJson() {
    if (!_readJson()) return;
    if (!_asJson) _json.text = form.prettyJson(_c.opts);
    setState(() => _asJson = !_asJson);
  }

  void _edit(void Function() write) {
    write();
    setState(() {});
    _c.changed();
  }

  TextEditingController _ctl(String key, String text) {
    final c = _fieldCtl.putIfAbsent(key, () => TextEditingController(text: text));
    // Another field changed this key (a conversion, the JSON): the box follows, unless the person is typing in it.
    if (c.text != text && !_focused.contains(key)) c.text = text;
    return c;
  }

  Widget _fieldRow(AppL10n l, form.Field f, String id) {
    final c = context.c;
    final label = Text(f.title, style: AppText.body.copyWith(color: c.ink));
    final hint = f.hint == null ? null : Padding(padding: const EdgeInsets.only(top: 2), child: Text(f.hint!, style: AppText.secondary.copyWith(color: c.inkSecondary)));
    // A phone: a field has the whole width, under its name; a switch or a stepper stays beside it.
    final narrow = context.isCompact;
    Widget control;
    switch (f.kind) {
      case form.Kind.toggle:
        control = SprSwitch(value: form.boolean(_c.opts, f.path), label: f.title, onChanged: (v) => _edit(() => form.setBool(_c.opts, f.path, v)));
      case form.Kind.choice:
        final choices = form.choicesOf(f, _c.opts);
        final cur = form.current(f, _c.opts);
        control = SprSelect<String>(
          options: [for (final x in choices) x.value],
          selected: choices.any((x) => x.value == cur) ? cur : (choices.isEmpty ? '' : choices.first.value),
          label: (v) => choices.firstWhere((x) => x.value == v, orElse: () => form.Choice(v, v)).label,
          onChanged: (v) => _edit(() => form.choose(f, v, _c.opts)),
          field: true,
          width: narrow ? null : 250,
        );
      case form.Kind.chips:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            label,
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final v in form.chipValues(f, _c.opts))
                SprPressable(
                  onTap: () => _edit(() => form.toggleChip(_c.opts, f.path, v)),
                  builder: (_, hover, _, _) {
                    final on = form.listOf(_c.opts, f.path).contains(v);
                    return AnimatedContainer(
                      duration: kFast,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: on ? c.accent.withValues(alpha: 0.16) : (hover ? c.hover : c.control), borderRadius: BorderRadius.circular(14)),
                      child: Text(v, style: AppText.mono(12, 600).copyWith(color: on ? c.accent : c.inkSecondary)),
                    );
                  },
                ),
            ]),
          ]),
        );
      case form.Kind.stepper:
        final v = form.value(_c.opts, f.path);
        control = Row(mainAxisSize: MainAxisSize.min, children: [
          SprRoundButton(icon: LucideIcons.minus, size: 28, tooltip: '−', onPressed: () => _edit(() => form.stepBy(_c.opts, f, -1))),
          SizedBox(width: 64, child: Center(child: Text(v is int ? '$v' : '—', style: AppText.mono(13, 600).copyWith(color: c.ink)))),
          SprRoundButton(icon: LucideIcons.plus, size: 28, tooltip: '+', onPressed: () => _edit(() => form.stepBy(_c.opts, f, 1))),
        ]);
      case form.Kind.map:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            label,
            ?hint,
            const SizedBox(height: 6),
            _textField(id, f, form.headersText(_c.opts, f.path, hostApart: f.hostApart), (t) => form.setHeaders(_c.opts, f.path, t, hostApart: f.hostApart), lines: 4),
          ]),
        );
      case form.Kind.pem:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            label,
            ?hint,
            const SizedBox(height: 6),
            _textField(id, f, form.pemText(_c.opts, f.path), (t) => form.setPem(_c.opts, f.path, t), lines: 4),
          ]),
        );
      default:
        final text = switch (f.kind) {
          form.Kind.list => form.listText(_c.opts, f.path),
          _ => form.string(_c.opts, f.path),
        };
        void write(String t) => switch (f.kind) {
              form.Kind.int => form.setInt(_c.opts, f.path, t),
              form.Kind.list => form.setList(_c.opts, f.path, t, ints: f.ints),
              _ => form.setString(_c.opts, f.path, t),
            };
        control = SizedBox(
          width: narrow ? null : 250,
          child: _textField(id, f, text, write, secret: f.kind == form.Kind.secret, digits: f.kind == form.Kind.int),
        );
    }
    if (narrow && f.kind != form.Kind.toggle && f.kind != form.Kind.stepper) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [label, ?hint, const SizedBox(height: 6), control]),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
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
      child: SprTextField(
        controller: ctl,
        mono: true,
        keyboard: digits ? TextInputType.number : null,
        hint: f.placeholder,
        obscure: secret && !_shown.contains(id),
        minLines: lines,
        maxLines: lines == 1 ? 1 : lines + 2,
        suffix: secret
            ? IconButton(
                onPressed: () => setState(() => _shown.contains(id) ? _shown.remove(id) : _shown.add(id)),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(width: 40, height: 38),
                style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                icon: Icon(_shown.contains(id) ? LucideIcons.eyeOff : LucideIcons.eye, size: 16, color: c.inkSecondary),
              )
            : null,
        onChanged: (t) => _edit(() => write(t)),
      ),
    );
  }

  Widget _section(AppL10n l, form.Section s, int index) {
    final c = context.c;
    final fields = [for (final f in s.fields) if (f.visible(_c.opts)) f];
    if (fields.isEmpty) return const SizedBox.shrink();
    final main = fields.where((f) => !f.advanced).toList(), adv = fields.where((f) => f.advanced).toList();
    final key = '${s.title}$index';
    // A WireGuard peer or the multiplex card of a server that has none yet starts folded: its Advanced is the whole card.
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SprPanel(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // A card whose first line has its name needs no heading.
            if ((main.firstOrNull?.title ?? 'Advanced') != s.title) Padding(padding: const EdgeInsets.only(top: 4, bottom: 2), child: Text(s.title, style: AppText.secondary.copyWith(color: c.inkSecondary, fontWeight: FontWeight.w600))),
            for (final f in main) _fieldRow(l, f, '$key/${f.path.join('.')}/${f.title}'),
            if (adv.isNotEmpty) ...[
              SprPressable(
                onTap: () => setState(() => _open.contains(key) ? _open.remove(key) : _open.add(key)),
                builder: (_, _, _, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    AnimatedRotation(turns: _open.contains(key) ? (context.isRtl ? -0.25 : 0.25) : 0, duration: kFast, child: const SprChevron(size: 14)),
                    const SizedBox(width: 6),
                    Text(l.advancedOptions, style: AppText.bodyStrong.copyWith(color: c.inkSecondary)),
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
    final kind = _c.kind;
    final secs = form.sections(kind);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Labeled(
        l.serverType,
        // Everything is on one page; the options as text are for the few who want them.
        trailing: SprPressable(
          onTap: _toggleJson,
          semanticLabel: _asJson ? l.editAsForm : l.editAsJson,
          builder: (_, hover, _, focused) => focusRing(
            context,
            focused,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Text(_asJson ? l.editAsForm : l.editAsJson, style: AppText.secondary.copyWith(color: hover ? c.accentLight : c.accent, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
        SprSelect<String>(
          options: form.order.contains(kind) ? form.order : [kind, ...form.order],
          selected: kind,
          label: protocolName,
          badgeOf: (k) => deprecatedProtocols.contains(k) ? (text: l.protocolDeprecated, tone: c.warning) : null,
          onChanged: (k) {
            if (_asJson && !_readJson()) return;
            _fieldCtl.clear();
            _c.changeKind(k);
            if (_asJson) _json.text = form.prettyJson(_c.opts);
          },
          field: true,
        ),
      ),
      if (deprecatedProtocols.contains(kind))
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(Radii.row),
            border: Border.all(color: c.warning.withValues(alpha: 0.35)),
          ),
          child: SprNote(kind == 'ikev1' ? l.ikev1Why : l.hysteriaWhy),
        ),
      if (_asJson)
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(l.serverOptionsNote, style: AppText.secondary.copyWith(color: c.inkSecondary))),
          SprTextField(controller: _json, invalid: _jsonError != null, hint: '{ "server": "vpn.example.com", "server_port": 443, … }', mono: true, minLines: 12, maxLines: 20),
          if (_jsonError != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_jsonError!, style: AppText.secondary.copyWith(color: c.danger))),
        ])
      else
        for (var i = 0; i < secs.length; i++) _section(l, secs[i], i),
    ]);
  }
}
