import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart' show MenuDivider, MenuOption;
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../domain/snapshot_builder.dart' show autoMembers, autoMinServers;
import '../../l10n/app_localizations.dart';
import '../../state/latency.dart';
import '../../state/servers.dart';
import '../../state/services.dart';
import '../../store/database.dart' as db;
import '../../store/repository.dart' show AutoModeWithServers, StoreError;
import 'server_dialogs.dart' show Labeled;

/// The icon of Auto: on its row, and on the servers in its active set.
const autoIcon = LucideIcons.sparkles;

/// The pref value of a group's Auto row: '-' is the servers with no subscription.
String autoKey(String? groupId) => groupId ?? '-';

String _modeName(AppL10n l, db.AutoMode m) => !m.builtin
    ? m.name
    : switch (m.strategy) {
        'stable' => l.autoModeStable,
        'gaming' => l.autoModeGaming,
        'first_alive' => l.autoModeFirstAlive,
        'round_robin' => l.autoModeRoundRobin,
        'consistent_hash' => l.autoModeConsistentHash,
        'sticky' => l.autoModeSticky,
        _ => l.autoModeFastest,
      };

String _strategyName(AppL10n l, String s) => switch (s) {
      'stable' => l.autoModeStable,
      'gaming' => l.autoModeGaming,
      'first_alive' => l.autoModeFirstAlive,
      'round_robin' => l.autoModeRoundRobin,
      'consistent_hash' => l.autoModeConsistentHash,
      'sticky' => l.autoModeSticky,
      _ => l.autoModeFastest,
    };

String _strategyDesc(AppL10n l, String s) => switch (s) {
      'stable' => l.autoModeStableDesc,
      'gaming' => l.autoModeGamingDesc,
      'first_alive' => l.autoModeFirstAliveDesc,
      'round_robin' => l.autoModeRoundRobinDesc,
      'consistent_hash' => l.autoModeConsistentHashDesc,
      'sticky' => l.autoModeStickyDesc,
      _ => l.autoModeFastestDesc,
    };

const _strategies = ['fastest', 'stable', 'gaming', 'first_alive', 'round_robin', 'consistent_hash', 'sticky'];
bool _perConnection(String s) => s == 'round_robin' || s == 'consistent_hash' || s == 'sticky';

/// Whether a group has enough servers Auto can use to show its row.
bool autoEligible(Iterable<db.Server> all, String? groupId) => autoMembers(all, groupId).length >= autoMinServers;

