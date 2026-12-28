import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/flag_icon.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/toast.dart';
import '../../domain/snapshot_builder.dart' show warpRev;
import '../../domain/warp.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../../state/services.dart';
import '../../state/warp.dart';
import '../servers/warp_server.dart' show showWarpSetup;
import 'speed_widgets.dart' show EvenRow, SpeedSkeleton;
import 'tool_page.dart';
import 'warp_find.dart';

void openWarp(BuildContext context, WidgetRef ref) => openTool(context, ref, Destination.warp, const WarpPage());

const _terms = 'https://www.cloudflare.com/application/terms/';
const _privacy = 'https://www.cloudflare.com/application/privacypolicy/';

String warpPositionName(AppL10n l, String position) => switch (position) { 'after' => l.warpAfter, 'before' => l.warpBefore, _ => l.off };

String _protocolName(String p) => switch (p) { 'wireguard' => 'WireGuard', 'h3' => 'MASQUE (HTTP/3)', _ => 'MASQUE (HTTP/2)' };

/// Cloudflare WARP: where it sits on the way out, and the settings that place has.
class WarpPage extends ConsumerWidget {
  const WarpPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final p = ref.watch(prefsProvider);
    final busy = ref.watch(warpProvider) != null;
    final account = ref.watch(warpAccountProvider);
    final status = ref.watch(syncProvider.select((s) => s.status?.apiRev));
    final old = status != null && status < warpRev;
    final position = p.get(K.warp);
    final isServer = ref.watch(effectiveServerIdProvider) == warpServer;

    Future<void> move(String to) async {
      if (to == position || busy) return;
      if (to.isNotEmpty) {
        if (status == null) return showToast(context, l.serviceUnavailableNote);
        if (old) return showToast(context, l.warpOldService);
      }
      await ref.read(prefsProvider.notifier).set(K.warp, to);
    }

    // The account brings the server with it.
    Future<void> begin({required bool license}) async {
      if (busy) return;
      if (status == null) return showToast(context, l.serviceUnavailableNote);
      if (old) return showToast(context, l.warpOldService);
      final ok = license || ref.read(secretsProvider).restoredWarp != null ? await showWarpSetup(context, license: true) : await _done(context, ref.read(warpProvider.notifier).create());
      if (ok && context.mounted && ref.read(warpAccountProvider) != null) showToast(context, l.warpReady);
    }

    return SprPageScaffold(
      title: 'WARP',
      titleOnScroll: account == null, // the welcome has a heading of its own
      leading: const ToolBack(),
      centerVertically: account == null,
      children: [
        AnimatedSwitcher(
          duration: MediaQuery.of(context).disableAnimations ? Duration.zero : Motion.medium,
          layoutBuilder: (now, before) => Stack(alignment: Alignment.topCenter, children: [...before, ?now]),
          child: account == null ? _Welcome(busy: busy, onFree: () => begin(license: false), onLicense: () => begin(license: true)) : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SprPanel(
              radius: Radii.card,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Way(position: isServer ? '' : position),
                  const SizedBox(height: 16),
                  // The three texts are as high as the longest, so choosing doesn't move the page.
                  Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      for (final o in warpPositions)
                        ExcludeSemantics(
                          excluding: o != position,
                          child: AnimatedOpacity(
                            opacity: o == position ? 1 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              switch (o) { 'after' => l.warpAfterDesc, 'before' => l.warpBeforeDesc, _ => l.warpOffDesc },
                              textAlign: TextAlign.center,
                              style: AppText.body.copyWith(color: context.c.inkSecondary, height: 1.45),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SprSegmentTabs<String>(options: warpPositions, selected: position, expand: true, label: (o) => warpPositionName(l, o), onChanged: move),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isServer && position.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 16), child: SprAlert(l.warpIsServer)),
                        if (old) Padding(padding: const EdgeInsets.only(bottom: 16), child: SprAlert(l.warpOldService)),
                        WarpSettings(position: position),
                        const _Unlisted(),
                      ],
                    ),
            ),
            const WarpLinks(),
          ]),
        ),
      ],
    );
  }
}

