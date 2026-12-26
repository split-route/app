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
import '../../domain/rule_match.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import 'routing_page.dart' show actionIcon, actionTone, ruleTitle;
import 'rule_dialogs.dart' show showDraftRule;

/// Puts one of [matches] (see [suggestedMatch], until another is picked) in one of the person's custom rules, or in a new one. [decidedBy] is the
/// rule that decides it now, when that is known: a rule after it is never asked. [action] is what a rule made by hand starts with.
Future<void> showAddToRule(BuildContext context, List<RuleMatch> matches, {RuleAction action = RuleAction.direct, RoutingRule? decidedBy}) async {
  final byHand = await showAppDialog<RuleMatch>(context, (_) => _AddToRule(matches, decidedBy));
  if (byHand == null || !context.mounted) return;
  await showDraftRule(context, (name: byHand.name, fields: {byHand.field: [byHand.value]}, action: action, before: decidedBy));
}

class _AddToRule extends ConsumerStatefulWidget {
  const _AddToRule(this.matches, this.decidedBy);
  final List<RuleMatch> matches;
  final RoutingRule? decidedBy;

  @override
  ConsumerState<_AddToRule> createState() => _AddToRuleState();
}

class _AddToRuleState extends ConsumerState<_AddToRule> {
  late RuleMatch _match = suggestedMatch(widget.matches);

  /// The name of the rule it is being added to.
  String? _busy;
  String? _error;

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

  /// In plain words, what a match takes in.
  (IconData, String) _words(AppL10n l, RuleMatch m) => switch (m.field) {
    'domain' || 'ip_cidr' => (LucideIcons.globe, l.ruleMatchAddress),
    'domain_suffix' => (LucideIcons.globe, l.ruleMatchSite),
    _ => (LucideIcons.appWindow, l.ruleMatchApp),
  };

  String _does(AppL10n l, RuleAction a) => switch (a) {
    RuleAction.direct => l.ruleDoesDirect,
    RuleAction.block => l.ruleDoesBlock,
    RuleAction.tunnel => l.ruleDoesTunnel,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final n = ref.read(rulesProvider.notifier);
    final rules = ref.watch(rulesProvider).rules;
    final open = ref.watch(openRulesProvider);
    final decider = rules.indexWhere((r) => r.id == widget.decidedBy?.id);
    final lists = [for (final (i, r) in rules.indexed) if (open[r.id] case final spec?) (r, hasMatch(spec, _match), decider >= 0 && i > decider)];
    final taken = {for (final r in rules) r.name.toLowerCase()};
    final quick = [
      for (final (name, action) in [(l.ruleQuickDirect, RuleAction.direct), (l.ruleQuickBlock, RuleAction.block)])
        if (!taken.contains(name.toLowerCase())) (name, action),
    ];
    final side = context.isCompact ? 16.0 : 24.0;
    Widget head(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(text, style: AppText.secondary.copyWith(color: c.inkSecondary, fontWeight: FontWeight.w600)),
    );
    Widget end(IconData icon, Color color) => Icon(icon, size: 18, color: color);
    return SprDialog(
      title: l.ruleAddTo,
      subtitle: l.ruleAddToHelp,
      width: 460,
      bodyPadding: EdgeInsets.fromLTRB(side, 0, side, 16),
      actions: [SprButton(l.cancel, onPressed: () => Navigator.pop(context))],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.matches.length > 1) head(l.connRuleWhat) else const SizedBox(height: 4),
          SprPanel(
            child: Column(children: [
              for (final (i, m) in widget.matches.indexed) ...[
                if (i > 0) const SprHairline(indent: 16),
                if (_words(l, m) case (final icon, final help))
                  _Choice(
                    icon: icon,
                    tone: c.inkSecondary,
                    label: m.name,
                    ltr: m.field != 'process_path' && m.field != 'applications',
                    help: help,
                    inset: 14,
                    selected: widget.matches.length > 1 ? m == _match : null,
                    onTap: widget.matches.length > 1 && _busy == null ? () => setState(() => _match = m) : null,
                    end: widget.matches.length > 1 ? end(m == _match ? LucideIcons.circleCheck : LucideIcons.circle, m == _match ? c.accent : c.inkSecondary) : null,
                  ),
              ],
            ]),
          ),
          if (lists.isNotEmpty) ...[
            head(l.ruleYours),
            for (final (r, has, late) in lists)
              _Choice(
                icon: actionIcon(r.action),
                tone: actionTone(c, r.action),
                label: r.name,
                help: has ? l.ruleHasIt : [_does(l, r.action), if (!r.enabled) l.ruleIsOff].join(' · '),
                warning: !has && late ? l.ruleAskedAfter(ruleTitle(l, widget.decidedBy!)) : null,
                busy: _busy == r.name,
                end: has ? end(LucideIcons.check, c.success) : end(LucideIcons.plus, c.accent),
                onTap: has || _busy != null ? null : () => unawaited(_add(r.name, () => n.addTo(r.id, _match))),
              ),
          ],
          head(lists.isEmpty ? l.ruleStartFirst : l.ruleStartNew),
          for (final (name, action) in quick)
            _Choice(
              icon: actionIcon(action),
              tone: actionTone(c, action),
              label: name,
              help: _does(l, action),
              busy: _busy == name,
              end: end(LucideIcons.plus, c.accent),
              onTap: _busy != null ? null : () => unawaited(_add(name, () => n.addFirst(name, _match, action))),
            ),
          _Choice(
            icon: LucideIcons.pencil,
            tone: c.inkSecondary,
            label: l.ruleByHand,
            help: l.ruleByHandHelp,
            end: const SprChevron(),
            onTap: _busy != null ? null : () => Navigator.pop(context, _match),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!, style: AppText.secondary.copyWith(color: c.danger)),
            ),
        ],
      ),
    );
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
                duration: kFast,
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
