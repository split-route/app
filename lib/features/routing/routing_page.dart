import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sealed_countries/sealed_countries.dart';

import '../../core/app_version.dart' show failureText;
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/flag_icon.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/swipe_actions.dart';
import '../../domain/builtin_rules.dart';
import '../../domain/describe.dart' show flagOf;
import '../../domain/server_groups.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../servers/warp_server.dart' show canBeNamed;
import 'rule_dialogs.dart';

String actionLabel(AppL10n l, RuleAction a) => switch (a) { RuleAction.direct => l.actionDirect, RuleAction.block => l.actionBlock, RuleAction.tunnel => l.actionTunnel };

Color actionTone(AppColors c, RuleAction a) => switch (a) { RuleAction.direct => c.accent, RuleAction.block => c.danger, RuleAction.tunnel => c.success };

IconData actionIcon(RuleAction a) => switch (a) { RuleAction.direct => LucideIcons.arrowRight, RuleAction.block => LucideIcons.ban, RuleAction.tunnel => LucideIcons.shield };

/// A country's name, for the countries the release has lists of; the code for any other.
/// A country's name in the app's language (ISO 3166 two-letter code), or the code when it has none.
String countryName(AppL10n l, String code) {
  final country = WorldCountry.maybeFromCodeShort(code.toUpperCase());
  final language = NaturalLanguage.maybeFromCodeShort(l.localeName.split('_').first);
  return (language == null ? null : country?.maybeCommonNameFor(BasicTypedLocale(language))) ?? country?.name.common ?? code.toUpperCase();
}

/// The name a rule shows: a built-in one's translated, the person's own as they wrote it.
String ruleTitle(AppL10n l, RoutingRule r) => switch (BuiltinRule.of(r.builtin)) {
  BuiltinRule.ipv6 => l.blockIpv6,
  BuiltinRule.lan => l.builtinLan,
  BuiltinRule.apps => l.builtinApps,
  BuiltinRule.apple => l.builtinApple,
  BuiltinRule.ads => l.builtinAds,
  BuiltinRule.threats => l.threatsTitle,
  BuiltinRule.country => l.builtinCountry,
  null => r.name,
};

/// The rule the service calls [name]: it knows a built-in one by its stored name.
RoutingRule? storedRule(List<RoutingRule> rules, String name) => rules.where((r) => (BuiltinRule.of(r.builtin)?.storedName ?? r.name) == name).firstOrNull;

/// [ruleTitle] of [storedRule], or [name] when there is no such rule now.
String storedRuleTitle(AppL10n l, List<RoutingRule> rules, String name) {
  final rule = storedRule(rules, name);
  return rule == null ? name : ruleTitle(l, rule);
}

/// The whole order after [shown] (some of [all], in their new order) were dragged: they take the places they held among [all], and the
/// rest keep theirs.
List<String> placeShown(List<String> all, List<String> shown) {
  final set = shown.toSet(), next = shown.iterator;
  return [for (final id in all) set.contains(id) ? (next..moveNext()).current : id];
}

/// [ids], an order of all the [rules], with threat protection right ahead of the other built-in rules: the page doesn't show it, so a drag
/// must not leave one of them letting a threat through, and only the person's own rules above them all are its exceptions.
List<String> placeThreats(List<RoutingRule> rules, List<String> ids) {
  final threats = rules.where((r) => r.builtin == BuiltinRule.threats.name).firstOrNull?.id;
  if (threats == null) return ids;
  final lists = {for (final r in rules) if (BuiltinRule.of(r.builtin) case final b? when !b.isSetting) r.id};
  final rest = [for (final id in ids) if (id != threats) id];
  final at = rest.indexWhere(lists.contains);
  return rest..insert(at < 0 ? rest.length : at, threats);
}

class RoutingPage extends ConsumerStatefulWidget {
  const RoutingPage({super.key});

  @override
  ConsumerState<RoutingPage> createState() => _RoutingPageState();
}

class _RoutingPageState extends ConsumerState<RoutingPage> {
  /// Edit mode, from the button beside the search: the rows show their drag handles and an edit button. Off, a row is a switch, and
  /// its details are in its menu.
  bool _editing = false;

