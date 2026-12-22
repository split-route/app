import 'dart:async';

import 'package:fixnum/fixnum.dart' show Int64;
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/platform.dart' show isAndroid;
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/flag_icon.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/swipe_pager.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../native/installed_apps.dart';
import '../../state/app_state.dart';
import '../../state/connections.dart';
import '../../state/prefs.dart';
import '../../wire/splitroute/v1/supervisor.pb.dart' as pb;
import '../routing/routing_page.dart' show actionIcon, actionTone, storedRule, storedRuleTitle;
import '../routing/rule_dialogs.dart' show RuleDraft, showDraftRule;
import '../servers/add_flow.dart' show HowRow;

/// Opens the live connections, from More: a phone gets a page of its own over the app, a wider screen shows it beside the sidebar.
void openConnections(BuildContext context, WidgetRef ref) {
  if (!context.isCompact) return ref.read(navProvider.notifier).go(Destination.connections);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => Scaffold(
        backgroundColor: context.c.ground,
        body: const SafeArea(bottom: false, child: ConnectionsPage()),
      ),
    ),
  );
}

enum _Tab { open, closed, blocked }

enum _Sort { newest, longest, speed, data, attempts }

/// How long a row takes to come or go, and a number to reach its new value: well under the second between two answers.
const _rowMotion = Duration(milliseconds: 220);
const _numberMotion = Duration(milliseconds: 450);

/// Which rows of the list come and go between two answers. One that left stays in its place until [settle], so that it can close.
class _ListMotion {
  /// More changes than this at once (the VPN restarted, everything was closed) are shown at once.
  static const _most = 12;
  Object? _view;
  var _rows = <LiveConnection>[];
  final fresh = <String>{}, leaving = <String>{};

  /// The rows to draw for [shown]. Nothing moves when [view], what the person chose to see, is another one than before.
  List<LiveConnection> update(Object view, List<LiveConnection> shown, {required bool still}) {
    final same = view == _view && !still;
    _view = view;
    final now = {for (final x in shown) x.info.id};
    final before = {for (final x in _rows) x.info.id};
    fresh
      ..clear()
      ..addAll(same ? now.difference(before) : const {});
    leaving
      ..clear()
      ..addAll(same ? before.difference(now) : const {});
    if (fresh.length + leaving.length > _most) {
      fresh.clear();
      leaving.clear();
    }
    final rows = [...shown];
    String? above;
    for (final x in _rows) {
      if (leaving.contains(x.info.id)) rows.insert(above == null ? 0 : rows.indexWhere((r) => r.info.id == above) + 1, x);
      if (leaving.contains(x.info.id) || now.contains(x.info.id)) above = x.info.id;
    }
    return _rows = rows;
  }

  void settle() {
    _rows = [for (final x in _rows) if (!leaving.contains(x.info.id)) x];
    leaving.clear();
  }
}

/// A row that opens when it is new and closes when it leaves.
class _Reveal extends StatefulWidget {
  const _Reveal({super.key, required this.fresh, required this.leaving, required this.child});
  final bool fresh, leaving;
  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final _open = AnimationController(vsync: this, duration: _rowMotion, value: widget.fresh ? 0 : 1);
  late final _eased = CurvedAnimation(parent: _open, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void didUpdateWidget(_Reveal old) {
    super.didUpdateWidget(old);
    if (old.leaving != widget.leaving) _run();
  }

  void _run() => unawaited((widget.leaving ? _open.reverse() : _open.forward()).orCancel.catchError((_) {}));

  @override
  void dispose() {
    _eased.dispose();
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: widget.leaving,
    child: SizeTransition(sizeFactor: _eased, child: FadeTransition(opacity: _eased, child: widget.child)),
  );
}

/// Download and upload that glide to their new values.
class _Amounts extends StatelessWidget {
  const _Amounts(this.down, this.up, {super.key, required this.builder});
  final double down, up;
  final Widget Function(double down, double up) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Offset>(
    tween: Tween(end: Offset(down, up)),
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : _numberMotion,
    curve: Curves.easeOutCubic,
    builder: (_, v, _) => builder(v.dx, v.dy),
  );
}

/// What a row and the details say of a connection, in the app's words.
class _Words {
  /// [watch] is for a build; an action reads.
  _Words(this.l, WidgetRef ref, {bool watch = true})
    : _rules = watch ? ref.watch(rulesProvider.select((s) => s.rules)) : ref.read(rulesProvider).rules,
      _servers = {for (final s in watch ? ref.watch(serversProvider.select((s) => s.servers)) : ref.read(serversProvider).servers) s.id: s},
      _apps = (watch ? ref.watch(installedAppsProvider) : ref.read(installedAppsProvider)).value ?? const [];
  final AppL10n l;
  final List<RoutingRule> _rules;
  final Map<String, Server> _servers;
  final List<InstalledApp> _apps;
  final _found = <String, InstalledApp?>{};

