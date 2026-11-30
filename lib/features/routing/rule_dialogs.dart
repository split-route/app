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
import '../servers/server_dialogs.dart' show Labeled;
import 'routing_page.dart' show actionLabel;

Future<void> showAddRule(BuildContext context, {RoutingRule? editing}) => showAppDialog<void>(context, (_) => _RuleDialog(editing: editing));
Future<void> showRouteTest(BuildContext context) => showAppDialog<void>(context, (_) => const _RouteTestDialog());

Future<void> showNewProfile(BuildContext context, WidgetRef ref) async {
  final l = AppL10n.of(context);
  final name = await showValueDialog(context, title: l.newProfile.replaceAll('…', ''), hint: l.name, mono: false);
  if (name != null && name.isNotEmpty) ref.read(rulesProvider.notifier).addProfile(name);
}

enum _Kind { ready, url, file, custom }

class _RuleDialog extends ConsumerStatefulWidget {
  const _RuleDialog({this.editing});
  final RoutingRule? editing;
  @override
  ConsumerState<_RuleDialog> createState() => _RuleDialogState();
}

class _RuleDialogState extends ConsumerState<_RuleDialog> {
  late _Kind _kind = switch (widget.editing?.kind) {
    RuleKind.url => _Kind.url,
    RuleKind.file => _Kind.file,
    RuleKind.custom => _Kind.custom,
    _ => _Kind.ready,
  };
  late final _name = TextEditingController(text: widget.editing?.name ?? '');
  final _url = TextEditingController();
  final _domains = TextEditingController();
  final _suffixes = TextEditingController();
  final _keywords = TextEditingController();
  final _ips = TextEditingController();
  final _ports = TextEditingController();
  late RuleAction _action = widget.editing?.action ?? RuleAction.tunnel;
  String? _serverId;
  final _ready = <String>{};