/// Before there is an account: where WARP can sit and what each place is good for, and the two ways to begin.
class _Welcome extends StatefulWidget {
  const _Welcome({required this.busy, required this.onFree, required this.onLicense});
  final bool busy;
  final VoidCallback onFree, onLicense;

  @override
  State<_Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<_Welcome> with SingleTickerProviderStateMixin {
  late final _flow = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));
  static const _places = ['', 'after', 'before'];
  String _place = '';
  Timer? _next; // shows the places in turn, until one is chosen

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _flow.stop();
      _next?.cancel();
    } else if (!_flow.isAnimating) {
      _flow.repeat();
      _next = Timer.periodic(const Duration(seconds: 4), (_) => setState(() => _place = _places[(_places.indexOf(_place) + 1) % _places.length]));
    }
  }

  @override
  void dispose() {
    _next?.cancel();
    _flow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final free = SprButton(l.warpWelcomeFree, kind: SprButtonKind.solid, busy: widget.busy, onPressed: widget.onFree);
    final license = SprButton(l.warpWelcomeLicense, onPressed: widget.busy ? null : widget.onLicense);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: LayoutBuilder(
          builder: (context, box) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.warpWelcomeTitle, textAlign: TextAlign.center, style: AppText.title.copyWith(color: c.ink, fontSize: 26)),
              const SizedBox(height: 6),
              Text(l.warpWelcomeDesc, textAlign: TextAlign.center, style: AppText.body.copyWith(color: c.inkSecondary, height: 1.45)),
              const SizedBox(height: 22),
              SprPanel(
                radius: Radii.card,
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExcludeSemantics(child: _Journey(flow: _flow, place: _place)),
                    const SizedBox(height: 18),
                    // As high as the longest, so the buttons stay where they are.
                    Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        for (final p in _places)
                          ExcludeSemantics(
                            excluding: p != _place,
                            child: AnimatedOpacity(
                              opacity: p == _place ? 1 : 0,
                              duration: Motion.medium,
                              child: Text(
                                switch (p) { 'after' => l.warpUseAfterDesc, 'before' => l.warpUseBeforeDesc, _ => l.warpUseAloneDesc },
                                textAlign: TextAlign.center,
                                style: AppText.bodyStrong.copyWith(color: c.ink, height: 1.45),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SprSegmentTabs<String>(
                      options: _places,
                      selected: _place,
                      expand: true,
                      label: (p) => switch (p) { 'after' => l.warpAfter, 'before' => l.warpBefore, _ => l.warpUseAlone },
                      onChanged: (p) {
                        _next?.cancel();
                        setState(() => _place = p);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (box.maxWidth >= 420)
                Row(children: [Expanded(child: free), const SizedBox(width: 12), Expanded(child: license)])
              else ...[free, const SizedBox(height: 10), license],
              const SizedBox(height: 14),
              Text(l.warpSetupTerms, textAlign: TextAlign.center, style: AppText.secondary.copyWith(color: c.inkSecondary)),
              const WarpLinks(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The way out drawn large, with packets going along it. WARP slides to its [place]; on its own there is no server.
class _Journey extends StatelessWidget {
  const _Journey({required this.flow, required this.place});
  final Animation<double> flow;
  final String place;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final duration = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 520);
    const high = 64.0;
    Widget name(String text, Color color, [int weight = 500]) => Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: fontStyle(13, weight, color));
    Widget node(Widget mark, Widget name) => Column(mainAxisSize: MainAxisSize.min, children: [SizedBox(height: high, child: Center(child: mark)), const SizedBox(height: 6), name]);
    Widget plain(IconData icon, String text) => node(
      Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.hairline, width: 1.5)),
        child: Icon(icon, size: 21, color: c.inkSecondary),
      ),
      name(text, c.inkSecondary),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final places = place.isEmpty ? 3 : 4;
        final w = box.maxWidth / places;
        Widget at(int i, Widget child, {bool shown = true}) => AnimatedPositionedDirectional(
          duration: duration,
          curve: Curves.easeInOutCubic,
          start: w * i,
          width: w,
          top: 0,
          child: AnimatedOpacity(duration: duration, opacity: shown ? 1 : 0, child: child),
        );
        return SizedBox(
          height: high + 6 + MediaQuery.textScalerOf(context).scale(20),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedPositionedDirectional(
                duration: duration,
                curve: Curves.easeInOutCubic,
                start: w / 2,
                end: w / 2,
                top: 0,
                height: high,
                child: RepaintBoundary(child: CustomPaint(painter: _Packets(flow, c.hairline, warpOrange, rtl: context.isRtl))),
              ),
              at(0, plain(LucideIcons.monitorSmartphone, l.warpDevice)),
              at(place == 'before' ? 2 : 1, plain(LucideIcons.server, l.warpServerNode), shown: place.isNotEmpty),
              at(places - 1, plain(LucideIcons.globe, l.warpInternet)),
              at(
                place == 'after' ? 2 : 1,
                node(
                  Container(
                    width: high,
                    height: high,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFBAD41), warpOrange]),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: warpOrange.withValues(alpha: 0.35), blurRadius: 28)],
                    ),
                    child: const Icon(LucideIcons.cloud, size: 32, color: Colors.white),
                  ),
                  name('WARP', c.ink, 600),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A line with packets going along it.
class _Packets extends CustomPainter {
  _Packets(this.flow, this.line, this.dot, {required this.rtl}) : super(repaint: flow);
  final Animation<double> flow;
  final Color line, dot;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), Paint()..color = line..strokeWidth = 2);
    const packets = 4;
    for (var i = 0; i < packets; i++) {
      final x = size.width * ((flow.value + i / packets) % 1);
      canvas.drawCircle(Offset(rtl ? size.width - x : x, y), 3.5, Paint()..color = dot);
    }
  }

  @override
  bool shouldRepaint(_Packets old) => old.line != line || old.dot != dot || old.rtl != rtl;
}

