import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/toast.dart';
import '../../domain/builtin_rules.dart';
import '../../domain/rule_match.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/services.dart' show apiProvider;
import '../servers/server_dialogs.dart' show Labeled;
import 'routing_page.dart' show actionIcon, actionTone, ruleTitle, storedRule;
import 'rule_dialogs.dart' show showDraftRule;
import 'rule_parts.dart';

/// Puts one of [matches] (see [suggestedMatch], until another is picked) in one of the person's custom rules, or in a new one. [decidedBy] is the
/// rule that decides it now, when that is known: a rule after it is never asked. [action] is what a new rule starts with ([usualAction] when null).
Future<void> showAddToRule(BuildContext context, List<RuleMatch> matches, {RuleAction? action, RoutingRule? decidedBy}) =>
    showAppDialog<void>(context, (_) => _AddToRule(matches, decidedBy, action));

/// Asks for sites and addresses, then which rule they go in, as [showAddToRule].
Future<void> showAddSites(BuildContext context) => showAppDialog<void>(context, (_) => const _AddToRule(null, null, null));

enum _Step { sites, rule, make }

class _AddToRule extends ConsumerStatefulWidget {
  const _AddToRule(this.matches, this.decidedBy, this.action);

  /// What there is to pick from; null: the person types it.
  final List<RuleMatch>? matches;
  final RoutingRule? decidedBy;
  final RuleAction? action;

  @override
  ConsumerState<_AddToRule> createState() => _AddToRuleState();
}

class _AddToRuleState extends ConsumerState<_AddToRule> {
  late _Step _step = widget.matches == null ? _Step.sites : _Step.rule;
  late RuleMatch? _match = widget.matches == null ? null : suggestedMatch(widget.matches!);
  List<RuleMatch> _typed = const [];
  final _sites = GlobalKey<SiteListState>();
  final _name = TextEditingController();
  late RuleAction _action = widget.action ?? usualAction(ref.read(rulesProvider));
  String? _serverId;

  /// The rules that decide the matches now, as far as the service could say.
  final _deciders = <RuleMatch, RoutingRule>{};

  /// Whether the ways to start a new rule show; null until the person says: only when no rule of theirs can take it.
  bool? _newOpen;
  final _newBox = GlobalKey();

  /// They were just opened, and are not brought into view yet.
  bool _justOpened = false;