  /// The installed application a program belongs to, for its icon and its name.
  InstalledApp? app(pb.Connection c) => c.app.isEmpty ? null : _found.putIfAbsent(c.app, () => _apps.where((a) => c.app == a.id || c.app.startsWith('${a.id}/')).firstOrNull);
  String appName(pb.Connection c) => app(c)?.name ?? programName(c.app);

  Server? server(pb.Connection c) => _servers[c.tunnel];
  String route(LiveConnection x) => x.blocked ? l.connBlocked : _route(x.info);
  String _route(pb.Connection c) => c.direct ? l.actionDirect : (c.pooled ? l.autoSelect : server(c)?.name ?? l.actionTunnel);

  String rule(pb.Connection c) => switch (c.rule) {
    'list' => storedRuleTitle(l, _rules, c.list),
    'local' => l.builtinLan,
    'bypass' => l.connRuleBypass,
    'stun' => l.blockStun,
    'ipv6' => l.blockIpv6,
    'quic' => l.blockQuic,
    _ => l.connRuleDefault,
  };

  static String host(pb.Connection c) => c.host.isEmpty ? c.address : c.host;

  /// The usual port goes without saying.
  static String title(pb.Connection c) {
    final h = c.host.isEmpty && c.address.contains(':') ? '[${c.address}]' : host(c);
    return c.port == 443 || c.port == 0 ? host(c) : '$h:${c.port}';
  }

  bool matches(LiveConnection x, String q) {
    final c = x.info;
    return q.isEmpty || [title(c), c.address, appName(c), rule(c), route(x), c.protocol, c.network].any((s) => s.toLowerCase().contains(q));
  }
}

class ConnectionsPage extends ConsumerStatefulWidget {
  const ConnectionsPage({super.key});

  @override
  ConsumerState<ConnectionsPage> createState() => _ConnectionsPageState();
}

class _ConnectionsPageState extends ConsumerState<ConnectionsPage> {
  var _tab = _Tab.open;
  String _query = '';
  var _sort = _Sort.newest;
  final _motion = _ListMotion();
  ConnectionsState? _drawn;
  Timer? _settle;

  /// Where a swipe has the lists, for the tabs' pill (a phone's).
  final _progress = ValueNotifier<double?>(null);

  /// Where each of a phone's lists was left.
  final _places = <_Tab, double>{};

  @override
  void dispose() {
    _progress.dispose();
    _settle?.cancel();
    super.dispose();
  }