/// Puts the server back after it was deleted.
class _Unlisted extends ConsumerWidget {
  const _Unlisted();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    if (!ref.watch(serverRowsProvider.select((r) => r.value?.every((s) => s.id != warpServer) ?? false))) return const SizedBox.shrink();
    return SprSection(children: [
      SprFormRow(title: l.warpNotListed, beside: true, trailing: SprButton(l.add, size: SprSize.small, onPressed: () => ref.read(repoProvider).addWarp())),
    ]);
  }
}

/// What went wrong, for the person.
String warpFailureText(AppL10n l, WarpFailure f) => switch (f) { WarpFailure.license => l.warpLicenseRefused, WarpFailure.account => l.warpAccountGone, _ => l.warpUnreachable };

Future<bool> _done(BuildContext context, Future<(WarpFailure, String)?> change) async {
  final failed = await change;
  if (failed == null) return true;
  if (context.mounted) showErrorToast(context, warpFailureText(AppL10n.of(context), failed.$1), failed.$2);
  return false;
}

/// Cloudflare's terms and privacy policy.
class WarpLinks extends StatelessWidget {
  const WarpLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    Widget link(String text, String url) => SprButton(text, kind: SprButtonKind.plain, size: SprSize.small, onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication));
    return Wrap(alignment: WrapAlignment.center, spacing: 8, children: [link(l.warpTerms, _terms), link(l.warpPrivacy, _privacy)]);
  }
}

/// The settings of WARP in its place ([position], or [warpServer] for WARP as the server; none while it is off) and its account.
class WarpSettings extends ConsumerWidget {
  const WarpSettings({super.key, required this.position});
  final String position;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    final warp = ref.read(warpProvider.notifier);
    final task = ref.watch(warpProvider);
    final account = ref.watch(warpAccountProvider);
    final before = position != 'after'; // the network sees WARP
    final protocol = p.get(K.warpProtocol);
    final port = p.get(K.warpPort);