  /// Brings up what opened, which may be under the dialog's edge. The dialog is done growing, but is laid out so only in this frame.
  void _reveal() {
    if (!_justOpened) return;
    _justOpened = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final box = _newBox.currentContext;
      if (box != null) unawaited(Scrollable.ensureVisible(box, duration: Motion.medium, curve: Curves.easeOutCubic, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd));
    });
  }

  /// The name of the rule it is being added to.
  String? _busy;
  String? _error;

  List<RuleMatch> get _chosen => _match == null ? _typed : [_match!];

  @override
  void initState() {
    super.initState();
    if (widget.matches case final all?) _askWhoDecides(all);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _askWhoDecides(List<RuleMatch> matches) {
    if (widget.decidedBy case final rule?) {
      for (final m in matches) {
        _deciders[m] = rule;
      }
      return;
    }
    for (final m in matches.where((m) => const {'domain', 'domain_suffix', 'ip_cidr'}.contains(m.field) && !m.value.contains('/')).take(12)) {
      unawaited(_whoDecides(m));
    }
  }

  Future<void> _whoDecides(RuleMatch m) async {
    try {
      final r = await ref.read(apiProvider).routeTest(m.value);
      if (!mounted || r.kind != 'list') return;
      if (storedRule(ref.read(rulesProvider).rules, r.list) case final rule?) setState(() => _deciders[m] = rule);
    } catch (_) {
      // Only a hint: without the service there is none.
    }
  }

  void _go(_Step step) => setState(() {
    _step = step;
    _error = null;
  });

  void _next() {
    final typed = _sites.currentState?.commit();
    if (typed == null) return;
    _typed = typed;
    _askWhoDecides(typed);
    _go(_Step.rule);
  }

  void _make() {
    if (_name.text.isEmpty) _name.text = freeRuleName(ref.read(rulesProvider).rules, _chosen.first.name);
    _go(_Step.make);
  }

  void _advanced() {
    // What is still in the field comes along when it can be read.
    if (_step == _Step.sites) _typed = _sites.currentState?.commit() ?? _typed;
    final nav = Navigator.of(context);
    final name = _name.text.trim().isNotEmpty ? _name.text.trim() : _chosen.firstOrNull?.name ?? '';
    nav.pop();
    unawaited(showDraftRule(nav.context, (name: name, fields: fieldsOf(_chosen), action: _action, serverId: _serverId)));
  }

  Future<void> _add(String rule, Future<String?> Function() add) async {
    if (_busy != null) return;
    setState(() {
      _busy = rule;
      _error = null;
    });
    final why = await add();
    if (!mounted) return;
    if (why != null) {
      setState(() {
        _busy = null;
        _error = why;
      });
      return;
    }
    showToast(context, AppL10n.of(context).ruleAddedTo(rule));
    Navigator.pop(context);
  }

  Future<void> _create(String name, RuleAction action, {String? serverId}) =>
      _add(name, () => ref.read(rulesProvider.notifier).addCustom(name, fieldsOf(_chosen), const [], action: action, serverId: serverId));

  /// The rule that decides one of the chosen before a rule at [index] would, and sends it elsewhere than [action] and [serverId] do; null
  /// for none. A null [index] is a new rule's: ahead of the built-in rules, after the person's own there that are of an [actionTier] up to its.
  RoutingRule? _before(List<RoutingRule> rules, RuleAction action, String? serverId, {int? index}) {
    final builtin = rules.indexWhere((r) => r.builtin != null && r.builtin != BuiltinRule.ipv6.name);
    for (final m in _chosen) {
      final d = _deciders[m];
      final at = d == null ? -1 : rules.indexWhere((r) => r.id == d.id);
      if (at < 0 || (rules[at].action == action && rules[at].serverId == serverId)) continue;
      if (index != null ? index > at : (builtin < 0 || at < builtin) && actionTier(rules[at].action.name) <= actionTier(action.name)) return rules[at];
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final side = context.isCompact ? 16.0 : 24.0;
    final first = widget.matches == null ? _Step.sites : _Step.rule;
    final cancel = SprButton(l.cancel, onPressed: () => Navigator.pop(context));
    return SprDialog(
      title: switch (_step) { _Step.sites => l.ruleAddCustom, _Step.rule => l.ruleAddTo, _Step.make => l.ruleNewTitle },
      subtitle: _step == _Step.rule ? l.ruleAddToHelp : null,
      leading: _step == first
          ? null
          : SprRoundButton(
              icon: context.isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
              size: SprSize.small,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: _busy != null ? null : () => _go(_step == _Step.make ? _Step.rule : _Step.sites),
            ),
      trailing: SprButton(l.advanced, size: SprSize.small, kind: SprButtonKind.plain, onPressed: _busy != null ? null : _advanced),
      width: 460,
      bodyPadding: EdgeInsets.fromLTRB(side, 0, side, 16),
      actions: [
        cancel,
        if (_step == _Step.sites) SprButton(l.ruleNext, kind: SprButtonKind.solid, onPressed: _next),
        if (_step == _Step.make) SprButton(l.save, kind: SprButtonKind.solid, busy: _busy != null, onPressed: _save),
      ],
      child: AnimatedSize(
        duration: Motion.fast,
        onEnd: _reveal,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            ...switch (_step) {
              _Step.sites => [SiteList(key: _sites, matches: _typed, autofocus: true, titled: false, onChanged: (v) => _typed = v)],
              _Step.rule => _pickRule(l, c),
              _Step.make => _newRule(l, c),
            },
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: AppText.secondary.copyWith(color: c.danger)),
              ),
          ],
        ),
      ),
    );
  }

  void _save() {
    final name = _name.text.trim();
    final why = ruleNameProblem(AppL10n.of(context), ref.read(rulesProvider).rules, name);
    if (why != null) return setState(() => _error = why);
    unawaited(_create(name, _action, serverId: _action == RuleAction.tunnel ? _serverId : null));
  }

  List<Widget> _newRule(AppL10n l, AppColors c) {
    final before = _before(ref.watch(rulesProvider).rules, _action, _serverId);
    return [
      Labeled(l.name, SprTextField(controller: _name, hint: l.ruleNameHint, onChanged: (_) => setState(() => _error = null))),
      RuleActionField(
        action: _action,
        serverId: _serverId,
        onPick: (a, id) => setState(() {
          _action = a;
          _serverId = id;
        }),
      ),
      if (before != null) SprAlert(l.ruleAskedAfter(ruleTitle(l, before))),
    ];
  }

  List<Widget> _pickRule(AppL10n l, AppColors c) {
    final n = ref.read(rulesProvider.notifier);
    final rules = ref.watch(rulesProvider).rules;
    final open = ref.watch(openRulesProvider);
    final chosen = _chosen;
    final lists = [
      for (final (i, r) in rules.indexed)
        if (open[r.id] case final spec?) (r, chosen.every((m) => hasMatch(spec, m)), _before(rules, r.action, r.serverId, index: i)),
    ];
    final quick = [
      // What the row says, and the name the rule keeps. The name is numbered from the second of a kind on.
      for (final (label, name, action) in [
        (l.ruleNewDirect, l.ruleQuickDirect, RuleAction.direct),
        (l.ruleNewBlock, l.ruleQuickBlock, RuleAction.block),
        (l.ruleNewProxy, l.ruleQuickProxy, RuleAction.tunnel),
      ])
        (label, freeRuleName(rules, name), action, _before(rules, action, null)),
    ];
    final showNew = _newOpen ?? lists.every((x) => x.$2);
    Widget head(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(text, style: AppText.secondary.copyWith(color: c.inkSecondary, fontWeight: FontWeight.w600)),
    );
    Widget end(IconData icon, Color color) => Icon(icon, size: 18, color: color);
    // The ways to start a new rule.
    List<Widget> fresh(double inset) => [
      for (final (label, name, action, before) in quick)
        _Choice(
          icon: actionIcon(action),
          tone: actionTone(c, action),
          label: label,
          help: actionDoes(l, action),
          inset: inset,
          warning: before == null ? null : l.ruleAskedAfter(ruleTitle(l, before)),
          busy: _busy == name,
          end: end(LucideIcons.plus, c.accent),
          onTap: _busy != null ? null : () => unawaited(_create(name, action)),
        ),
      _Choice(
        icon: LucideIcons.listPlus,
        tone: c.inkSecondary,
        label: l.ruleNewNamed,
        help: l.ruleNewNamedHelp,
        inset: inset,
        end: const SprChevron(),
        onTap: _busy != null ? null : _make,
      ),
    ];
    final all = widget.matches;
    return [
      if (all == null)
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final m in chosen.take(4)) SprPill(m.value, tone: c.inkSecondary, mono: true),
          if (chosen.length > 4) SprPill('+${chosen.length - 4}', tone: c.inkSecondary),
        ])
      else ...[
        if (all.length > 1) head(l.connRuleWhat),
        SprPanel(
          child: Column(children: [
            for (final (i, m) in all.indexed) ...[
              if (i > 0) const SprHairline(indent: 16),
              if (matchWords(l, m) case (final icon, final help))
                _Choice(
                  icon: icon,
                  tone: c.inkSecondary,
                  label: m.name,
                  ltr: m.field != 'process_path' && m.field != 'applications',
                  help: help,
                  inset: 14,
                  selected: all.length > 1 ? m == _match : null,
                  onTap: all.length > 1 && _busy == null ? () => setState(() => _match = m) : null,
                  end: all.length > 1 ? end(m == _match ? LucideIcons.circleCheck : LucideIcons.circle, m == _match ? c.accent : c.inkSecondary) : null,
                ),
            ],
          ]),
        ),
      ],
      if (lists.isNotEmpty) ...[
        head(l.ruleYours),
        for (final (r, has, before) in lists)
          _Choice(
            icon: actionIcon(r.action),
            tone: actionTone(c, r.action),
            label: r.name,
            help: has ? l.ruleHasIt : [actionDoes(l, r.action), if (!r.enabled) l.ruleIsOff].join(' · '),
            warning: !has && before != null ? l.ruleAskedAfter(ruleTitle(l, before)) : null,
            busy: _busy == r.name,
            end: has ? end(LucideIcons.check, c.success) : end(LucideIcons.plus, c.accent),
            onTap: has || _busy != null ? null : () => unawaited(_add(r.name, () => n.addTo(r.id, chosen))),
          ),
      ],
      if (lists.isEmpty) ...[
        head(l.ruleStartFirst),
        ...fresh(0),
      ] else
        // A box of its own, so that it reads as something to open.
        Container(
          key: _newBox,
          margin: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: c.hairline)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            Semantics(
              expanded: showNew,
              child: _Choice(
                icon: LucideIcons.plus,
                tone: c.accent,
                label: l.ruleStartNew,
                help: l.ruleStartNewHelp,
                inset: 14,
                end: AnimatedRotation(turns: showNew ? 0.5 : 0, duration: Motion.fast, child: end(LucideIcons.chevronDown, c.accent)),
                onTap: () => setState(() => _newOpen = _justOpened = !showNew),
              ),
            ),
            if (showNew) ...[const SprHairline(), ...fresh(14)],
          ]),
        ),
    ];
  }
}