  /// Rules seen on while the page is open. Hiding leaves out only rules that were off when the page opened (or hiding was turned on),
  /// so a rule turned off here stays in view until the page opens again.
  final _seenOn = <String>{};

  Widget _hideButton(AppL10n l, bool hide, {SprSize size = SprSize.medium}) => SprRoundButton(
        icon: hide ? LucideIcons.eyeOff : LucideIcons.eye,
        tooltip: hide ? l.showDisabledRules : l.hideDisabledRules,
        size: size,
        onPressed: () {
          _seenOn.clear();
          ref.setPref(K.hideDisabledRules, !hide);
        },
      );

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final st = ref.watch(rulesProvider);
    final q = st.query.trim().toLowerCase();
    final hide = ref.pref(K.hideDisabledRules);
    _seenOn.addAll([for (final r in st.rules) if (r.enabled) r.id]);
    bool hidden(RoutingRule r) => hide && !r.enabled && !_seenOn.contains(r.id);
    final rules = st.rules.where((r) => !(BuiltinRule.of(r.builtin)?.isSetting ?? false) && !hidden(r) && (q.isEmpty || ruleTitle(l, r).toLowerCase().contains(q) || r.note.toLowerCase().contains(q))).toList();
    // The search is an input above the rules on every layout, with hide and edit beside it; the top bar has the route test and Add.
    final phone = context.isCompact;
    final editing = _editing && q.isEmpty;

    return SprPageScaffold(
      title: l.routing,
      // A phone's title is centered: the route test is on its left, Add on its right.
      leading: phone ? SprRoundButton(icon: LucideIcons.route, tooltip: l.testRoute, onPressed: () => showRouteTest(context)) : null,
      actions: SprToolbarGroup(children: [
        if (!phone) SprRoundButton(icon: LucideIcons.route, tooltip: l.testRoute, onPressed: () => showRouteTest(context)),
        SprRoundButton(icon: LucideIcons.plus, tooltip: l.addRule, solid: !phone, onPressed: () => showAddRule(context)),
      ]),
      children: [
        const _RoutingCard(),
        // More room above the search than below it: it belongs to the list it filters.
        SizedBox(height: context.isCompact ? 16 : 20),
        Row(children: [
          Expanded(child: SprSearchField(value: st.query, onChanged: ref.read(rulesProvider.notifier).setQuery, hint: l.searchRules)),
          const SizedBox(width: 8),
          _hideButton(l, hide, size: SprSize.large),
          const SizedBox(width: 8),
          // A search shows some of the rules, and an order among some says nothing of the rest: no edit mode then.
          SprRoundButton(
            icon: editing ? LucideIcons.check : LucideIcons.pencil,
            tooltip: editing ? l.done : l.editRules,
            size: SprSize.large,
            solid: editing,
            onPressed: q.isEmpty ? () => setState(() => _editing = !_editing) : null,
          ),
        ]),
        const SizedBox(height: 12),
        if (rules.isEmpty && q.isNotEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text(l.noRulesMatch, style: AppText.body.copyWith(color: c.inkSecondary))))
        else
          // Searching shows what matches, in order, with nothing to drag: an order among some rules says nothing of the rest.
          SprPanel(child: _RuleList(rules: rules, all: st.rules, canReorder: q.isEmpty, handles: editing, query: q)),
      ],
    );
  }
}

/// The rules in the order they apply, dragged into any order, then the final route, which takes whatever no rule matched.
class _RuleList extends ConsumerStatefulWidget {
  const _RuleList({required this.rules, required this.all, required this.canReorder, required this.handles, this.query = ''});
  final List<RoutingRule> rules;

  /// Every rule of the profile in order, the hidden ones too: a drag moves the shown rules among the places they hold, and the
  /// hidden ones keep theirs (but see [placeThreats]).
  final List<RoutingRule> all;
  final String query;
  final bool canReorder;

  /// Whether the rows show their drag handles (a phone hides them until asked).
  final bool handles;

  @override
  ConsumerState<_RuleList> createState() => _RuleListState();
}

