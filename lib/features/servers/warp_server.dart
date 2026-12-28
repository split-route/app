import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/toast.dart';
import '../../domain/snapshot_builder.dart' show warpRev;
import '../../domain/warp.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/latency.dart' show effectiveServerIdProvider;
import '../../state/prefs.dart';
import '../../state/services.dart';
import '../../state/warp.dart';
import '../more/warp_page.dart' show WarpLinks, WarpSettings, warpFailureText;

/// The WARP server's settings and account.
Future<void> showWarpServer(BuildContext context) => showAppDialog<void>(context, (_) => const _WarpServer());

class _WarpServer extends ConsumerWidget {
  const _WarpServer();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SprDialog(
    // Its name changes with the license.
    title: ref.watch(warpAccountProvider.select((a) => shownWarp(a?.title ?? 'WARP'))),
    width: 560,
    actions: [SprButton(AppL10n.of(context).close, onPressed: () => Navigator.pop(context))],
    child: const WarpSettings(position: warpServer),
  );
}

/// Asks for a license key, or makes a free account; true when WARP has an account.
/// [license]: only the key is asked for.
Future<bool> showWarpSetup(BuildContext context, {bool license = false}) async => await showAppDialog<bool>(context, (_) => _WarpSetup(license: license)) ?? false;

class _WarpSetup extends ConsumerStatefulWidget {
  const _WarpSetup({required this.license});
  final bool license;
  @override
  ConsumerState<_WarpSetup> createState() => _WarpSetupState();
}

class _WarpSetupState extends ConsumerState<_WarpSetup> {
  final _key = TextEditingController();
  late bool _license = widget.license;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // A restored backup had WARP, so its terms were agreed to: nothing is left to ask.
    if (ref.read(secretsProvider).restoredWarp case final key?) {
      _key.text = key;
      _license = key.isNotEmpty;
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _go(restored: true) : null);
    }
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _go({bool restored = false}) async {
    final l = AppL10n.of(context);
    final key = _key.text.trim();
    final rev = ref.read(syncProvider).status?.apiRev;
    final wrong = rev == null
        ? l.serviceUnavailableNote
        : rev < warpRev
        ? l.warpOldService
        : (_license && !validWarpLicense(key) ? l.warpLicenseError : null);
    if (wrong != null) return setState(() => _error = wrong);
    setState(() {
      _busy = true;
      _error = null;
    });
    final warp = ref.read(warpProvider.notifier);
    // The account first: a key that is refused then leaves one that is kept, not another at Cloudflare for every try.
    final failed = await warp.create() ?? (_license ? await warp.setLicense(key) : null);
    if (!mounted) return;
    // A restored key Cloudflare no longer takes: the free account goes on, and the person is told.
    final refused = restored && failed?.$1 == WarpFailure.license;
    if ((failed == null || refused) && ref.read(warpAccountProvider) != null) {
      unawaited(ref.read(secretsProvider).setOther('warp.license', null));
      if (refused) showErrorToast(context, l.warpRestoredFree, failed?.$2);
      return Navigator.pop(context, true);
    }
    setState(() {
      _busy = false;
      _error = failed == null ? l.warpUnreachable : warpFailureText(l, failed.$1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return SprDialog(
      title: widget.license ? l.warpWelcomeLicense : l.warpSetupTitle,
      width: 420,
      actions: [
        SprButton(l.cancel, onPressed: _busy ? null : () => Navigator.pop(context)),
        SprButton(l.warpSetupGo, kind: SprButtonKind.solid, busy: _busy, onPressed: _go),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!widget.license) ...[SprSegmentTabs<bool>(
            options: const [false, true],
            selected: _license,
            expand: true,
            label: (v) => v ? l.warpLicense : l.warpSetupFree,
            onChanged: (v) {
              if (!_busy) {
                setState(() {
                  _license = v;
                  _error = null;
                });
              }
            },
          ),
          const SizedBox(height: 12)],
          Text(_license ? l.warpLicenseNote : l.warpSetupFreeDesc, style: AppText.secondary.copyWith(color: c.inkSecondary)),
          AnimatedSize(
            duration: Motion.medium,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_license) ...[
                  const SizedBox(height: 12),
                  SprTextField(controller: _key, mono: true, hint: 'xxxxxxxx-xxxxxxxx-xxxxxxxx', autofocus: true, onSubmitted: (_) => _busy ? null : _go()),
                ],
                if (_error case final e?) ...[const SizedBox(height: 12), Text(e, style: AppText.secondary.copyWith(color: c.danger))],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(l.warpSetupTerms, style: AppText.secondary.copyWith(color: c.inkSecondary)),
          const WarpLinks(),
          // It is set around another server, which works without it.
          if (ref.read(warpAccountProvider) == null && ref.pref(K.warp).isNotEmpty && ref.watch(effectiveServerIdProvider) != warpServer)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: SprButton(
                l.warpWithout,
                onPressed: _busy
                    ? null
                    : () async {
                        await ref.read(prefsProvider.notifier).set(K.warp, '');
                        if (context.mounted) Navigator.pop(context, true);
                      },
              ),
            ),
        ],
      ),
    );
  }
}

/// Whether [s] can be named by a rule: not a WARP with no account, or one in use around another server (its traffic would be blocked).
bool canBeNamed(WidgetRef ref, Server s) => s.kind != warpServer || ref.watch(warpAccountProvider) != null && ref.pref(K.warp).isEmpty;