  /// [_ListMotion.update], once for each answer and choice: a rebuild in between must not end what moves. Rows keep still under a swipe.
  List<LiveConnection> _rowsOf(ConnectionsState s, List<LiveConnection> shown) {
    final view = (_tab, _sort, _query, s.loaded);
    if (identical(s, _drawn) && view == _motion._view) return _motion._rows;
    _drawn = s;
    final rows = _motion.update(view, shown, still: MediaQuery.disableAnimationsOf(context) || _progress.value != null);
    _settle?.cancel();
    if (_motion.leaving.isNotEmpty) _settle = Timer(_rowMotion, () => setState(_motion.settle));
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final compact = context.isCompact;
    final s = ref.watch(connectionsProvider);
    final n = ref.read(connectionsProvider.notifier);
    final words = _Words(l, ref);
    final unit = ref.pref(K.speedUnit) == 'bytes' ? SpeedUnit.bytes : SpeedUnit.bits;
    final q = _query.trim().toLowerCase();
    List<LiveConnection> allOf(_Tab tab) => switch (tab) { _Tab.open => s.open, _Tab.closed => s.closed, _Tab.blocked => s.blocked };
    // A blocked request carries nothing, and only it is made again.
    List<_Sort> sortsOf(_Tab tab) => tab == _Tab.blocked ? const [_Sort.newest, _Sort.attempts] : const [_Sort.newest, _Sort.longest, _Sort.speed, _Sort.data];
    _Sort sortOf(_Tab tab) => sortsOf(tab).contains(_sort) ? _sort : _Sort.newest;
    List<LiveConnection> shownOf(_Tab tab) {
      final shown = allOf(tab).where((x) => words.matches(x, q)).toList();
      final sort = sortOf(tab);
      num weight(LiveConnection x) => switch (sort) { _Sort.longest => x.lasted(s.now).inMilliseconds, _Sort.speed => x.down + x.up, _Sort.attempts => x.attempts, _ => (x.info.down + x.info.up).toInt() };
      if (sort != _Sort.newest) shown.sort((a, b) => weight(b).compareTo(weight(a)));
      return shown;
    }

    final shown = shownOf(_tab);
    final rows = _rowsOf(s, shown);

    Future<void> closeShown() => _close(context, n, [for (final x in shown) x.info.id], title: l.connCloseAll);

    // On a phone an icon beside the search; the tabs have their row's whole width.
    final sorting = SprSelect<_Sort>(
      options: sortsOf(_tab),
      selected: sortOf(_tab),
      title: l.connSort,
      width: compact ? null : 150,
      compactIcon: LucideIcons.arrowDownWideNarrow,
      compactSize: 40,
      label: (v) => switch (v) {
        _Sort.newest => l.connSortNewest,
        _Sort.longest => l.connSortLongest,
        _Sort.speed => l.connSortSpeed,
        _Sort.data => l.connSortData,
        _Sort.attempts => l.connSortAttempts,
      },
      onChanged: (v) => setState(() => _sort = v),
    );
    void go(_Tab tab) => setState(() => _tab = tab);
    final tabs = ValueListenableBuilder(
      valueListenable: _progress,
      builder: (context, at, _) => SprSegmentTabs<_Tab>(
        options: _Tab.values,
        selected: _tab,
        position: at,
        expand: compact,
        label: (v) => switch (v) { _Tab.open => l.connOpenTab(s.open.length), _Tab.closed => l.connClosedTab(s.closed.length), _Tab.blocked => l.connBlockedTab(s.blocked.length) },
        onChanged: go,
      ),
    );
    Widget emptyOf(_Tab tab) {
      final (icon, title, message) = switch (null) {
        _ when s.unsupported => (LucideIcons.circleArrowUp, l.connOldServiceTitle, l.connOldService),
        _ when allOf(tab).isNotEmpty => (LucideIcons.search, l.connNoMatch, l.connNoMatchMsg),
        _ when tab == _Tab.closed => (LucideIcons.activity, l.connNoneClosed, l.connNoneClosedMsg),
        _ when tab == _Tab.blocked => (LucideIcons.ban, l.connNoneBlocked, l.connNoneBlockedMsg),
        _ when s.running => (LucideIcons.activity, l.connNoneOpen, l.connNoneOpenMsg),
        _ => (LucideIcons.powerOff, l.connOff, l.connOffMsg),
      };
      return SprEmptyState(icon: icon, title: title, message: message);
    }

    // Each row is a child of the list, not of one panel, so only the ones on screen are built.
    List<Widget> rowsOf(List<LiveConnection> rows, {bool moving = false}) => [
      for (final (i, x) in rows.indexed)
        _Reveal(
          key: ValueKey(x.info.id),
          fresh: moving && _motion.fresh.contains(x.info.id),
          leaving: moving && _motion.leaving.contains(x.info.id),
          child: _Row(x, now: s.now, words: words, unit: unit, first: i == 0, last: i == rows.length - 1),
        ),
    ];

    // A phone's lists, side by side: each scrolls by itself, and keeps its place while another is shown. The pager asks for the
    // neighbor on every frame of a drag, so each is made once.
    final lists = <_Tab, Widget>{};
    Widget listOf(_Tab tab) => lists.putIfAbsent(tab, () {
      final current = tab == _tab;
      final children = rowsOf(current ? rows : shownOf(tab), moving: current);
      final bottom = MediaQuery.viewPaddingOf(context).bottom;
      return CustomScrollView(
        key: ValueKey(tab),
        primary: true,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          _KeptPlace(_places, tab),
          if (children.isEmpty && s.loaded)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, bottom), child: Center(child: emptyOf(tab))),
            )
          else
            SliverPadding(padding: EdgeInsets.fromLTRB(16, 0, 16, kBottomBarRoom + bottom), sliver: SliverList.list(children: children)),
        ],
      );
    });
    // The icon is what a press does; the color says that the list stands still. Beside the sort icon on a phone, in the top bar on a wide window.
    final pause = SprRoundButton(
      icon: s.paused ? LucideIcons.play : LucideIcons.pause,
      size: 40,
      active: s.paused,
      color: s.paused ? c.warning : null,
      tooltip: s.paused ? l.connResume : l.connPause,
      onPressed: n.togglePause,
    );
    final controls = [
      Row(
        children: [
          if (compact) Expanded(child: tabs) else ...[tabs, const Spacer(), const SizedBox(width: 8), sorting],
        ],
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(child: SprSearchField(value: _query, hint: l.connSearch, onChanged: (v) => setState(() => _query = v))),
          if (compact) ...[const SizedBox(width: 8), sorting, const SizedBox(width: 8), pause],
        ],
      ),
      const SizedBox(height: 12),
    ];
    final swiped = compact && !s.unsupported;
    return SprPageScaffold(
      title: l.connections,
      leading: SprRoundButton(
        icon: context.isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        // Back to the page it was opened from.
        onPressed: () => Navigator.canPop(context)
            ? Navigator.pop(context)
            : ref.read(navProvider.notifier).go(ref.read(navProvider).previous == Destination.statistics ? Destination.statistics : Destination.more),
      ),
      actions: s.unsupported
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SprRoundButton(icon: LucideIcons.unplug, tooltip: l.connCloseAll, onPressed: _tab != _Tab.open || shown.isEmpty ? null : closeShown),
                if (!compact) pause,
              ],
            ),
      empty: rows.isEmpty && (s.loaded || s.unsupported) ? emptyOf(_tab) : null,
      body: swiped
          ? _HidingBar(
              progress: _progress,
              bar: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: Column(children: controls)),
              child: SprSwipePager<_Tab>(pages: _Tab.values, current: _tab, progress: _progress, onGo: go, pageOf: listOf, child: listOf(_tab)),
            )
          : null,
      children: [
        if (!s.unsupported) ...controls,
        ...rowsOf(rows, moving: true),
      ],
    );
  }
}