class _RuleListState extends ConsumerState<_RuleList> {
  /// The order just dropped, shown until the database has it (a drop must not jump back for a frame).
  List<String>? _dropped;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    var movable = widget.rules;
    final dropped = _dropped;
    if (dropped != null) {
      final ids = [for (final r in movable) r.id];
      // Kept while the rows are the same ones and the database still has the old order.
      if (ids.join(',') == dropped.join(',') || ids.length != dropped.length || !ids.every(dropped.contains)) {
        _dropped = null;
      } else {
        movable = [for (final id in dropped) movable.firstWhere((r) => r.id == id)];
      }
    }
    final l = AppL10n.of(context);
    final q = widget.query.trim().toLowerCase();
    // The final route is a row like the rules: a search that doesn't match it leaves it out.
    final showFinal = q.isEmpty || l.finalRoute.toLowerCase().contains(q) || l.finalRouteSub.toLowerCase().contains(q);
    final h = widget.handles;
    return Column(children: [
      ReorderableList(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: movable.length,
        proxyDecorator: (child, _, _) => Material(color: c.surface, elevation: 6, borderRadius: BorderRadius.circular(12), child: child),
        onReorderItem: (from, to) {
          final ids = [for (final r in movable) r.id];
          ids.insert(to, ids.removeAt(from));
          setState(() => _dropped = ids);
          ref.read(rulesProvider.notifier).reorder(placeThreats(widget.all, placeShown([for (final r in widget.all) r.id], ids)));
        },
        itemBuilder: (context, i) => Column(
          key: ValueKey(movable[i].id),
          mainAxisSize: MainAxisSize.min,
          children: [
            if (i > 0) _RowHairline(handles: h),
            _RuleRow(rule: movable[i], index: widget.canReorder ? i : null, handles: h),
          ],
        ),
      ),
      // The final route is neither dragged nor edited: edit mode leaves it, and the line above it, as they are.
      if (showFinal) ...[
        if (movable.isNotEmpty) const _RowHairline(handles: false),
        const _FinalRow(),
      ],
    ]);
  }
}

/// The profile: its menu, with new, rename and delete.
class _RoutingCard extends ConsumerWidget {
  const _RoutingCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final st = ref.watch(rulesProvider);
    final phone = context.isCompact;
    // Empty while the rows load, and stale if the saved profile was removed.
    final profile = st.profiles.where((p) => p.id == st.profileId).firstOrNull ?? st.profiles.firstOrNull;
    return SprPanel(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          SprIconTile(icon: LucideIcons.gitBranch, tone: c.inkSecondary, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.routing, style: AppText.heading.copyWith(color: c.ink)),
              if (!phone) Text(l.routingProfileSub, style: AppText.secondary.copyWith(color: c.inkSecondary)),
            ]),
          ),
          if (profile != null)
            SprSelect<String>(
              title: l.trayProfile,
              options: [for (final p in st.profiles) p.id],
              selected: profile.id,
              label: (id) => st.profiles.firstWhere((p) => p.id == id).name,
              leading: Icon(LucideIcons.layers, size: 14, color: c.inkSecondary),
              onChanged: (id) => switchProfile(context, ref, id),
              actionsOf: (id) => profileActions(context, ref, l, c, st, id),
              footer: profileMenuFooter(context, ref, l, c),
            ),
        ]),
      ),
    );
  }
}

/// The leading slot of a row: the drag handle, or room for one, so every row's icon lines up.
class _Handle extends StatelessWidget {
  const _Handle({this.index});
  final int? index;

  @override
  Widget build(BuildContext context) {
    final i = index;
    if (i == null) return const SizedBox(width: 22);
    return ReorderableDragStartListener(
      index: i,
      child: MouseRegion(
        cursor: SystemMouseCursors.grab,
        child: Tooltip(
          message: AppL10n.of(context).dragToReorder,
          child: SizedBox(width: 22, height: 36, child: Icon(LucideIcons.gripVertical, size: 16, color: context.c.inkSecondary)),
        ),
      ),
    );
  }
}

/// Where a row's handle sits: 28 wide with it (the handle and its gap), 6 without, so a row keeps 12 at its edge either way. The
/// handle is anchored at the slot's end, so it slides in from the edge as the slot opens.
class _HandleSlot extends StatelessWidget {
  const _HandleSlot({required this.open, this.index});
  final bool open;
  final int? index;

  @override
  Widget build(BuildContext context) => _Slide(
    open: open,
    width: 28,
    closedWidth: 6,
    atStart: true,
    child: Row(mainAxisSize: MainAxisSize.min, children: [_Handle(index: open ? index : null), const SizedBox(width: 6)]),
  );
}