    Future<void> addLicense() async {
      final v = await showValueDialog(context, title: l.warpLicense, hint: 'xxxxxxxx-xxxxxxxx-xxxxxxxx', note: l.warpLicenseNote, current: '', check: (v) => validWarpLicense(v) ? null : l.warpLicenseError);
      if (v == null || !context.mounted) return;
      if (await _done(context, warp.setLicense(v)) && context.mounted) showToast(context, l.warpLicenseDone);
    }

    Future<void> removeLicense() async {
      final r = await showConfirm(context, title: l.warpLicenseRemoveTitle, message: l.warpLicenseRemoveMsg, confirmLabel: l.warpLicenseRemove, destructive: true);
      if (!r.ok || !context.mounted) return;
      if (await _done(context, warp.removeLicense()) && context.mounted) showToast(context, l.warpLicenseRemoved);
    }

    Future<void> renew() async {
      final r = await showConfirm(context, title: l.warpRenewTitle, message: l.warpRenewMsg, confirmLabel: l.warpRenew);
      if (!r.ok || !context.mounted) return;
      if (await _done(context, warp.renew()) && context.mounted) showToast(context, l.warpRenewDone);
    }

    Future<void> edit(PrefKey<String> key, String title, String hint, String note, String error, String? Function(String) canonical) async {
      final v = await showValueDialog(context, title: title, hint: hint, note: note, current: p.get(key), check: (v) => canonical(v) == null ? error : null);
      if (v != null) await set(key, canonical(v)!);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (position.isNotEmpty) SprSection(title: l.warpConnection, footer: before ? l.warpBeforeNote : l.warpAfterNote, children: [
          SprFormRow(
            title: l.protocol,
            subtitle: before ? l.warpProtocolBefore : l.warpProtocolAfter,
            stack: false,
            trailing: task == WarpTask.protocol
                ? SprButton(_protocolName(protocol), busy: true, onPressed: () {})
                : SprSelect<String>(
              options: warpProtocols,
              selected: protocol,
              label: _protocolName,
              onChanged: (v) async {
                // Each kind has its own ports.
                if (await _done(context, warp.setProtocol(v)) && !warpPorts(v).contains(port)) await set(K.warpPort, 0);
              },
            ),
          ),
          SprFormRow(
            title: 'MTU',
            trailing: SprSelect<int>(
              options: const [0, 1320, 1360, 1400, 1420],
              selected: p.get(K.warpMtu),
              label: (v) => v == 0 ? l.warpDefault('1280') : '$v',
              onChanged: (v) => set(K.warpMtu, v),
            ),
          ),
          if (before) ...[
            SprFormRow(
              title: l.warpAddress,
              subtitle: l.warpAddressDesc,
              beside: true,
              trailing: SprButton(
                p.get(K.warpServer).isEmpty ? l.fpAutomatic : p.get(K.warpServer),
                size: SprSize.small,
                onPressed: () => edit(K.warpServer, l.warpAddress, '162.159.198.2', l.warpAddressNote, l.warpAddressError, canonicalWarpServer),
              ),
            ),
            SprFormRow(
              title: l.warpFind,
              subtitle: l.warpFindDesc,
              beside: true,
              trailing: SprButton(l.warpFindGo, size: SprSize.small, icon: LucideIcons.search, onPressed: account == null ? null : () => findWarpAddress(context, ref)),
            ),
            SprFormRow(
              title: l.warpPort,
              trailing: SprSelect<int>(
                options: [0, ...warpPorts(protocol).skip(1)],
                selected: warpPorts(protocol).contains(port) ? port : 0,
                label: (v) => v == 0 ? l.warpDefault('${warpPorts(protocol).first}') : '$v',
                onChanged: (v) => set(K.warpPort, v),
              ),
            ),
            if (protocol != 'wireguard')
              SprFormRow(
                title: l.warpName,
                subtitle: l.warpNameDesc,
                beside: true,
                trailing: SprButton(
                  p.get(K.warpName).isEmpty ? l.fpAutomatic : p.get(K.warpName),
                  size: SprSize.small,
                  onPressed: () => edit(K.warpName, l.warpName, 'www.example.com', l.warpNameNote, l.warpNameError, canonicalWarpName),
                ),
              ),
          ],
        ]),
        _Account(account: account, task: task, onRenew: renew, onAddLicense: addLicense, onRemoveLicense: removeLicense),
      ],
    );
  }
}