/// The Auto row at the top of a group: selecting it hands the group to Auto, the dropdown picks its mode, the info button says how it works.
class AutoRow extends ConsumerWidget {
  const AutoRow({super.key, required this.groupId});
  final String? groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = AppL10n.of(context);
    final key = autoKey(groupId);
    final selected = ref.watch(serversProvider.select((s) => s.autoGroup == key));
    final checking = ref.watch(serversProvider.select((s) => s.autoChecking));
    final current = ref.watch(effectiveServerIdProvider);
    final servers = ref.watch(serversProvider.select((s) => s.servers));
    final ms = ref.watch(serversProvider.select((s) => s.pings[current]));
    final pooled = ref.watch(syncProvider.select((s) => s.status?.hasAuto() == true && s.status!.auto.pooled));
    final spread = ref.watch(serversProvider.select((s) => s.autoActive.length));
    final none = ref.watch(syncProvider.select((s) => s.status?.hasAuto() == true && s.status!.auto.note == 'none_answered'));
    final all = ref.watch(autoModeRowsProvider).value ?? const <AutoModeWithServers>[];
    final modes = [for (final m in all) if (m.mode.groupId == groupId) m];
    final chosen = modes.where((m) => m.mode.chosen).firstOrNull ?? modes.firstOrNull;
    final name = servers.where((s) => s.id == current).firstOrNull?.name ?? '';
    final phone = context.isCompact;
    final sub = !selected
        ? (chosen == null ? l.autoIdle : _strategyDesc(l, chosen.mode.strategy))
        : none
            ? l.autoNoneAnswered(name)
            : checking && name.isEmpty
                ? l.autoTesting
                : pooled
                    ? l.autoSpreading(spread)
                    : '${l.autoUsing(name)}${ms == null ? '' : ' · $ms ms'}';
    return Pressable(
      onTap: () => ref.read(serversProvider.notifier).selectAuto(groupId),
      semanticLabel: l.autoName,
      builder: (context, hover, pressed, focused) => AnimatedContainer(
        duration: kFast,
        color: selected ? c.accent.withValues(alpha: 0.07) : (hover ? c.hover : Colors.transparent),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            _Mark(active: selected, onTap: () => ref.read(serversProvider.notifier).selectAuto(groupId)),
            const SizedBox(width: 8),
            SizedBox(width: 23, child: Icon(autoIcon, size: 18, color: selected ? c.accent : c.inkSecondary)),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.autoName, style: AppText.bodyStrong.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 1),
                  Text(sub, style: AppText.secondary.copyWith(color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (chosen != null) _ModeMenu(groupId: groupId, modes: modes, chosen: chosen, phone: phone),
            const SizedBox(width: 4),
            RoundButton(icon: LucideIcons.info, size: 28, tooltip: l.autoInfoTip, onPressed: () => showAppDialog<void>(context, (_) => const _AutoInfoDialog())),
          ],
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.active, required this.onTap});
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      semanticLabel: AppL10n.of(context).autoName,
      builder: (_, hover, _, _) => AnimatedContainer(
        duration: kFast,
        width: 16,
        height: 16,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: active ? c.accent : (hover ? c.inkSecondary : c.hairline), width: 1.6)),
        child: active ? Center(child: Container(width: 8, height: 8, decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))) : null,
      ),
    );
  }
}

class _ModeMenu extends ConsumerWidget {
  const _ModeMenu({required this.groupId, required this.modes, required this.chosen, required this.phone});
  final String? groupId;
  final List<AutoModeWithServers> modes;
  final AutoModeWithServers chosen;
  final bool phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    const create = '\u0000new';
    final repo = ref.read(repoProvider);
    final byId = {for (final m in modes) m.mode.id: m};
    return SelectMenu<String>(
      compactIcon: LucideIcons.slidersHorizontal,
      title: l.autoName,
      width: phone ? null : 150,
      options: [for (final m in modes) m.mode.id, create],
      selected: chosen.mode.id,
      label: (v) => v == create ? l.autoModeNew : _modeName(l, byId[v]!.mode),
      subtitleOf: (v) => v == create ? null : _strategyDesc(l, byId[v]!.mode.strategy),
      decorate: (v) => v == create ? (icon: LucideIcons.plus, tone: c.accent) : null,
      onChanged: (v) {
        if (v == create) {
          showAutoModeDialog(context, groupId: groupId);
        } else {
          repo.chooseAutoMode(v);
        }
      },
      footer: [
        const MenuDivider<String>(),
        if (!chosen.mode.builtin)
          MenuOption<String>(null, l.autoModeEdit, icon: LucideIcons.pencil, onTap: () => showAutoModeDialog(context, groupId: groupId, editing: chosen)),
        MenuOption<String>(null, l.autoModeDuplicate, icon: LucideIcons.copy, onTap: () => showAutoModeDialog(context, groupId: groupId, copyOf: chosen)),
        if (!chosen.mode.builtin)
          MenuOption<String>(null, l.autoModeDelete, icon: LucideIcons.trash2, tone: c.danger, tintLabel: true, onTap: () => repo.removeAutoMode(chosen.mode.id)),
      ],
    );
  }
}

/// A server in Auto's active set wears this: the best few Auto keeps ready and checks often.
class AutoActiveMark extends StatelessWidget {
  const AutoActiveMark({super.key, this.inUse = false});

  /// The server Auto is on now: green.
  final bool inUse;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tooltip(
      message: AppL10n.of(context).autoActiveTip,
      child: Padding(padding: const EdgeInsetsDirectional.only(start: 6, end: 8), child: Icon(autoIcon, size: 14, color: inUse ? c.success : c.accent)),
    );
  }
}

