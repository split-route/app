import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart' show SprContextMenu, SprMenuAction;
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../domain/snapshot_builder.dart' show autoDefaultIntervalS, autoDefaultStickyTtlS, autoMembers, autoMinServers;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart' show Phase;
import '../../state/app_state.dart' show connectionProvider;
import '../../state/prefs.dart';
import '../../state/servers.dart';
import '../../state/services.dart';
import '../../store/database.dart' as db;
import '../../store/repository.dart' show AutoModeWithServers, StoreError;
import 'server_dialogs.dart' show Labeled;

/// The icon of Auto: on its row, and on the servers in its active set.
const autoIcon = LucideIcons.sparkles;

/// The pref value of a group's Auto row: '-' is the servers with no subscription.
String autoKey(String? groupId) => groupId ?? '-';

/// The name of a mode as the menus show it.
String autoModeLabel(AppL10n l, db.AutoMode m) => _modeName(l, m);

String _modeName(AppL10n l, db.AutoMode m) => !m.builtin
    ? m.name
    : switch (m.strategy) {
        'stable' => l.autoModeStable,
        'gaming' => l.autoModeGaming,
        'speed' => l.autoModeSpeed,
        'first_alive' => l.autoModeFirstAlive,
        'round_robin' => l.autoModeRoundRobin,
        'sticky' => l.autoModeSticky,
        _ => l.autoModeFastest,
      };

String _strategyName(AppL10n l, String s) => switch (s) {
      'stable' => l.autoModeStable,
      'gaming' => l.autoModeGaming,
      'speed' => l.autoModeSpeed,
      'first_alive' => l.autoModeFirstAlive,
      'round_robin' => l.autoModeRoundRobin,
      'sticky' => l.autoModeSticky,
      _ => l.autoModeFastest,
    };

String _strategyDesc(AppL10n l, String s) => switch (s) {
      'stable' => l.autoModeStableDesc,
      'gaming' => l.autoModeGamingDesc,
      'speed' => l.autoModeSpeedDesc,
      'first_alive' => l.autoModeFirstAliveDesc,
      'round_robin' => l.autoModeRoundRobinDesc,
      'sticky' => l.autoModeStickyDesc,
      _ => l.autoModeFastestDesc,
    };

/// The one-line text of a strategy in the menus; the info dialog has the full one.
String _strategyShort(AppL10n l, String s) => switch (s) {
      'sticky' => l.autoModeStickyShort,
      'round_robin' => l.autoModeRoundRobinShort,
      'first_alive' => l.autoModeFirstAliveShort,
      'gaming' => l.autoModeGamingShort,
      'speed' => l.autoModeSpeedShort,
      'stable' => l.autoModeStableDesc,
      _ => l.autoModeFastestShort,
    };

IconData _strategyIcon(String s) => switch (s) {
      'sticky' => LucideIcons.scale,
      'round_robin' => LucideIcons.repeat,
      'first_alive' => LucideIcons.lifeBuoy,
      'gaming' => LucideIcons.gamepad2,
      'speed' => LucideIcons.gauge,
      'stable' => LucideIcons.anchor,
      _ => LucideIcons.zap,
    };