/// A phone's tabs and search over its lists, in a [SliverAppBar]: they go when a list is scrolled down, and are back when it is
/// scrolled up from anywhere, and when the tab changes. Let go halfway, they finish the way they were going.
class _HidingBar extends StatefulWidget {
  const _HidingBar({required this.progress, required this.bar, required this.child});

  /// The room above, the tabs, the gap, the search and the gap below it.
  static const height = 8.0 + 36 + 10 + 40 + 12;

  /// Not null while the lists are swiped.
  final ValueNotifier<double?> progress;
  final Widget bar;

  /// The lists; each takes the primary scroll controller.
  final Widget child;

  @override
  State<_HidingBar> createState() => _HidingBarState();
}

class _HidingBarState extends State<_HidingBar> with SingleTickerProviderStateMixin {
  /// Only the bar's own offset, from 0 (shown) to its height (gone): the lists keep theirs.
  final _scroll = ScrollController();
  late final _anim = AnimationController(vsync: this, duration: _rowMotion)..addListener(_tick);
  double _from = 0, _to = 0;
  var _down = false;

  /// The lists' height, as last told.
  double? _room;

  @override
  void initState() {
    super.initState();
    widget.progress.addListener(_swiped);
  }

  @override
  void dispose() {
    widget.progress.removeListener(_swiped);
    _anim.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _swiped() {
    if (widget.progress.value != null) _moveTo(0);
  }

  void _moveTo(double to) {
    if (!mounted || !_scroll.hasClients || _scroll.offset == to || (_anim.isAnimating && _to == to)) return;
    _from = _scroll.offset;
    _to = to;
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = 1;
      _tick();
    } else {
      _anim.forward(from: 0);
    }
  }