/// The account: what Cloudflare says of it, and either its license key or the way to add one.
class _Account extends ConsumerWidget {
  const _Account({required this.account, required this.task, required this.onRenew, required this.onAddLicense, required this.onRemoveLicense});
  final WarpAccount? account;
  final WarpTask? task;
  final VoidCallback onRenew, onAddLicense, onRemoveLicense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final asked = ref.watch(warpInfoProvider);
    final now = asked.isLoading ? null : asked.value;
    final info = now?.info ?? (now?.gone ?? false ? null : ref.watch(savedWarpInfoProvider));
    final type = info?.type ?? account?.type ?? '';
    final paid = type.isNotEmpty && type != 'free';
    final key = account?.license ?? '';
    final gone = now?.gone ?? false;
    if (account == null) {
      return SprSection(title: l.warpAccount, children: [
        SprFormRow(title: l.warpNoAccount, subtitle: l.warpNoAccountDesc, beside: true, trailing: SprButton(l.warpSetUp, size: SprSize.small, onPressed: () => showWarpSetup(context))),
      ]);
    }
    final facts = [
      if (info != null && info.createdMs > 0) l.warpCreatedOn(DateFormat.yMMMd(l.localeName).format(DateTime.fromMillisecondsSinceEpoch(info.createdMs.toInt()))),
      if (info != null && info.devices > 0) l.warpDeviceCount(info.devices),
    ].join(' · ');
    // A free account has no WARP+ data to speak of.
    final data = info == null ? '' : (info.type == 'unlimited' ? l.warpDataUnlimited : (info.quota > 0 ? bytesText(info.quota.toInt()) : ''));
    return SprSection(title: l.warpAccount, children: [
      _AccountHead(paid: paid, title: paid ? shownWarp('WARP+') : l.warpFree, text: gone ? l.warpAccountGone : facts, loading: asked.isLoading && info == null, warn: gone),
      if (data.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: EvenRow([_Figure(l.warpData, data), if (info!.used > 0) _Figure(l.warpDataUsed, bytesText(info.used.toInt()))]),
        ),
      if (key.isEmpty) ...[
        _Action(icon: LucideIcons.keyRound, title: l.warpLicenseAdd, text: l.warpLicenseDesc, busy: task == WarpTask.license, onTap: task == null ? onAddLicense : null),
        _Action(icon: LucideIcons.refreshCw, title: l.warpRenew, text: l.warpRenewDesc, busy: task == WarpTask.renew, onTap: task == null ? onRenew : null),
      ] else
        SprFormRow(
          icon: Icon(LucideIcons.keyRound, size: 18, color: context.c.inkSecondary),
          title: l.warpLicense,
          subtitle: l.warpLicenseEnding(key.substring(key.length - 4)),
          beside: true,
          trailing: SprButton(l.warpLicenseRemove, kind: SprButtonKind.danger, size: SprSize.small, busy: task == WarpTask.license, onPressed: task != null && task != WarpTask.license ? null : onRemoveLicense),
        ),
    ]);
  }
}

/// What the account is: its kind, since when, and on how many devices.
class _AccountHead extends StatelessWidget {
  const _AccountHead({required this.paid, required this.title, required this.text, required this.loading, required this.warn});
  final bool paid, loading, warn;
  final String title, text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final style = AppText.secondary.copyWith(color: warn ? c.warning : c.inkSecondary);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          SprIconTile(icon: paid ? LucideIcons.crown : LucideIcons.cloud, tone: warpOrange, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SprFadeText(title, style: AppText.heading.copyWith(color: c.ink)),
                if (loading || text.isNotEmpty) ...[const SizedBox(height: 3), loading ? SpeedSkeleton(style, 'Created Dec 26, 2026') : SprFadeText(text, style: style)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Something to do with the account: the whole row is the button, and turns while it is done.
class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.title, required this.text, required this.busy, required this.onTap});
  final IconData icon;
  final String title, text;
  final bool busy;