/// What Auto offers, the first being the default. A custom mode made before 'stable' left the list still works and keeps its name.
const _strategies = ['sticky', 'round_robin', 'fastest', 'first_alive', 'gaming', 'speed'];
bool _perConnection(String s) => s == 'round_robin' || s == 'sticky';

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
    // Auto's own color: gold, a shade darker on a light surface to stay readable.
    final dark = Theme.of(context).brightness == Brightness.dark;
    final gold = dark ? const Color(0xFFE9B949) : const Color(0xFFA87408);
    // The subtitle: the same gold, muted.
    final goldDim = dark ? const Color(0xFFA68C52) : const Color(0xFF8A6D2A);
    final key = autoKey(groupId);
    final selected = ref.watch(serversProvider.select((s) => s.autoGroup == key));
    final checking = ref.watch(serversProvider.select((s) => s.autoChecking));
    final on = ref.watch(connectionProvider.select((c) => c.phase == Phase.on));
    // The server Auto is on, as the core reports it (always one of the group's): none while the connection is off, when the pick of
    // another group or an earlier session would show instead.
    final current = !on ? '' : ref.watch(syncProvider.select((s) => s.status?.hasAuto() == true ? s.status!.auto.current : ''));
    final servers = ref.watch(serversProvider.select((s) => s.servers));
    final ms = ref.watch(serversProvider.select((s) => s.pings[current]));
    final kbps = !on ? 0 : ref.watch(syncProvider.select((s) => s.status?.hasAuto() == true ? s.status!.auto.speeds[current] ?? 0 : 0));
    final unit = ref.pref(K.speedUnit) == 'bytes' ? SpeedUnit.bytes : SpeedUnit.bits;
    final pooled = ref.watch(syncProvider.select((s) => s.status?.hasAuto() == true && s.status!.auto.pooled));
    final spread = ref.watch(serversProvider.select((s) => s.autoActive.length));
    final none = ref.watch(syncProvider.select((s) => s.status?.hasAuto() == true && s.status!.auto.note == 'none_answered'));
    final all = ref.watch(autoModeRowsProvider).value ?? const <AutoModeWithServers>[];
    final modes = [for (final m in all) if (m.mode.subscriptionId == groupId) m];
    final chosen = modes.where((m) => m.mode.chosen).firstOrNull ?? modes.firstOrNull;
    final name = servers.where((s) => s.id == current).firstOrNull?.name ?? '';
    final phone = context.isCompact;
    // A group has no modes until it is given them: without this the row has no options (the mode button) until Auto was selected once.
    if (chosen == null && ref.watch(autoModeRowsProvider).hasValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(repoProvider).ensureAutoModes(groupId));
    }
    final sub = !selected || !on
        ? (chosen == null ? l.autoIdle : _strategyShort(l, chosen.mode.strategy))
        : none
            ? l.autoNoneAnswered(name)
            : checking && name.isEmpty
                ? l.autoTesting
                : pooled && spread == 0
                    ? l.autoTesting
                    : pooled && spread > 1
                        ? l.autoSpreading(spread)
                        : '${l.autoUsing(name)}${ms == null ? '' : ' · $ms ms'}${kbps == 0 ? '' : ' · ${speedText(kbps * 125, unit)}'}';
    final menu = chosen == null ? null : _modeMenu(context, ref, groupId: groupId, modes: modes, chosen: chosen);
    // A right click (a long press on a phone) opens the modes, as the menu on the row does.
    return SprContextMenu<String>(
      entries: menu?.menuEntries ?? const [],
      title: l.autoName,
      onSelected: menu?.onChanged,
      sheetAction: menu?.sheetAction,
      menuWidth: 320,
      child: SprPressable(
        onTap: () => ref.read(serversProvider.notifier).selectAuto(groupId),
        semanticLabel: l.autoName,
        builder: (context, hover, pressed, focused) => AnimatedContainer(
          duration: kFast,
          color: selected ? c.accent.withValues(alpha: hover ? 0.16 : 0.12) : (hover ? c.hover : Colors.transparent), // as a selected server's row
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              _Mark(active: selected, onTap: () => ref.read(serversProvider.notifier).selectAuto(groupId)),
              const SizedBox(width: 8),
              SizedBox(width: 27, child: Icon(autoIcon, size: 18, color: gold)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.autoName, style: AppText.bodyStrong.copyWith(color: gold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 1),
                    Text(sub, style: AppText.secondary.copyWith(color: goldDim), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              ?menu,
              // A phone has the info button in its mode sheet's corner instead.
              if (!phone || chosen == null) ...[
                const SizedBox(width: 4),
                SprRoundButton(icon: LucideIcons.info, size: 28, tooltip: l.autoInfoTip, onPressed: () => showAppDialog<void>(context, (_) => const _AutoInfoDialog())),
              ],
            ],
          ),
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
    return SprPressable(
      onTap: onTap,
      semanticLabel: AppL10n.of(context).autoName,
      builder: (_, hover, _, _) => AnimatedContainer(
        duration: kFast,
        width: 16,
        height: 16,
        decoration: BoxDecoration(shape: BoxShape.circle, // The same colors as a server row's radio.
        border: Border.all(color: active ? c.accent : (hover ? c.accent.withValues(alpha: 0.7) : c.inkSecondary.withValues(alpha: 0.45)), width: 1.4)),
        child: active ? Center(child: Container(width: 10, height: 10, decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))) : null,
      ),
    );
  }
}