  /// As a wheel would: the nested scroll view gives that to the bar first, and what the bar takes does not move the lists. Its
  /// `animateTo` and `jumpTo` would send every list to its start.
  void _tick() {
    final delta = _from + (_to - _from) * Curves.easeOutCubic.transform(_anim.value) - _scroll.offset;
    if (delta != 0) _scroll.position.pointerScroll(delta);
  }

  bool _scrolled(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollStartNotification && n.dragDetails != null) {
      _anim.stop();
    } else if (!_anim.isAnimating) {
      if (n is UserScrollNotification && n.direction != ScrollDirection.idle) _down = n.direction == ScrollDirection.reverse;
      // After the frame: the scroll that ends is still being put to rest.
      if (n is ScrollEndNotification) WidgetsBinding.instance.addPostFrameCallback((_) => _settle());
    }
    return false;
  }

  void _settle() {
    if (!mounted || !_scroll.hasClients || _scroll.position.isScrollingNotifier.value) return;
    if (_scroll.offset > 0 && _scroll.offset < _HidingBar.height) _moveTo(_down ? _HidingBar.height : 0);
  }

  /// A list that got too short to scroll (its rows ended) has the bar back. Not one that merely got the bar's room as it went: its
  /// last rows would be out of reach.
  bool _resized(ScrollMetricsNotification n) {
    final m = n.metrics;
    if (m.axis != Axis.vertical || n.depth == 0) return false;
    if (m.viewportDimension == _room && m.maxScrollExtent == 0) _moveTo(0);
    _room = m.viewportDimension;
    return false;
  }

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollMetricsNotification>(
    onNotification: _resized,
    child: NotificationListener<ScrollNotification>(
      onNotification: _scrolled,
      child: NestedScrollView(
        controller: _scroll,
        floatHeaderSlivers: true,
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            floating: true,
            primary: false,
            automaticallyImplyLeading: false,
            toolbarHeight: _HidingBar.height,
            titleSpacing: 0,
            backgroundColor: context.c.ground,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: ListenableBuilder(
              listenable: _scroll,
              builder: (_, child) => Opacity(opacity: _scroll.hasClients ? (1 - _scroll.offset / _HidingBar.height).clamp(0.0, 1.0) : 1, child: child),
              child: widget.bar,
            ),
          ),
        ],
        body: widget.child,
      ),
    ),
  );
}

/// Puts a list that is shown again back where it was left ([places]). A page storage key would not: a nested scroll view restores from
/// it only while its bar is gone, and a tab change shows the bar. An empty sliver: it is built before the list's first layout, so the
/// list never shows its start in between.
class _KeptPlace extends StatefulWidget {
  const _KeptPlace(this.places, this.tab);
  final Map<_Tab, double> places;
  final _Tab tab;