  /// Null while something else is being done.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Opacity(
      opacity: onTap == null && !busy ? .5 : 1,
      child: SprFormRow(
        icon: Icon(icon, size: 18, color: c.inkSecondary),
        title: title,
        subtitle: text,
        beside: true,
        onTap: onTap,
        trailing: SizedBox.square(
          dimension: 16,
          child: busy ? CircularProgressIndicator(strokeWidth: 1.8, color: c.inkSecondary) : Icon(context.isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight, size: 16, color: c.inkSecondary),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final style = fontStyle(15, 600, c.ink);
    Widget fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: child);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fit(Text(label, style: AppText.secondary.copyWith(color: c.inkSecondary))),
          const SizedBox(height: 4),
          fit(SprFadeText(value, style: style)),
        ],
      ),
    );
  }
}

/// The way out: this device, WARP and the server in their order, the internet. WARP slides to its place.
class _Way extends ConsumerWidget {
  const _Way({required this.position});
  final String position;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final id = ref.watch(effectiveServerIdProvider);
    final pooled = ref.watch(autoPooledProvider);
    final server = ref.watch(serversProvider.select((s) => s.servers.where((x) => x.id == id).firstOrNull));
    final duration = MediaQuery.of(context).disableAnimations ? Duration.zero : const Duration(milliseconds: 320);
    Widget node(Widget mark, String name, {Color? tone}) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 40, child: Center(child: mark)),
        const SizedBox(height: 6),
        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: AppText.secondary.copyWith(color: tone ?? c.ink)),
      ],
    );
    final on = position.isNotEmpty;
    return Semantics(
      label: [l.warpDevice, if (position == 'before') 'WARP', server?.name ?? l.warpServerNode, if (position == 'after') 'WARP', l.warpInternet].join(', '),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          // Four places with WARP, three without; each node is in the middle of its place.
          final places = on ? 4 : 3;
          final w = box.maxWidth / places;
          Widget at(int place, Widget child, {bool shown = true}) => AnimatedPositionedDirectional(
            duration: duration,
            curve: Curves.easeInOutCubic,
            start: w * place,
            width: w,
            top: 0,
            child: AnimatedOpacity(duration: duration, opacity: shown ? 1 : 0, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child)),
          );
          return SizedBox(
            height: 40 + 6 + MediaQuery.textScalerOf(context).scale(20),
            child: Stack(
              children: [
                AnimatedPositionedDirectional(
                  duration: duration,
                  curve: Curves.easeInOutCubic,
                  start: w / 2,
                  end: w / 2,
                  top: 19,
                  height: 2,
                  child: ColoredBox(color: c.hairline),
                ),
                at(0, node(_Mark(LucideIcons.monitorSmartphone, c.inkSecondary), l.warpDevice)),
                at(
                  position == 'before' ? 2 : 1,
                  node(
                    server == null || pooled ? _Mark(pooled ? LucideIcons.sparkles : LucideIcons.server, c.accent) : _Disc(child: SprFlagIcon(server.flag, size: 30, cdn: server.cdn)),
                    pooled ? l.autoName : server?.name ?? l.warpServerNode,
                  ),
                ),
                at(position == 'before' ? 1 : 2, node(_Mark(LucideIcons.cloud, warpOrange), 'WARP'), shown: on),
                at(places - 1, node(_Mark(LucideIcons.globe, c.inkSecondary), l.warpInternet)),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Cloudflare's color.
const warpOrange = Color(0xFFF38020);

/// On the card's own color, so the line behind doesn't show through.
class _Disc extends StatelessWidget {
  const _Disc({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(width: 40, height: 40, alignment: Alignment.center, color: context.c.surface, child: child);
}

class _Mark extends StatelessWidget {
  const _Mark(this.icon, this.tone);
  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) => _Disc(child: SprIconTile(icon: icon, tone: tone, size: 34));
}