/// A slot at a row's start or end that slides its [child] in (and the row's text aside) when [open], and out when not.
class _Slide extends StatelessWidget {
  const _Slide({required this.open, required this.width, required this.atStart, required this.child, this.closedWidth = 0});
  final bool open, atStart;
  final double width, closedWidth;
  final Widget child;

  @override
  // Not clipped here: what the slot has not opened to yet lies over the row's padding and past it, where the panel's rounded edge
  // clips it, so it slides in from the box's very edge (a clip here would cut it at the padding).
  Widget build(BuildContext context) => AnimatedContainer(
      duration: Motion.medium,
      curve: Curves.easeOutCubic,
      width: open ? width : closedWidth,
      height: 36,
      child: OverflowBox(
        // Pinned to the row's inner side, so it comes in from the edge.
        alignment: atStart ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        minWidth: width,
        maxWidth: width,
        // Closed, it takes no clicks, keyboard focus or screen reader's attention.
        child: IgnorePointer(
          ignoring: !open,
          child: ExcludeFocus(
            excluding: !open,
            child: ExcludeSemantics(excluding: !open, child: AnimatedOpacity(duration: Motion.fast, opacity: open ? 1 : 0, child: child)),
          ),
        ),
      ),
  );
}

/// The hairline between rows, starting under the text: it moves with the handles.
class _RowHairline extends StatelessWidget {
  const _RowHairline({required this.handles});
  final bool handles;

  @override
  Widget build(BuildContext context) => AnimatedPadding(
    duration: Motion.medium,
    curve: Curves.easeOutCubic,
    padding: EdgeInsetsDirectional.only(start: handles ? 72 : 50),
    child: const SprHairline(),
  );
}