/// The modes, as a menu on the row (an icon on a phone); a right click or long press on the row opens the same one.
SprSelect<String> _modeMenu(BuildContext context, WidgetRef ref, {required String? groupId, required List<AutoModeWithServers> modes, required AutoModeWithServers chosen}) {
  final l = AppL10n.of(context);
  final c = context.c;
  const create = '\u0000new';
  final repo = ref.read(repoProvider);
  final byId = {for (final m in modes) m.mode.id: m};
  return SprSelect<String>(
    compactIcon: LucideIcons.slidersHorizontal,
    title: l.autoName,
    sheetAction: (sheet) => SprRoundButton(icon: LucideIcons.info, size: 28, tooltip: l.autoInfoTip, onPressed: () => showAppDialog<void>(sheet, (_) => const _AutoInfoDialog())),
    menuWidth: 320,
    options: [for (final m in modes) m.mode.id, create],
    selected: chosen.mode.id,
    label: (v) => v == create ? l.autoModeNew : _modeName(l, byId[v]!.mode),
    subtitleOf: (v) => v == create ? null : _strategyShort(l, byId[v]!.mode.strategy),
    decorate: (v) => v == create ? (icon: LucideIcons.plus, tone: c.accent) : (icon: byId[v]!.mode.builtin ? _strategyIcon(byId[v]!.mode.strategy) : LucideIcons.slidersHorizontal, tone: c.inkSecondary),
    onChanged: (v) {
      if (v == create) {
        showAutoModeDialog(context, groupId: groupId);
      } else {
        repo.chooseAutoMode(v);
      }
    },
    // Each mode's own: duplicate for any, then edit and delete for the person's. Duplicate first, so it lines up down the list.
    actionsOf: (v) {
      if (v == create) return const [];
      final m = byId[v]!;
      return [
        SprMenuAction(LucideIcons.copy, l.duplicate, () => showAutoModeDialog(context, groupId: groupId, copyOf: m)),
        if (!m.mode.builtin) SprMenuAction(LucideIcons.pencil, l.edit, () => showAutoModeDialog(context, groupId: groupId, editing: m)),
        if (!m.mode.builtin) SprMenuAction(LucideIcons.trash2, l.delete, () => repo.removeAutoMode(m.mode.id), tone: c.danger),
      ];
    },
  );
}

class _AutoInfoDialog extends StatelessWidget {
  const _AutoInfoDialog();

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return SprDialog(
      title: l.autoInfoTitle,
      width: 460,
      actions: [SprButton(l.close, kind: SprButtonKind.solid, onPressed: () => Navigator.pop(context))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.autoInfoBody, style: AppText.body.copyWith(color: c.ink)),
          const SizedBox(height: 16),
          for (final s in _strategies)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text.rich(TextSpan(children: [
                TextSpan(text: '${_strategyName(l, s)}  ', style: AppText.bodyStrong.copyWith(color: c.ink)),
                TextSpan(text: _strategyDesc(l, s), style: AppText.body.copyWith(color: c.inkSecondary)),
              ])),
            ),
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
  var _strategy = 'sticky';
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

  /// 0 stands for the default, whose own number leaves the list so it is not offered twice.
  List<int> _withDefault(List<int> options, int def) => [0, ...options.where((o) => o != def)];

  String _duration(AppL10n l, int s, {required bool isDefault}) {
    final text = s < 60 ? l.secondsN(s) : (s < 3600 ? l.minutesN(s ~/ 60) : l.hoursN(s ~/ 3600));
    return isDefault ? l.valueDefault(text) : text;
  }

