import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart' show isAndroid;
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../link/service_installer.dart';
import '../../state/connection.dart';
import '../../state/prefs.dart';
import '../../state/services.dart';
import '../../wire/splitroute/v1/supervisor.pb.dart' as pb;

/// Looks for the addresses this network lets WARP through at, and uses the one that is chosen. Only without the VPN, which has the account
/// meanwhile: while it is on, it is turned off once the person agrees, and on again when they are done.
Future<void> findWarpAddress(BuildContext context, WidgetRef ref) async {
  final l = AppL10n.of(context);
  final app = ProviderScope.containerOf(context); // outlives the page
  final prefs = ref.read(prefsProvider.notifier), connection = ref.read(connectionProvider.notifier);
  final wasOn = ref.read(prefsProvider).get(D.vpnOn);
  if (wasOn) {
    final r = await showConfirm(context, title: l.warpFindOffTitle, message: l.warpFindOffMsg, confirmLabel: l.warpFindOff);
    if (!r.ok || !context.mounted) return;
    await connection.off();
  }
  try {
    // Android: the core may not run, and only an app with the VPN's permission may keep its sockets out of one.
    if (isAndroid && !await ServiceInstaller.startCore(vpn: true)) return;
    if (!context.mounted) return;
    final chosen = await showAppDialog<pb.WarpScanEvent>(context, (_) => const _FindDialog());
    if (chosen == null) return;
    await prefs.set(K.warpProtocol, chosen.protocol);
    await prefs.set(K.warpServer, chosen.server);
    await prefs.set(K.warpPort, chosen.port);
    if (context.mounted) showToast(context, l.warpFindDone);
  } finally {
    if (wasOn && !app.read(prefsProvider).get(D.vpnOn)) connection.toggle();
  }
}

class _FindDialog extends ConsumerStatefulWidget {
  const _FindDialog();

  @override
  ConsumerState<_FindDialog> createState() => _FindDialogState();
}

class _FindDialogState extends ConsumerState<_FindDialog> {
  StreamSubscription<pb.WarpScanEvent>? _scan;
  final _found = <pb.WarpScanEvent>[];
  pb.WarpScanEvent? _picked;
  int _done = 0, _total = 0;
  bool _running = false, _failed = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    unawaited(_scan?.cancel()); // which ends it in the service
    super.dispose();
  }

  void _start() {
    _running = true;
    _failed = false;
    _done = _total = 0;
    _found.clear();
    _picked = null;
    void end() => mounted ? setState(() => _running = false) : null;
    _scan = ref.read(apiProvider).warpScan(ref.read(secretsProvider).warpAccount?.keys ?? const [], serverName: ref.read(prefsProvider).get(K.warpName)).listen(
      (e) => setState(() {
        _done = e.done;
        _total = e.total;
        if (e.ms > 0) {
          _found
            ..add(e)
            ..sort((a, b) => a.ms - b.ms);
        }
      }),
      onError: (Object e) {
        debugPrint('WARP address search: ${e is GrpcError ? e.message : e.runtimeType}');
        _failed = true;
        end();
      },
      onDone: end,
      cancelOnError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final pick = _picked ?? _found.firstOrNull;
    final note = _running
        ? (_total == 0 ? l.warpFindStarting : l.warpFindProgress(_done, _total))
        : _failed
        ? l.warpFindFailed
        : _found.isEmpty
        ? l.warpFindNone
        : l.warpFindCount(_found.length);
    return SprDialog(
      title: l.warpFindTitle,
      width: 440,
      scrollable: false,
      actions: [
        SprButton(l.cancel, onPressed: () => Navigator.pop(context)),
        if (!_running && _found.isEmpty)
          SprButton(l.retry, kind: SprButtonKind.solid, onPressed: () => setState(_start))
        else
          SprButton(l.warpFindUse, kind: SprButtonKind.solid, onPressed: pick == null ? null : () => Navigator.pop(context, pick)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(note, style: AppText.secondary.copyWith(color: _failed ? c.danger : c.inkSecondary)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(value: _running && _total == 0 ? null : (_total == 0 ? 0 : _done / _total), minHeight: 4, color: c.accent, backgroundColor: c.control),
          ),
          const SizedBox(height: 10),
          // One height throughout: the rows arrive in it.
          SizedBox(
            height: 260,
            child: ListView.builder(
              itemCount: _found.length,
              itemBuilder: (_, i) {
                final e = _found[i];
                final on = e == pick;
                return SprPressable(
                  onTap: () => setState(() => _picked = e),
                  builder: (context, hover, _, _) => AnimatedContainer(
                    duration: Motion.fast,
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(color: on ? c.accent.withValues(alpha: 0.1) : (hover ? c.hover : Colors.transparent), borderRadius: BorderRadius.circular(Radii.row)),
                    child: Row(
                      children: [
                        Icon(on ? LucideIcons.circleCheck : LucideIcons.circle, size: 16, color: on ? c.accent : c.inkSecondary),
                        const SizedBox(width: 10),
                        Expanded(child: Text('${e.server}:${e.port}', textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.mono(13).copyWith(color: c.ink))),
                        if (e.protocol != 'wireguard') Text(e.protocol == 'h2' ? 'HTTP/2' : 'HTTP/3', style: AppText.secondary.copyWith(color: c.inkSecondary)),
                        const SizedBox(width: 12),
                        Text('${e.ms} ms', style: AppText.secondary.copyWith(color: c.success)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