/// A row to pick: its sign, what it is called and what it does, and at its end what a tap does (or that it is done).
class _Choice extends StatelessWidget {
  const _Choice({required this.icon, required this.tone, required this.label, required this.help, this.warning, this.end, this.onTap, this.selected, this.busy = false, this.inset = 0, this.ltr = false});
  final IconData icon;
  final Color tone;
  final String label, help;
  final String? warning;
  final Widget? end;
  final VoidCallback? onTap;

  /// Of a group with one picked; null when it is not in one.
  final bool? selected;
  final bool busy;
  final double inset;

  /// The label is written left to right in every language: a name of the internet.
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final row = Padding(
      padding: EdgeInsets.symmetric(horizontal: inset, vertical: 10),
      child: Row(children: [
        SprIconTile(icon: icon, tone: tone),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, textDirection: ltr ? TextDirection.ltr : null, style: AppText.bodyStrong.copyWith(color: c.ink)),
            const SizedBox(height: 2),
            Text(help, style: AppText.secondary.copyWith(color: c.inkSecondary)),
            if (warning != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(warning!, style: AppText.secondary.copyWith(color: c.warning))),
          ]),
        ),
        const SizedBox(width: 12),
        if (busy) SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: c.accent)) else ?end,
      ]),
    );
    if (onTap == null) return MergeSemantics(child: Semantics(selected: selected, child: row));
    return Semantics(
      selected: selected,
      child: SprPressable(
        onTap: onTap,
        semanticLabel: '$label, $help${warning == null ? '' : ', $warning'}',
        // The highlight reaches past the row, whose icon stays on the edge of what is around it.
        builder: (_, hover, pressed, focused) => Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              left: inset > 0 ? 4 : -8,
              right: inset > 0 ? 4 : -8,
              child: AnimatedContainer(
                duration: Motion.fast,
                margin: EdgeInsets.symmetric(vertical: inset > 0 ? 4 : 0),
                decoration: BoxDecoration(color: hover || pressed || focused ? c.hover : c.hover.withValues(alpha: 0), borderRadius: BorderRadius.circular(Radii.row)),
              ),
            ),
            row,
          ],
        ),
      ),
    );
  }
}