class _AutoInfoDialog extends StatelessWidget {
  const _AutoInfoDialog();

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return AppDialog(
      title: l.autoInfoTitle,
      width: 460,
      actions: [AppButton(l.close, kind: ButtonKind.solid, onPressed: () => Navigator.pop(context))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final s in _strategies)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text.rich(TextSpan(children: [
                TextSpan(text: '${_strategyName(l, s)}  ', style: AppText.bodyStrong.copyWith(color: c.ink)),
                TextSpan(text: _strategyDesc(l, s), style: AppText.body.copyWith(color: c.inkSecondary)),
              ])),
            ),
          const SizedBox(height: 8),
          Text(l.autoInfoBody, style: AppText.body.copyWith(color: c.ink)),
        ],
      ),
    );
  }
}

/// Makes, edits or copies a custom mode of a group. Built-in modes are never edited: they are copied.
Future<void> showAutoModeDialog(BuildContext context, {required String? groupId, AutoModeWithServers? editing, AutoModeWithServers? copyOf}) =>
    showAppDialog<void>(context, (_) => _AutoModeDialog(groupId: groupId, editing: editing, copyOf: copyOf));

class _AutoModeDialog extends ConsumerStatefulWidget {
  const _AutoModeDialog({required this.groupId, this.editing, this.copyOf});
  final String? groupId;
  final AutoModeWithServers? editing, copyOf;
  @override
  ConsumerState<_AutoModeDialog> createState() => _AutoModeDialogState();
}

class _AutoModeDialogState extends ConsumerState<_AutoModeDialog> {
  final _name = TextEditingController();
  var _strategy = 'fastest';
  var _active = 5, _tolMs = 30, _tolPct = 20, _minStay = 60, _interval = 0, _jitter = 2, _switches = 6, _ttl = 0;
  var _subset = false;
  final _chosen = <String>{};
  String? _error;