  @override
  State<_KeptPlace> createState() => _KeptPlaceState();
}

class _KeptPlaceState extends State<_KeptPlace> {
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final first = _position == null;
    final position = _position = Scrollable.of(context).position;
    if (first) position.correctPixels(widget.places[widget.tab] ?? 0);
  }

  @override
  void deactivate() {
    widget.places[widget.tab] = _position!.pixels;
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) => const SliverToBoxAdapter();
}

/// Asks, then ends the connections [ids].
Future<void> _close(BuildContext context, ConnectionsNotifier n, List<String> ids, {String? title}) async {
  final l = AppL10n.of(context);
  final failed = l.connCloseFailed;
  final r = await showConfirm(context, title: title ?? l.connCloseTitle, message: l.connCloseAllMsg(ids.length), confirmLabel: l.connClose, destructive: true);
  if (!r.ok) return;
  try {
    await n.close(ids);
  } catch (_) {
    if (context.mounted) showToast(context, failed);
  }
}

Future<void> _copy(BuildContext context, pb.Connection c) async {
  await Clipboard.setData(ClipboardData(text: _Words.host(c)));
  if (context.mounted) showToast(context, AppL10n.of(context).copied);
}

/// Makes a rule from connection [c]: asks what it should match when there is a choice (the site or the app), then opens the rule's dialog
/// filled in. It starts with the other route than the connection took (a blocked one goes through the VPN), and goes ahead of the rule that decided: after it, it would
/// never be asked.
Future<void> _createRule(BuildContext context, WidgetRef ref, LiveConnection x) async {
  final c = x.info;
  final l = AppL10n.of(context);
  final words = _Words(l, ref, watch: false);
  final host = c.host.toLowerCase().replaceFirst(RegExp(r'\.$'), '');
  final site = host.replaceFirst(RegExp(r'^www\.(?=.+\.)'), '');
  final bundle = bundleOf(c.app);
  RuleDraft draft(String name, String field, String value) =>
      (name: name, fields: {field: [value]}, action: x.blocked || c.direct ? RuleAction.tunnel : RuleAction.direct, before: c.rule == 'list' ? storedRule(ref.read(rulesProvider).rules, c.list) : null);
  final choices = [
    if (site.isNotEmpty)
      (LucideIcons.globe, l.connRuleSite, l.connRuleSiteHelp(site), draft(site, 'domain_suffix', site))
    else if (c.address.isNotEmpty)
      (LucideIcons.globe, l.connRuleAddress, c.address, draft(c.address, 'ip_cidr', c.address)),
    // Android's rules don't match apps (the apps rule leaves them out of the VPN instead).
    if (c.app.isNotEmpty && !isAndroid)
      (LucideIcons.appWindow, l.connRuleApp, l.connRuleAppHelp(words.appName(c)), draft(words.appName(c), bundle == null ? 'process_path' : 'applications', bundle ?? c.app)),
  ];
  if (choices.isEmpty) return;
  final picked = choices.length == 1
      ? choices.single.$4
      : await showAppDialog<RuleDraft>(
          context,
          (context) => SprDialog(
            title: l.connRuleWhat,
            width: 420,
            scrollable: false,
            bodyPadding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
            actions: [SprButton(l.cancel, onPressed: () => Navigator.pop(context))],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [for (final (icon, label, help, d) in choices) HowRow(icon: icon, label: label, help: help, onTap: () => Navigator.pop(context, d))],
            ),
          ),
        );
  if (picked != null && context.mounted) await showDraftRule(context, picked);
}

/// Whether a rule could change what was decided: the settings that block STUN and IPv6 come before every rule.
bool _canRule(pb.Connection c) => c.rule != 'stun' && c.rule != 'ipv6';

class _AppIcon extends StatelessWidget {
  const _AppIcon(this.app, {required this.known, this.size = 26});
  final InstalledApp? app;