  @override
  void dispose() {
    for (final c in [_name, _url, _domains, _suffixes, _keywords, _ips, _ports]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid => switch (_kind) {
        _Kind.ready => _ready.isNotEmpty,
        _Kind.url => _url.text.trim().startsWith('https://') && _name.text.trim().isNotEmpty,
        _Kind.file => false,
        _Kind.custom => _name.text.trim().isNotEmpty && [_domains, _suffixes, _keywords, _ips, _ports].any((c) => c.text.trim().isNotEmpty),
      };

  void _save() {
    final n = ref.read(rulesProvider.notifier);
    if (widget.editing != null) {
      n.setAction(widget.editing!.id, _action, serverId: _serverId);
    } else if (_kind == _Kind.ready) {
      final l = AppL10n.of(context);
      final names = {'local': l.readyLocal, 'ads': l.readyAds, 'streaming': l.readyStreaming, 'country': l.readyCountry};
      for (final k in _ready) {
        n.add(RoutingRule(id: 'n$k${DateTime.now().microsecondsSinceEpoch}', name: names[k]!, note: 'Ready-made', action: _action, serverId: _serverId, entries: 1200));
      }
    } else {
      n.add(RoutingRule(
        id: 'n${DateTime.now().microsecondsSinceEpoch}',
        name: _name.text.trim(),
        note: _kind == _Kind.url ? 'URL · just now' : 'Custom',
        action: _action,
        serverId: _serverId,
        kind: _kind == _Kind.url ? RuleKind.url : RuleKind.custom,
      ));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final servers = ref.watch(serversProvider).servers;
    final editing = widget.editing != null;
    String tab(_Kind k) => switch (k) { _Kind.ready => l.ruleReady, _Kind.url => l.ruleUrl, _Kind.file => l.ruleFile, _Kind.custom => l.ruleCustom };
    final ready = {'local': l.readyLocal, 'ads': l.readyAds, 'streaming': l.readyStreaming, 'country': l.readyCountry};
    return AppDialog(
      title: editing ? widget.editing!.name : l.addRule,
      width: 580,
      actions: [
        AppButton(l.cancel, onPressed: () => Navigator.pop(context)),
        AppButton(editing ? l.save : l.add, kind: ButtonKind.solid, onPressed: editing || _valid ? _save : null),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (!editing) ...[
          SegmentTabs<_Kind>(options: _Kind.values, selected: _kind, label: tab, onChanged: (k) => setState(() => _kind = k), expand: true),
          const SizedBox(height: 18),
          AnimatedSize(
            duration: kMed,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: kFast,
              child: KeyedSubtree(
                key: ValueKey(_kind),
                child: switch (_kind) {
                  _Kind.ready => Column(children: [
                      for (final e in ready.entries)
                        Pressable(
                          onTap: () => setState(() => _ready.contains(e.key) ? _ready.remove(e.key) : _ready.add(e.key)),
                          builder: (_, hover, _, _) => Container(
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                            color: hover ? c.hover : Colors.transparent,
                            child: Row(children: [AppCheck(value: _ready.contains(e.key)), const SizedBox(width: 12), Text(e.value, style: Type.body.copyWith(color: c.ink))]),
                          ),
                        ),
                    ]),
                  _Kind.url => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Labeled(l.name, AppField(controller: _name, onChanged: (_) => setState(() {}))),
                      Labeled(l.ruleUrlField, AppField(controller: _url, hint: 'https://', mono: true, onChanged: (_) => setState(() {}))),
                    ]),
                  _Kind.file => Container(
                      height: 130,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: c.inset, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.hairline)),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(LucideIcons.fileUp, size: 26, color: c.inkSecondary),
                        const SizedBox(height: 8),
                        Text(l.dropFile, style: Type.body.copyWith(color: c.inkSecondary)),
                      ]),
                    ),
                  _Kind.custom => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Labeled(l.name, AppField(controller: _name, onChanged: (_) => setState(() {}))),
                      for (final f in [(l.ruleDomains, _domains), (l.ruleSuffixes, _suffixes), (l.ruleKeywords, _keywords), (l.ruleIps, _ips), (l.rulePorts, _ports)])
                        Labeled(f.$1, AppField(controller: f.$2, mono: true, hint: l.ruleOneLine, minLines: 1, maxLines: 3, onChanged: (_) => setState(() {}))),
                    ]),
                },
              ),
            ),
          ),
          const SizedBox(height: 4),
        ],
        Labeled(
          l.action,
          Row(children: [
            SegmentTabs<RuleAction>(options: RuleAction.values, selected: _action, label: (a) => actionLabel(l, a), onChanged: (a) => setState(() => _action = a)),
            if (_action == RuleAction.tunnel) ...[
              const SizedBox(width: 10),
              Flexible(
                child: SelectMenu<String?>(
                  options: [null, ...servers.map((s) => s.id)],
                  selected: _serverId,
                  label: (id) => id == null ? l.activeServer : servers.firstWhere((s) => s.id == id).name,
                  onChanged: (id) => setState(() => _serverId = id),
                ),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}

class _RouteTestDialog extends ConsumerStatefulWidget {
  const _RouteTestDialog();
  @override
  ConsumerState<_RouteTestDialog> createState() => _RouteTestDialogState();
}

class _RouteTestDialogState extends ConsumerState<_RouteTestDialog> {
  final _ctl = TextEditingController();
  String? _result;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _run() {
    final l = AppL10n.of(context);
    final st = ref.read(rulesProvider);
    final q = _ctl.text.trim().toLowerCase();
    if (q.isEmpty) return;
    // A fake match: the first rule whose first word is in the name. The real one is the engine's.
    final hit = st.rules.where((r) => r.name.toLowerCase().split(' ').any((w) => w.length > 3 && q.contains(w))).firstOrNull;
    setState(() {
      _result = hit != null
          ? l.routeTestDecided(hit.name, actionLabel(l, hit.action))
          : l.routeTestNoMatch(actionLabel(l, st.defaultAction));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return AppDialog(
      title: l.testRoute,
      width: 480,
      scrollable: false,
      actions: [AppButton(l.close, onPressed: () => Navigator.pop(context)), AppButton(l.testRoute, kind: ButtonKind.solid, onPressed: _run)],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        AppField(controller: _ctl, hint: l.routeTestHint, mono: true, autofocus: true, onSubmitted: (_) => _run()),
        AnimatedSize(
          duration: kMed,
          alignment: Alignment.topCenter,
          child: _result == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: c.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                    child: Text(_result!, style: Type.body.copyWith(color: c.ink)),
                  ),
                ),
        ),
      ]),
    );
  }
}