  Widget _pick(String label, List<int> options, int value, ValueChanged<int> set, String Function(int) text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppText.body.copyWith(color: context.c.ink))),
            SprSelect<int>(options: {...options, value}.toList()..sort(), selected: value, label: text, onChanged: (v) => setState(() => set(v))),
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
    return SprDialog(
      title: widget.editing == null ? l.autoModeNewTitle : l.autoModeEditTitle,
      width: 520,
      actions: [
        SprButton(l.cancel, onPressed: () => Navigator.pop(context)),
        SprButton(l.save, kind: SprButtonKind.solid, onPressed: _name.text.trim().isEmpty ? null : _save),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Labeled(l.autoModeName, SprTextField(controller: _name, hint: l.autoModeNameHint, onChanged: (_) => setState(() {}))),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(child: Text(l.autoModeStrategy, style: AppText.body.copyWith(color: c.ink))),
                SprSelect<String>(
                  menuWidth: 320,
                  options: [..._strategies, if (!_strategies.contains(_strategy)) _strategy],
                  selected: _strategy,
                  label: (v) => _strategyName(l, v),
                  subtitleOf: (v) => _strategyShort(l, v),
                  decorate: (v) => (icon: _strategyIcon(v), tone: c.inkSecondary),
                  onChanged: (v) => setState(() {
                    _strategy = v;
                    // The service never downloads more often than every ten minutes.
                    if (v == 'speed' && _interval < 600) _interval = 0;
                  }),
                ),
              ],
            ),
          ),
          if (_strategy == 'speed')
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.autoModeSpeedDesc, style: AppText.secondary.copyWith(color: c.inkSecondary))),
          if (_perConnection(_strategy))
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.autoModePerConnectionNote, style: AppText.secondary.copyWith(color: c.inkSecondary))),
          _pick(l.autoModeActive, const [3, 5, 8, 12, 16], _active, (v) => _active = v, (v) => '$v'),
          if (_strategy == 'sticky')
            _pick(l.autoModeStickyTtl, _withDefault(const [60, 300, 600, 1800, 3600], autoDefaultStickyTtlS), _ttl, (v) => _ttl = v, (v) => _duration(l, v == 0 ? autoDefaultStickyTtlS : v, isDefault: v == 0)),
          if (const {'fastest', 'gaming', 'speed'}.contains(_strategy)) ...[
            _pick(l.autoModeTolMs, const [10, 20, 30, 50, 100, 200], _tolMs, (v) => _tolMs = v, l.msN),
            _pick(l.autoModeTolPct, const [10, 20, 30, 50], _tolPct, (v) => _tolPct = v, (v) => '$v%'),
            _pick(l.autoModeMinStay, const [30, 60, 120, 300, 600], _minStay, (v) => _minStay = v, (v) => v < 60 ? l.secondsN(v) : l.minutesN(v ~/ 60)),
            _pick(l.autoModeMaxSwitches, const [2, 6, 12, 30], _switches, (v) => _switches = v, (v) => '$v'),
          ],
          if (_strategy == 'gaming') _pick(l.autoModeJitter, const [1, 2, 3, 5], _jitter, (v) => _jitter = v, (v) => '×$v'),
          _pick(l.autoModeInterval, _withDefault(_strategy == 'speed' ? const [600, 1800, 3600] : const [60, 300, 600, 1800, 3600], autoDefaultIntervalS(_strategy)), _interval, (v) => _interval = v,
              (v) => _duration(l, v == 0 ? autoDefaultIntervalS(_strategy) : v, isDefault: v == 0)),
          if (risky)
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.autoModeRisk, style: AppText.secondary.copyWith(color: c.warning))),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: Text(l.autoModeServers, style: AppText.body.copyWith(color: c.ink))),
              SprSelect<bool>(options: const [false, true], selected: _subset, label: (v) => v ? l.autoModeSubset : l.autoModeWhole, onChanged: (v) => setState(() => _subset = v)),
            ],
          ),
          if (_subset)
            for (final s in members)
              SprPressable(
                onTap: () => setState(() => _chosen.contains(s.id) ? _chosen.remove(s.id) : _chosen.add(s.id)),
                builder: (_, hover, _, _) => Container(
                  color: hover ? c.hover : Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Row(children: [SprCheckbox(value: _chosen.contains(s.id)), const SizedBox(width: 12), Expanded(child: Text(s.name, style: AppText.body.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis))]),
                ),
              ),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: AppText.secondary.copyWith(color: c.danger))),
        ],
      ),
    );
  }
}
