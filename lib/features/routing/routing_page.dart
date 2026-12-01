import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../../core/widgets/app_menu.dart';
import '../shared/actions.dart';
import '../../domain/server_groups.dart';
import 'rule_dialogs.dart';

String actionLabel(AppL10n l, RuleAction a) => switch (a) { RuleAction.direct => l.actionDirect, RuleAction.block => l.actionBlock, RuleAction.tunnel => l.actionTunnel, RuleAction.none => l.actionNone };

Color actionTone(AppColors c, RuleAction a) => switch (a) { RuleAction.direct => c.success, RuleAction.block => c.danger, RuleAction.tunnel => c.accent, RuleAction.none => c.inkSecondary };

IconData actionIcon(RuleAction a) => switch (a) { RuleAction.direct => LucideIcons.arrowRight, RuleAction.block => LucideIcons.ban, RuleAction.tunnel => LucideIcons.shield, RuleAction.none => LucideIcons.circleSlash };

class RoutingPage extends ConsumerWidget {
  const RoutingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final st = ref.watch(rulesProvider);
    final q = st.query.trim().toLowerCase();
    final rules = st.rules.where((r) => q.isEmpty || r.name.toLowerCase().contains(q) || r.note.toLowerCase().contains(q)).toList();

    return PageScaffold(
      title: l.routing,
      actions: ToolbarGroup(children: [
        SearchToolbar(value: st.query, onChanged: ref.read(rulesProvider.notifier).setQuery, hint: l.searchRules),
        RoundButton(icon: LucideIcons.waypoints, tooltip: l.testRoute, onPressed: () => showRouteTest(context)),
        RoundButton(icon: LucideIcons.plus, tooltip: l.addRule, solid: true, onPressed: () => showAddRule(context)),
      ]),
      children: [
        const _SwitchCard(),
        const SizedBox(height: 16),
        const _DefaultRouteCard(),
        const SizedBox(height: 16),
        if (st.rules.isEmpty)
          Panel(child: EmptyState(icon: LucideIcons.gitBranch, title: l.routingEmptyTitle, message: l.routingEmptyMsg, action: l.addRule, onAction: () => showAddRule(context)))
        else if (rules.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text(l.noRulesMatch, style: AppText.body.copyWith(color: c.inkSecondary))))
        else
          AnimatedOpacity(
            duration: kMed,
            opacity: st.routingOn ? 1 : 0.45,
            child: IgnorePointer(
              ignoring: !st.routingOn,
              child: Panel(
                child: Column(children: [
                  for (var i = 0; i < rules.length; i++) ...[if (i > 0) const Hairline(indent: 60), _RuleRow(rule: rules[i])],
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

/// The Routing switch with the profile menu.
class _SwitchCard extends ConsumerWidget {
  const _SwitchCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final st = ref.watch(rulesProvider);
    final on = st.routingOn;
    final profile = st.profiles.firstWhere((p) => p.id == st.profileId);
    return Panel(
      child: Pressable(
        onTap: () => setRoutingConfirmed(context, ref, !on),
        builder: (_, _, _, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            AnimatedContainer(
              duration: kMed,
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: on ? LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(c.violet, Colors.white, 0.18)!, c.violet]) : null,
                color: on ? null : c.control,
                boxShadow: on ? [BoxShadow(color: c.violet.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))] : null,
              ),
              child: Icon(LucideIcons.gitBranch, size: 20, color: on ? Colors.white : c.inkSecondary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.routing, style: AppText.heading.copyWith(color: c.ink)),
                Text(l.routingSwitchSub, style: AppText.secondary.copyWith(color: c.inkSecondary)),
              ]),
            ),
            SelectMenu<String>(
              options: [for (final p in st.profiles) p.id],
              selected: profile.id,
              label: (id) => st.profiles.firstWhere((p) => p.id == id).name,
              leading: Icon(LucideIcons.layers, size: 14, color: c.inkSecondary),
              onChanged: (id) async {
                if (id == st.profileId) return;
                if (ref.read(prefsProvider).get(K.confirmProfile)) {
                  final r = await showConfirm(context, title: l.confirmProfileTitle, message: l.confirmProfileMsg, confirmLabel: l.change, offerDontAsk: true);
                  if (!r.ok || !context.mounted) return;
                  if (r.dontAskAgain) ref.setPref(K.confirmProfile, false);
                }
                ref.read(rulesProvider.notifier).setProfile(id);
              },
              footer: [
                const MenuDivider<String>(),
                MenuOption<String>(null, l.newProfile, icon: LucideIcons.plus, tone: c.accent, onTap: () => showNewProfile(context, ref)),
              ],
            ),
            const SizedBox(width: 12),
            AppSwitch(value: on, label: l.routing, onChanged: (v) => setRoutingConfirmed(context, ref, v)),
          ]),
        ),
      ),
    );
  }
}

class _DefaultRouteCard extends ConsumerWidget {
  const _DefaultRouteCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final st = ref.watch(rulesProvider);
    final n = ref.read(rulesProvider.notifier);
    final menu = _ActionMenu(action: st.defaultAction, serverId: st.defaultServerId, allowNone: false, onPick: (a, id) => n.setDefault(a, serverId: id));
    final head = Row(children: [
      IconTile(icon: LucideIcons.signpost, tone: c.violet, size: 40),
      const SizedBox(width: 16),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.defaultRoute, style: AppText.heading.copyWith(color: c.ink)),
          Text(l.defaultRouteSub, style: AppText.secondary.copyWith(color: c.inkSecondary)),
        ]),
      ),
    ]);
    return Panel(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(builder: (context, box) {
          // A phone: the choice goes under the title, full width.
          if (box.maxWidth < 560) {
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              head,
              const SizedBox(height: 12),
              Align(alignment: AlignmentDirectional.centerStart, child: menu),
            ]);
          }
          return Row(children: [Expanded(child: head), const SizedBox(width: 12), menu]);
        }),
      ),
    );
  }
}