/// The action under a rule's name, in its color (a server's name for one), and what else says what the rule is.
class _ActionLine extends ConsumerWidget {
  const _ActionLine({required this.rule});
  final RoutingRule rule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final bad = rule.problem != null && rule.progress == null; // trying again: the progress shows, not the last failure
    final tone = actionTone(c, rule.action);
    final serverName = ref.watch(serversProvider.select((s) => s.servers.where((x) => x.id == rule.serverId).map((x) => x.name).firstOrNull));
    final text = rule.action == RuleAction.tunnel ? (serverName ?? l.activeServer) : actionLabel(l, rule.action);
    final soft = AppText.secondary.copyWith(color: bad ? c.danger : c.inkSecondary);
    final country = rule.country;
    // One run of text, so the line has the row's whole width: two Flexibles in a Row each get half of it, and a short action left
    // the note cut off beside empty space.
    const dot = TextSpan(text: '  ·  ');
    WidgetSpan inline(Widget w, {double end = 4}) =>
        WidgetSpan(alignment: PlaceholderAlignment.middle, child: Padding(padding: EdgeInsetsDirectional.only(end: end), child: w));
    final note = rule.builtin == BuiltinRule.apps.name ? (rule.apps.isEmpty ? l.appsNone : l.appsCount(rule.apps.length)) : rule.note;
    return Text.rich(
      TextSpan(style: soft, children: [
        inline(Icon(actionIcon(rule.action), size: 12, color: tone)),
        TextSpan(text: text, style: fontStyle(12, 600, tone)),
        if (country != null) ...[dot, inline(SprFlagIcon(flagOf(country), size: 14)), TextSpan(text: countryName(l, country))],
        if (rule.progress case final p?) ...[
          // A download in flight says how far it got, in place of the note.
          dot,
          inline(
            SizedBox.square(dimension: 10, child: CircularProgressIndicator(value: p == 0 ? null : p, strokeWidth: 1.5, color: c.accent, backgroundColor: c.hairline)),
            end: p > 0 ? 4 : 0,
          ),
          if (p > 0) TextSpan(text: NumberFormat.percentPattern(l.localeName).format(p)),
        ] else if (note.isNotEmpty) ...[dot, TextSpan(text: note)],
      ]),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _RuleRow extends ConsumerWidget {
  const _RuleRow({required this.rule, required this.handles, this.index});
  final RoutingRule rule;
  final bool handles;

  /// Its place among the rules that can be dragged; null: it can't be (while searching).
  final int? index;

  IconData get _icon => switch (BuiltinRule.of(rule.builtin)) {
        BuiltinRule.ipv6 => LucideIcons.globeLock,
        BuiltinRule.lan => LucideIcons.network,
        BuiltinRule.apps => LucideIcons.layoutGrid,
        BuiltinRule.apple => LucideIcons.apple,
        BuiltinRule.ads => LucideIcons.shieldBan,
        BuiltinRule.threats => LucideIcons.shieldAlert,
        BuiltinRule.country => LucideIcons.earth,
        null => switch (rule.kind) {
            RuleKind.ready => LucideIcons.package,
            RuleKind.url => LucideIcons.link,
            RuleKind.file => LucideIcons.fileText,
            RuleKind.custom || RuleKind.builtin => LucideIcons.listPlus,
          },
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final n = ref.read(rulesProvider.notifier);
    final bad = rule.problem != null && rule.progress == null;
    final own = rule.builtin == null;
    final downloads = ruleDownloads(rule);
    void edit() => showEditRule(context, rule);
    void update() => n.retryDownload(rule.id);
    void delete() => confirmDeleteRule(context, ref, rule.id);
    // A right click (a long press on a phone) opens the actions, and a phone's swipe shows them. Not while a phone is
    // reordering: a drag there moves the rule.
    final acts = !(handles && context.isCompact);
    return SprContextMenu<void>(
      title: ruleTitle(l, rule),
      entries: [
        if (acts) ...[
          SprMenuOption<void>(null, l.edit, icon: LucideIcons.pencil, onTap: edit),
          if (downloads) SprMenuOption<void>(null, l.updateNow, icon: LucideIcons.refreshCw, onTap: update),
          if (own) ...[
            const SprMenuDivider<void>(),
            SprMenuOption<void>(null, l.delete, icon: LucideIcons.trash2, tone: c.danger, tintLabel: true, onTap: delete),
          ],
        ],
      ],
      child: SprSwipeActions(
        actions: [
          if (acts) SprSwipeAction(LucideIcons.pencil, l.edit, c.inkSecondary, edit),
          if (acts && downloads) SprSwipeAction(LucideIcons.refreshCw, l.updateNow, c.accent, update),
          if (acts && own) SprSwipeAction(LucideIcons.trash2, l.delete, c.danger, delete),
        ],
        child: SprPressable(
          behavior: HitTestBehavior.translucent,
          // A wide layout has the switch a pointer away, so a click opens the editor; a phone's tap turns the rule on or off (its
          // editor is in its menu: a long press or a swipe).
          onTap: !context.isCompact ? edit : () => n.setEnabled(rule.id, !rule.enabled),
          builder: (context, hover, _, _) => AnimatedContainer(
            duration: Motion.fast,
            color: hover ? c.hover : Colors.transparent,
            padding: const EdgeInsetsDirectional.fromSTEB(6, 10, 12, 10),
            child: Column(children: [
              Row(children: [
                _HandleSlot(open: handles, index: index),
                SprIconTile(icon: bad ? LucideIcons.triangleAlert : _icon, tone: bad ? c.danger : c.inkSecondary, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  // A rule turned off is dimmed: it is kept, and applies nothing.
                  child: AnimatedOpacity(
                    duration: Motion.fast,
                    opacity: rule.enabled ? 1 : 0.55,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(ruleTitle(l, rule), style: AppText.bodyStrong.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      _ActionLine(rule: rule),
                    ]),
                  ),
                ),
                const SizedBox(width: 8),
                SprSwitch(value: rule.enabled, label: ruleTitle(l, rule), onChanged: (v) => n.setEnabled(rule.id, v)),
                // Edit mode: the rule's editor a click away, sliding in from the end as the handle does from the start.
                _Slide(
                  open: handles,
                  width: Space.tight + (context.isTouch ? context.controls.hit : context.controls.small),
                  atStart: false,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const SizedBox(width: Space.tight),
                    SprRoundButton(icon: LucideIcons.pencil, size: SprSize.small, tooltip: l.edit, onPressed: edit),
                  ]),
                ),
              ]),
              if (bad)
                Padding(
                  padding: EdgeInsetsDirectional.only(top: 8, start: handles ? 72 : 50),
                  child: Row(children: [
                    Expanded(child: Text(failureText(l.downloadFailed, rule.problem), style: AppText.secondary.copyWith(color: c.danger))),
                    SprButton(l.retry, size: SprSize.small, onPressed: () => n.retryDownload(rule.id)),
                  ]),
                ),
            ]),
          ),
      ),
      ),
    );
  }
}