  /// Whether the program is known at all, though it has no icon.
  final bool known;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: app?.icon != null
        ? Image.memory(app!.icon!, gaplessPlayback: true, filterQuality: FilterQuality.medium)
        : Icon(known ? LucideIcons.appWindow : LucideIcons.globe, size: size - 6, color: context.c.inkSecondary),
  );
}

class _Row extends ConsumerWidget {
  const _Row(this.conn, {required this.now, required this.words, required this.unit, required this.first, required this.last});
  final LiveConnection conn;
  final int now;
  final _Words words;
  final SpeedUnit unit;
  final bool first, last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l = words.l;
    final info = conn.info;
    final action = conn.blocked ? RuleAction.block : info.direct ? RuleAction.direct : RuleAction.tunnel;
    final flag = words.server(info)?.flag ?? '';
    final moving = conn.down + conn.up >= 1;
    final radius = BorderRadius.vertical(top: first ? const Radius.circular(Radii.panel) : Radius.zero, bottom: last ? const Radius.circular(Radii.panel) : Radius.zero);
    final small = AppText.secondary.copyWith(color: c.inkSecondary);
    return SprContextMenu<void>(
      title: _Words.title(info),
      entries: [
        if (_canRule(info)) SprMenuOption<void>(null, l.connCreateRule, icon: LucideIcons.listPlus, onTap: () => _createRule(context, ref, conn)),
        SprMenuOption<void>(null, l.connCopy, icon: LucideIcons.copy, onTap: () => _copy(context, info)),
        if (conn.open)
          SprMenuOption<void>(null, l.connClose, icon: LucideIcons.unplug, tone: c.danger, tintLabel: true, onTap: () => _close(context, ref.read(connectionsProvider.notifier), [info.id])),
      ],
      child: SprPressable(
        onTap: () => showAppDialog<void>(context, (_) => _Details(conn)),
        semanticLabel: '${_Words.title(info)}, ${words.route(conn)}',
        builder: (context, hover, pressed, focused) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: hover || focused ? Color.alphaBlend(c.hover, c.surface) : c.surface,
            borderRadius: radius,
          ),
          foregroundDecoration: last ? null : BoxDecoration(border: Border(bottom: BorderSide(color: c.hairline.withValues(alpha: 0.7)))),
          child: Row(
            children: [
              // How long it has been open is under the icon, where nothing else needs the room. A blocked request never was.
              SizedBox(
                width: 28,
                child: conn.blocked
                    ? _AppIcon(words.app(info), known: info.app.isNotEmpty)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _AppIcon(words.app(info), known: info.app.isNotEmpty, size: 22),
                          const SizedBox(height: 3),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              shortDuration(conn.lasted(now)),
                              textDirection: TextDirection.ltr,
                              maxLines: 1,
                              style: AppText.caption.copyWith(height: 1.1, color: c.inkSecondary, fontFeatures: const [FontFeature.tabularFigures()]),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_Words.title(info), textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong.copyWith(color: c.ink)),
                    const SizedBox(height: 1),
                    Text([if (info.app.isNotEmpty) words.appName(info), words.rule(info)].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: context.isCompact ? 140 : 220),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (flag.isEmpty) Icon(actionIcon(action), size: 13, color: actionTone(c, action)) else SprFlagIcon(flag, size: 14),
                        const SizedBox(width: 5),
                        Flexible(child: Text(words.route(conn), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.secondary.copyWith(color: c.ink))),
                      ],
                    ),
                    const SizedBox(height: 2),
                    // Its speed while it moves, else what it carried: one fades into the other.
                    if (conn.blocked)
                      _Amounts(
                        conn.attempts.toDouble(),
                        0,
                        builder: (n, _) => Text(
                          '${n.round()}× · ${_time(context, info.closedMs)}',
                          textDirection: TextDirection.ltr,
                          maxLines: 1,
                          style: small.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                        ),
                      )
                    else
                      AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : _rowMotion,
                        layoutBuilder: (now, before) => Stack(alignment: AlignmentDirectional.centerEnd, children: [...before, ?now]),
                        child: _Amounts(
                          moving ? conn.down : info.down.toDouble(),
                          moving ? conn.up : info.up.toDouble(),
                          key: ValueKey(moving),
                          builder: (down, up) => Text(
                            moving ? '↓ ${speedText(down, unit)}  ↑ ${speedText(up, unit)}' : '↓ ${bytesText(down.round())}  ↑ ${bytesText(up.round())}',
                            textDirection: TextDirection.ltr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: small.copyWith(color: moving ? c.success : null, fontFeatures: const [FontFeature.tabularFigures()]),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _time(BuildContext context, Int64 ms) =>
    MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(DateTime.fromMillisecondsSinceEpoch(ms.toInt())), alwaysUse24HourFormat: true);

/// Everything known of one connection; it stays current while it is open.
class _Details extends ConsumerWidget {
  const _Details(this.opened);
  final LiveConnection opened;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final s = ref.watch(connectionsProvider);
    final conn = [...s.open, ...s.closed, ...s.blocked].where((x) => x.info.id == opened.info.id).firstOrNull ?? opened;
    final info = conn.info;
    final words = _Words(l, ref);
    final end = conn.open ? DateTime.now().millisecondsSinceEpoch : info.closedMs.toInt();
    // The last says a value is written left to right in every language: an address, a path, an amount.
    final rows = <(String, String, bool)>[
      if (info.address.isNotEmpty) (l.connAddress, info.address, true),
      if (info.port != 0) (l.connPort, '${info.port}', true),
      (l.connKind, [info.network.toUpperCase(), if (info.protocol.isNotEmpty) info.protocol.toUpperCase()].join(' · '), true),
      if (info.app.isNotEmpty) (l.connApp, words.appName(info), false),
      if (info.app != words.appName(info)) ('', info.app, true),
      if (info.source.isNotEmpty) (l.connSource, info.source, true),
      (l.connRule, words.rule(info), false),
      (l.connRoute, words.route(conn), false),
      if (conn.blocked) ...[
        (l.connAttempts, '${conn.attempts}', true),
        (l.connFirstTry, _time(context, info.startedMs), true),
        (l.connLastTry, _time(context, info.closedMs), true),
      ] else ...[
        (l.download, bytesText(info.down.toInt()), true),
        (l.upload, bytesText(info.up.toInt()), true),
        (l.connStarted, _time(context, info.startedMs), true),
        (l.connDuration, uptime(Duration(milliseconds: end - info.startedMs.toInt())), true),
      ],
    ];
    return SprDialog(
      title: _Words.title(info),
      subtitle: conn.blocked ? l.connBlocked : conn.open ? l.connIsOpen : l.connIsClosed,
      leading: _AppIcon(words.app(info), known: info.app.isNotEmpty),
      width: 460,
      trailing: SprRoundButton(icon: LucideIcons.copy, size: 30, tooltip: l.connCopy, onPressed: () => unawaited(_copy(context, info))),
      // Ending the connection stands alone at the start, away from the button that only closes the dialog.
      footer: conn.open
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: SprButton(l.connClose, kind: SprButtonKind.danger, onPressed: () => _close(context, ref.read(connectionsProvider.notifier), [info.id])),
            )
          : null,
      actions: [
        if (_canRule(info)) SprButton(l.connCreateRule, onPressed: () => unawaited(_createRule(context, ref, conn))),
        SprButton(l.close, onPressed: () => Navigator.pop(context)),
      ],
      child: SelectionArea(
        child: Column(
          children: [
            for (final (name, value, ltr) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 110, child: Text(name, style: AppText.body.copyWith(color: c.inkSecondary))),
                    Expanded(
                      child: Text(
                        value,
                        textDirection: ltr ? TextDirection.ltr : null,
                        textAlign: context.isRtl ? TextAlign.right : TextAlign.left,
                        style: AppText.body.copyWith(color: c.ink),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
