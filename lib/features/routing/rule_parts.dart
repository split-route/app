import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../domain/names.dart';
import '../../domain/rule_match.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart' show RulesState;
import '../servers/server_dialogs.dart' show Labeled;
import 'routing_page.dart' show RuleActionMenu, actionIcon, actionLabel, actionTone;

/// [wanted], then with ` 2`, ` 3`, ... until none of [rules] has it.
String freeRuleName(List<RoutingRule> rules, String wanted) {
  final taken = {for (final r in rules) r.name.toLowerCase()};
  final base = capName(wanted);
  var n = 1, name = base;
  while (taken.contains(name.toLowerCase())) {
    final suffix = ' ${++n}';
    name = '${capName(base, maxNameBytes - suffix.length)}$suffix';
  }
  return name;
}

/// What is wrong with [name] for a rule among [rules] ([except]: the rule that has it now); null when nothing is.
String? ruleNameProblem(AppL10n l, List<RoutingRule> rules, String name, {String? except}) {
  final n = name.trim();
  if (n.isEmpty) return l.ruleNameEmpty;
  if (nameBytes(n) > maxNameBytes) return l.ruleNameLong;
  return rules.any((r) => r.id != except && r.name.toLowerCase() == n.toLowerCase()) ? l.ruleNameTaken : null;
}

/// What a new rule starts with: not what the default route does anyway, or the rule would change nothing.
RuleAction usualAction(RulesState rules) => rules.finalAction == RuleAction.tunnel ? RuleAction.direct : RuleAction.tunnel;

/// What an action does, in plain words.
String actionDoes(AppL10n l, RuleAction a) => switch (a) {
  RuleAction.direct => l.ruleDoesDirect,
  RuleAction.block => l.ruleDoesBlock,
  RuleAction.tunnel => l.ruleDoesTunnel,
};

/// In plain words, what a match takes in, and its sign.
(IconData, String) matchWords(AppL10n l, RuleMatch m) => switch (m.field) {
  'ip_cidr' when m.value.contains('/') => (LucideIcons.network, l.ruleMatchRange),
  'domain' || 'ip_cidr' => (LucideIcons.globe, l.ruleMatchAddress),
  'domain_suffix' => (LucideIcons.globe, l.ruleMatchSite),
  _ => (LucideIcons.appWindow, l.ruleMatchApp),
};

/// What a rule does: Direct, Block or Proxy side by side, and which server when it is Proxy.
class RuleActionField extends StatelessWidget {
  const RuleActionField({super.key, required this.action, required this.serverId, required this.onPick});
  final RuleAction action;
  final String? serverId;
  final void Function(RuleAction action, String? serverId) onPick;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return Labeled(
      l.ruleThen,
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SprSegmentTabs<RuleAction>(
          options: const [RuleAction.direct, RuleAction.block, RuleAction.tunnel],
          selected: action,
          label: (a) => actionLabel(l, a),
          iconOf: actionIcon,
          toneOf: (a) => actionTone(c, a),
          expand: true,
          onChanged: (a) => onPick(a, a == action ? serverId : null),
        ),
        AnimatedSize(
          duration: Motion.fast,
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 8),
            child: Row(children: [
              Expanded(child: Text(actionDoes(l, action), style: AppText.secondary.copyWith(color: c.inkSecondary))),
              if (action == RuleAction.tunnel) ...[
                const SizedBox(width: 12),
                RuleActionMenu(action: action, serverId: serverId, onPick: onPick, serversOnly: true),
              ],
            ]),
          ),
        ),
      ]),
    );
  }
}

/// The sites, addresses and apps of a rule as a list to add to: what is typed or pasted becomes rows, and a site's row says whether all of
/// it is meant or only that name.
class SiteList extends StatefulWidget {
  const SiteList({super.key, required this.matches, required this.onChanged, this.autofocus = false, this.titled = true});
  final List<RuleMatch> matches;
  final ValueChanged<List<RuleMatch>> onChanged;
  final bool autofocus;

  /// Whether the field has its title: not where the dialog's own says the same.
  final bool titled;

  @override
  State<SiteList> createState() => SiteListState();
}

class SiteListState extends State<SiteList> {
  static const _shown = 50;
  final _text = TextEditingController();
  final _focus = FocusNode();
  late List<RuleMatch> _matches = widget.matches;
  String? _error;
  bool _all = false;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _set(List<RuleMatch> next) {
    setState(() => _matches = next);
    widget.onChanged(next);
  }