/// Where traffic no rule matches goes: always last, never off, never moved.
class _FinalRow extends ConsumerWidget {
  const _FinalRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final st = ref.watch(rulesProvider);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(6, 12, 12, 12),
      child: Row(children: [
        const _HandleSlot(open: false),
        SprIconTile(icon: LucideIcons.flag, tone: c.inkSecondary, size: 30),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.finalRoute, style: AppText.bodyStrong.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 2),
            Text(l.finalRouteSub, style: AppText.secondary.copyWith(color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
        const SizedBox(width: 8),
        RuleActionMenu(action: st.finalAction, serverId: st.finalServerId, onPick: ref.read(rulesProvider.notifier).setFinal, proxyWord: true),
      ]),
    );
  }
}

/// Direct, Block or a server, as a menu in a capsule tinted by the action: a rule's, in its sheet, and the final route's.
class RuleActionMenu extends ConsumerWidget {
  const RuleActionMenu({super.key, required this.action, required this.serverId, required this.onPick, this.proxyWord = false, this.serversOnly = false});
  final RuleAction action;
  final String? serverId;
  final void Function(RuleAction action, String? serverId) onPick;

  /// The active server is called Proxy (the final route's word for it).
  final bool proxyWord;

  /// Only which server: Direct and Block are chosen beside it.
  final bool serversOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final tone = actionTone(c, action);
    final active = serversOnly ? l.ruleActiveServer : proxyWord ? l.actionTunnel : l.activeServer;
    // Only the servers and their groups, not the pings and the tests that change all the time.
    final (servers, subscriptions) = ref.watch(serversProvider.select((s) => (s.servers, s.subscriptions)));
    final serverName = servers.where((s) => s.id == serverId).map((s) => s.name).firstOrNull;
    final text = action == RuleAction.tunnel ? (serverName ?? active) : actionLabel(l, action);
    return SprMenuButton<String>(
      minWidth: 220,
      title: serversOnly ? l.ruleServer : l.rulesAction,
      onSelected: (v) {
        if (v == 'direct') onPick(RuleAction.direct, null);
        if (v == 'block') onPick(RuleAction.block, null);
        if (v == 'active') onPick(RuleAction.tunnel, null);
        if (v.startsWith('s:')) onPick(RuleAction.tunnel, v.substring(2));
      },
      entries: [
        if (!serversOnly) ...[
          SprMenuOption('direct', l.actionDirect, icon: actionIcon(RuleAction.direct), tone: c.accent, selected: action == RuleAction.direct),
          SprMenuOption('block', l.actionBlock, icon: actionIcon(RuleAction.block), tone: c.danger, selected: action == RuleAction.block),
          const SprMenuDivider(),
        ],
        SprMenuOption('active', active, icon: actionIcon(RuleAction.tunnel), tone: c.success, selected: action == RuleAction.tunnel && serverId == null),
        for (final g in groupServers(servers, subscriptions)) ...[
          SprMenuHeader(g.title ?? l.addedServers),
          for (final s in g.servers) if (canBeNamed(ref, s) || serverId == s.id) SprMenuOption('s:${s.id}', s.name, leading: SprFlagIcon(s.flag, size: 18, cdn: s.cdn), selected: action == RuleAction.tunnel && serverId == s.id),
        ],
      ],
      builder: (context, open, hover) => Container(
        height: 30,
        constraints: const BoxConstraints(maxWidth: 220),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: tone.withValues(alpha: open || hover ? 0.22 : 0.13), borderRadius: BorderRadius.circular(15)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(actionIcon(action), size: 13, color: tone),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: fontStyle(12.5, 600, tone), maxLines: 1, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 2),
          AnimatedRotation(turns: open ? 0.5 : 0, duration: Motion.fast, child: Icon(LucideIcons.chevronDown, size: 14, color: tone)),
        ]),
      ),
    );
  }
}