  @override
  void initState() {
    super.initState();
    final src = widget.editing ?? widget.copyOf;
    if (src != null) {
      final m = src.mode;
      _strategy = m.strategy;
      _active = m.activeCount;
      _tolMs = m.toleranceMs;
      _tolPct = m.tolerancePct;
      _minStay = m.minStayS;
      _interval = m.intervalS;
      _jitter = m.jitterWeight;
      _switches = m.maxSwitches;
      _ttl = m.stickyTtlS;
      _subset = m.hasSubset;
      _chosen.addAll(src.servers);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_name.text.isEmpty) {
      final l = AppL10n.of(context);
      final src = widget.editing ?? widget.copyOf;
      if (widget.editing != null) {
        _name.text = widget.editing!.mode.name;
      } else if (src != null) {
        _name.text = l.autoModeCopy(_modeName(l, src.mode));
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppL10n.of(context);
    if (_subset && _chosen.length < 2) {
      setState(() => _error = l.autoModeNeedsTwo);
      return;
    }
    try {
      final id = await ref.read(repoProvider).saveAutoMode(
            id: widget.editing?.mode.id,
            groupId: widget.groupId,
            name: _name.text,
            strategy: _strategy,
            activeCount: _active,
            toleranceMs: _tolMs,
            tolerancePct: _tolPct,
            minStayS: _minStay,
            intervalS: _interval,
            jitterWeight: _jitter,
            maxSwitches: _switches,
            stickyTtlS: _strategy == 'sticky' ? _ttl : 0,
            servers: _subset ? _chosen : null,
          );
      // A new mode is the one the group uses from now on.
      if (widget.editing == null) await ref.read(repoProvider).chooseAutoMode(id);
      if (mounted) Navigator.pop(context);
    } on StoreError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Widget _pick(String label, List<int> options, int value, ValueChanged<int> set, String Function(int) text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppText.body.copyWith(color: context.c.ink))),
            SelectMenu<int>(options: {...options, value}.toList()..sort(), selected: value, label: text, onChanged: (v) => setState(() => set(v))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final all = ref.watch(serverRowsProvider).value ?? const <db.Server>[];
    final members = autoMembers(all, widget.groupId);
    // Frequent tests are the one setting that costs the person something outside the app.
    final risky = (_interval != 0 && _interval < 120 && _strategy != 'gaming') || _active > 8;
    return AppDialog(
      title: widget.editing == null ? l.autoModeNewTitle : l.autoModeEditTitle,
      width: 520,
      actions: [
        AppButton(l.cancel, onPressed: () => Navigator.pop(context)),
        AppButton(l.save, kind: ButtonKind.solid, onPressed: _name.text.trim().isEmpty ? null : _save),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Labeled(l.autoModeName, AppField(controller: _name, hint: l.autoModeNameHint, onChanged: (_) => setState(() {}))),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(child: Text(l.autoModeStrategy, style: AppText.body.copyWith(color: c.ink))),
                SelectMenu<String>(
                  options: _strategies,
                  selected: _strategy,
                  label: (v) => _strategyName(l, v),
                  subtitleOf: (v) => _strategyDesc(l, v),
                  onChanged: (v) => setState(() => _strategy = v),
                ),
              ],
            ),
          ),
          _pick(l.autoModeActive, const [3, 5, 8, 12, 16], _active, (v) => _active = v, (v) => '$v'),
          if (_strategy == 'sticky')
            _pick(l.autoModeStickyTtl, const [0, 60, 300, 600, 1800, 3600], _ttl, (v) => _ttl = v, (v) => v == 0 ? l.autoModeIntervalDefault : (v < 3600 ? l.minutesN(v ~/ 60) : l.hoursN(v ~/ 3600))),
          if (_strategy == 'fastest' || _strategy == 'gaming') ...[
            _pick(l.autoModeTolMs, const [10, 20, 30, 50, 100, 200], _tolMs, (v) => _tolMs = v, l.msN),
            _pick(l.autoModeTolPct, const [10, 20, 30, 50], _tolPct, (v) => _tolPct = v, (v) => '$v%'),
            _pick(l.autoModeMinStay, const [30, 60, 120, 300, 600], _minStay, (v) => _minStay = v, (v) => v < 60 ? l.secondsN(v) : l.minutesN(v ~/ 60)),
            _pick(l.autoModeMaxSwitches, const [2, 6, 12, 30], _switches, (v) => _switches = v, (v) => '$v'),
          ],
          if (_strategy == 'gaming') _pick(l.autoModeJitter, const [1, 2, 3, 5], _jitter, (v) => _jitter = v, (v) => '×$v'),
          _pick(l.autoModeInterval, const [0, 60, 300, 600, 1800, 3600], _interval, (v) => _interval = v,
              (v) => v == 0 ? l.autoModeIntervalDefault : (v < 60 ? l.secondsN(v) : (v < 3600 ? l.minutesN(v ~/ 60) : l.hoursN(v ~/ 3600)))),
          if (_perConnection(_strategy))
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.autoModePerConnectionNote, style: AppText.secondary.copyWith(color: c.inkSecondary))),
          if (risky)
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.autoModeRisk, style: AppText.secondary.copyWith(color: c.warning))),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: Text(l.autoModeServers, style: AppText.body.copyWith(color: c.ink))),
              SelectMenu<bool>(options: const [false, true], selected: _subset, label: (v) => v ? l.autoModeSubset : l.autoModeWhole, onChanged: (v) => setState(() => _subset = v)),
            ],
          ),
          if (_subset)
            for (final s in members)
              Pressable(
                onTap: () => setState(() => _chosen.contains(s.id) ? _chosen.remove(s.id) : _chosen.add(s.id)),
                builder: (_, hover, _, _) => Container(
                  color: hover ? c.hover : Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Row(children: [AppCheck(value: _chosen.contains(s.id)), const SizedBox(width: 12), Expanded(child: Text(s.name, style: AppText.body.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis))]),
                ),
              ),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: AppText.secondary.copyWith(color: c.danger))),
        ],
      ),
    );
  }
}
