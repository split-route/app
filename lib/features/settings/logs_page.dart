import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_log.dart';
import '../../core/app_version.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../domain/log_line.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/logs.dart';
import '../more/text_report.dart';
import '../more/tool_page.dart';

void openLogs(BuildContext context, WidgetRef ref) => openTool(context, ref, Destination.logs, const LogsPage());

enum _Show { all, warnings, errors, app }

/// What the service logged, as it happens, and what went wrong in the app. Shown as it is; what leaves the page is scrubbed unless the
/// person says otherwise.
class LogsPage extends ConsumerStatefulWidget {
  const LogsPage({super.key});

  @override
  ConsumerState<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends ConsumerState<LogsPage> {
  final _scroll = ScrollController();
  var _show = _Show.all;
  String _query = '';

  /// The lines as they were when the person scrolled up to read: they hold still until the end is asked for.
  List<LogLine>? _held;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_scrolled);
    AppLog.instance.addListener(_changed);
  }

  @override
  void dispose() {
    AppLog.instance.removeListener(_changed);
    _scroll.dispose();
    super.dispose();
  }

  void _changed() => mounted ? setState(() {}) : null;

  /// The app's messages take their place among the service's lines; an older service's lines have no time to place them by.
  List<LogLine> get _source {
    final app = AppLog.instance.lines, service = ref.read(logsProvider).lines;
    if (_show == _Show.app) return app;
    return service.every((x) => x.at != null) ? byTime(service, app) : service;
  }

  /// The list is upside down: 0 is its end, the newest line.
  void _scrolled() {
    final up = _scroll.offset > 40;
    if (up != (_held != null)) setState(() => _held = up ? _source : null);
  }

  void _toEnd() {
    setState(() => _held = null);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _clear(AppL10n l, {required bool app}) async {
    final sure = await showConfirm(context, title: l.logsClearTitle, message: app ? l.logsClearAppMsg : l.logsClearMsg, confirmLabel: l.logsClearConfirm, destructive: true);
    if (!sure.ok || !mounted) return;
    AppLog.instance.clear();
    if (!app) ref.read(logsProvider.notifier).clear();
    _toEnd();
  }

  void _share(AppL10n l, List<LogLine> lines, {required String title}) {
    final names = ref.read(ownNamesProvider);
    showTextReport(
      context,
      title: title,
      note: l.logsShareDesc,
      fileName: 'splitroute-log.txt',
      choice: true,
      text: (full) async => [if (lines.length > 1) 'Split Route $kAppVersion', full ? lines.join('\n') : scrubLines(lines, names)].join('\n'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context), c = context.c;
    final s = ref.watch(logsProvider);
    final app = _show == _Show.app, all = _held ?? _source, q = _query.trim().toLowerCase();
    final lines = [
      for (final x in all)
        if ((app || x.level.index >= _show.index) && (q.isEmpty || x.text.toLowerCase().contains(q))) x,
    ];
    final gutter = context.isCompact ? 16.0 : 24.0;
    final empty = switch (null) {
      _ when all.isNotEmpty => SprEmptyState(icon: LucideIcons.search, title: l.connNoMatch, message: l.logsNoMatchMsg),
      _ when app => SprEmptyState(icon: LucideIcons.circleCheck, title: l.logsNoneApp, message: l.logsNoneAppMsg),
      _ when s.failed => SprEmptyState(icon: LucideIcons.powerOff, title: l.logsDown, message: l.logsDownMsg),
      _ => SprEmptyState(icon: LucideIcons.scrollText, title: l.logsNone, message: l.logsNoneMsg),
    };
    return SprPageScaffold(
      title: l.logs,
      leading: const ToolBack(),
      actions: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SprRoundButton(icon: LucideIcons.fileText, tooltip: l.whyReport, onPressed: () => showDiagnosticsReport(context, ref)),
          SprRoundButton(icon: LucideIcons.share2, tooltip: l.share, onPressed: lines.isEmpty ? null : () => _share(l, lines, title: l.logs)),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 16 + MediaQuery.viewPaddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: SprSearchField(value: _query, hint: l.logsSearch, onChanged: (v) => setState(() => _query = v))),
                    const SizedBox(width: 8),
                    SprSelect<_Show>(
                      options: _Show.values,
                      selected: _show,
                      title: l.logsShow,
                      width: context.isCompact ? null : 190,
                      compactIcon: LucideIcons.listFilter,
                      size: SprSize.large,
                      label: (v) => switch (v) { _Show.all => l.logsAll, _Show.warnings => l.logsWarnings, _Show.errors => l.logsErrors, _Show.app => l.logsApp },
                      onChanged: (v) {
                        setState(() => _show = v);
                        _toEnd();
                      },
                    ),
                    const SizedBox(width: 8),
                    SprRoundButton(
                      icon: LucideIcons.eraser,
                      size: SprSize.large,
                      tooltip: l.logsClear,
                      onPressed: all.isEmpty
                          ? null
                          : () => _clear(l, app: app),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: lines.isEmpty
                      ? (s.loaded || app ? Center(child: empty) : const SizedBox())
                      : Stack(
                          children: [
                            Positioned.fill(
                              child: SprPanel(
                                padding: EdgeInsets.zero,
                                // The log is English whatever the app's language is.
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: ListView.builder(
                                      controller: _scroll,
                                      reverse: true,
                                      // A few lines start at the top; many are not all measured.
                                      shrinkWrap: lines.length < 40,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      itemCount: lines.length,
                                      itemBuilder: (context, i) {
                                        final x = lines[lines.length - 1 - i];
                                        return _Line(x, onTap: () => _share(l, [x], title: l.logsLine));
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (_held != null)
                              Positioned(bottom: 12, left: 0, right: 0, child: Center(child: SprButton(l.logsLatest, icon: LucideIcons.arrowDown, kind: SprButtonKind.solid, size: SprSize.small, onPressed: _toEnd))),
                          ],
                        ),
                ),
                if (!app && lines.isNotEmpty && (s.failed || lines.any((x) => x.at == null))) ...[const SizedBox(height: 8), Text(s.failed ? '${l.logsDown}. ${l.logsDownMsg}' : l.logsTimes, style: AppText.secondary.copyWith(color: s.failed ? c.warning : c.inkSecondary))],
              ],
            ),
          ),
        ),
      ),
      children: const [],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.line, {required this.onTap});
  final LogLine line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tone = switch (line.level) { LogLevel.error => c.danger, LogLevel.warn => c.warning, LogLevel.info => c.ink };
    return SprPressable(
      onTap: onTap,
      builder: (_, hover, pressed, focused) => Container(
        color: hover || pressed || focused ? c.ink.withValues(alpha: 0.05) : null,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Text.rich(
          TextSpan(children: [if (line.time.isNotEmpty) TextSpan(text: '${line.time}  ', style: TextStyle(color: c.inkSecondary)), TextSpan(text: line.text)]),
          style: AppText.mono(12, 400).copyWith(color: tone, height: 1.45),
        ),
      ),
    );
  }
}