  /// Takes what is still in the field into the list. The list, or null when something in the field can't be used or there is nothing at all.
  List<RuleMatch>? commit() {
    final l = AppL10n.of(context);
    final (:matches, :refused) = parseSites(_text.text);
    final fresh = [for (final m in matches) if (!_matches.any((x) => x.value == m.value)) m];
    final next = [...fresh, ..._matches];
    _text.text = refused.join(' ');
    _error = refused.isNotEmpty ? l.ruleSitesRefused(refused.take(3).join(context.isRtl ? '، ' : ', ')) : next.isEmpty ? l.ruleSitesNone : null;
    _set(next);
    return _error == null ? next : null;
  }

  void _typed(String text) {
    // A space, a comma or a new line ends one: also what a paste of several has.
    if (text.trim().isNotEmpty && RegExp(r'[\s,;،؛]').hasMatch(text.trimLeft())) {
      commit();
    } else if (_error != null) {
      setState(() => _error = null);
    }
  }

  void _add() {
    commit();
    if (!context.isCompact || _error != null) _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final shown = _all ? _matches : _matches.take(_shown).toList();
    final field = SprTextField(
      controller: _text,
      focusNode: _focus,
      hint: 'example.com',
      mono: true,
      keyboard: TextInputType.url,
      // More than one line, so that a pasted list keeps its line breaks.
      minLines: 1,
      maxLines: 4,
      autofocus: widget.autofocus,
      invalid: _error != null,
      onChanged: _typed,
      onSubmitted: (_) => _add(),
      suffix: Padding(padding: const EdgeInsetsDirectional.only(end: 6), child: SprRoundButton(icon: LucideIcons.plus, size: SprSize.small, tooltip: l.add, onPressed: _add)),
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.titled)
        Labeled(l.ruleSites, field, help: l.ruleSitesHelp)
      else ...[
        Text(l.ruleSitesHelp, style: AppText.secondary.copyWith(color: c.inkSecondary)),
        const SizedBox(height: 10),
        field,
        const SizedBox(height: 14),
      ],
      if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(_error!, style: AppText.secondary.copyWith(color: c.danger))),
      if (shown.isNotEmpty)
        SprPanel(
          child: Column(children: [
            for (final (i, m) in shown.indexed) ...[if (i > 0) const SprHairline(indent: 14), _row(l, m)],
            if (shown.length < _matches.length)
              Padding(padding: const EdgeInsets.all(8), child: SprButton(l.ruleShowAll(_matches.length), kind: SprButtonKind.plain, size: SprSize.small, onPressed: () => setState(() => _all = true))),
          ]),
        ),
    ]);
  }

  Widget _row(AppL10n l, RuleMatch m) {
    final c = context.c;
    final (icon, words) = matchWords(l, m);
    final soft = AppText.secondary.copyWith(color: c.inkSecondary);
    final app = icon == LucideIcons.appWindow;
    return Padding(
      key: ValueKey('${m.field} ${m.value}'),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 9, 8, 9),
      child: Row(children: [
        Icon(icon, size: 16, color: c.inkSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(app ? m.name : m.value, textDirection: app ? null : TextDirection.ltr, style: AppText.bodyStrong.copyWith(color: c.ink)),
            const SizedBox(height: 2),
            if (m.field == 'domain' || m.field == 'domain_suffix')
              SprMenuButton<bool>(
                minWidth: 260,
                title: m.name,
                onSelected: (whole) => _set([for (final x in _matches) x == m ? (whole ? wholeSite(m.name) : onlyName(m.name)) : x]),
                entries: [
                  SprMenuOption(true, l.ruleMatchSite, selected: m.field == 'domain_suffix'),
                  SprMenuOption(false, l.ruleMatchAddress, selected: m.field == 'domain'),
                ],
                builder: (context, open, hover) => Row(mainAxisSize: MainAxisSize.min, children: [
                  Flexible(child: Text(words, style: soft.copyWith(color: open || hover ? c.ink : c.accent))),
                  const SizedBox(width: 3),
                  Icon(LucideIcons.chevronDown, size: 13, color: open || hover ? c.ink : c.accent),
                ]),
              )
            else
              Text(words, style: soft),
          ]),
        ),
        const SizedBox(width: 8),
        SprRoundButton(icon: LucideIcons.x, size: SprSize.small, tooltip: '${l.remove} ${m.name}', onPressed: () => _set([for (final x in _matches) if (x != m) x])),
      ]),
    );
  }
}