class _RuleRow extends ConsumerWidget {
  const _RuleRow({required this.rule});
  final RoutingRule rule;

  IconData get _icon => switch (rule.kind) {
        RuleKind.ready => LucideIcons.package,
        RuleKind.url => LucideIcons.link,
        RuleKind.file => LucideIcons.fileText,
        RuleKind.custom => LucideIcons.listPlus,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final n = ref.read(rulesProvider.notifier);
    final bad = rule.problem != null;
    return Pressable(
      behavior: HitTestBehavior.translucent,
      builder: (context, hover, _, _) => AnimatedContainer(
        duration: kFast,
        color: hover ? c.hover : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(children: [
          LayoutBuilder(builder: (context, box) {
            final phone = box.maxWidth < 520;
            final menu = _ActionMenu(action: rule.action, serverId: rule.serverId, onPick: (a, id) => n.setAction(rule.id, a, serverId: id));
            final more = AppMenuButton<String>(
              minWidth: 170,
              onSelected: (v) {
                switch (v) {
                  case 'edit':
                    showAddRule(context, editing: rule);
                  case 'update':
                    n.retryDownload(rule.id);
                  case 'delete':
                    showConfirm(context, title: l.deleteRuleTitle, message: l.deleteRuleMsg, confirmLabel: l.delete, destructive: true).then((r) {
                      if (r.ok) n.remove(rule.id);
                    });
                }
              },
              entries: [
                MenuOption<String>('edit', l.editRule, icon: LucideIcons.pencil),
                if (rule.kind == RuleKind.url || rule.kind == RuleKind.ready) MenuOption<String>('update', l.updateNow, icon: LucideIcons.refreshCw),
                MenuOption<String>('delete', l.deleteRule, icon: LucideIcons.trash2, tone: c.danger, tintLabel: true),
              ],
              builder: (context, open, hover) => Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(shape: BoxShape.circle, color: open || hover ? c.hover : Colors.transparent),
                child: Icon(LucideIcons.ellipsis, size: 17, color: c.inkSecondary),
              ),
            );
            final title = Row(children: [
              IconTile(icon: bad ? LucideIcons.triangleAlert : _icon, tone: bad ? c.danger : c.inkSecondary, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(rule.name, style: AppText.bodyStrong.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 1),
                  Text(rule.note, style: AppText.secondary.copyWith(color: bad ? c.danger : c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
            ]);
            // A phone: the action goes under the name instead of squeezing it.
            if (phone) {
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Expanded(child: title), more]),
                Padding(padding: const EdgeInsetsDirectional.only(start: 44, top: 2), child: menu),
              ]);
            }
            return Row(children: [Expanded(child: title), const SizedBox(width: 8), menu, const SizedBox(width: 6), more]);
          }),
          if (bad)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 44),
              child: Row(children: [
                Expanded(child: Text(rule.problem!, style: AppText.secondary.copyWith(color: c.danger))),
                AppButton(l.retry, compact: true, onPressed: () => n.retryDownload(rule.id)),
              ]),
            ),
        ]),
      ),
    );
  }
}

/// Direct, Block or a server, as a menu in a capsule tinted by the action (a rule's, or the default route's, which has no "none").
class _ActionMenu extends ConsumerWidget {
  const _ActionMenu({required this.action, required this.serverId, required this.onPick, this.allowNone = true});
  final RuleAction action;
  final String? serverId;
  final bool allowNone;
  final void Function(RuleAction action, String? serverId) onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final tone = actionTone(c, action);
    // Only the servers and their groups, not the pings and the tests that change all the time.
    final (servers, subscriptions) = ref.watch(serversProvider.select((s) => (s.servers, s.subscriptions)));
    final serverName = servers.where((s) => s.id == serverId).map((s) => s.name).firstOrNull;
    final text = action == RuleAction.tunnel ? (serverName ?? l.activeServer) : actionLabel(l, action);
    return AppMenuButton<String>(
      minWidth: 220,
      onSelected: (v) {
        if (v == 'none') onPick(RuleAction.none, null);
        if (v == 'direct') onPick(RuleAction.direct, null);
        if (v == 'block') onPick(RuleAction.block, null);
        if (v == 'active') onPick(RuleAction.tunnel, null);
        if (v.startsWith('s:')) onPick(RuleAction.tunnel, v.substring(2));
      },
      entries: [
        if (allowNone) MenuOption('none', l.actionNone, icon: LucideIcons.circleSlash, tone: c.inkSecondary, selected: action == RuleAction.none),
        MenuOption('direct', l.actionDirect, icon: LucideIcons.arrowRight, tone: c.success, selected: action == RuleAction.direct),
        MenuOption('block', l.actionBlock, icon: LucideIcons.ban, tone: c.danger, selected: action == RuleAction.block),
        const MenuDivider(),
        MenuOption('active', l.activeServer, icon: LucideIcons.shield, tone: c.accent, selected: action == RuleAction.tunnel && serverId == null),
        for (final g in groupServers(servers, subscriptions)) ...[
          MenuHeader(g.title ?? l.addedServers),
          for (final s in g.servers) MenuOption('s:${s.id}', s.name, leading: Text(s.flag), selected: action == RuleAction.tunnel && serverId == s.id),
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
          AnimatedRotation(turns: open ? 0.5 : 0, duration: kFast, child: Icon(LucideIcons.chevronDown, size: 14, color: tone)),
        ]),
      ),
    );
  }
}
