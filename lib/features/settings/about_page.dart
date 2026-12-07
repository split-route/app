import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../domain/updates.dart';
import '../../net/http.dart' show FetchError;
import '../shell/legacy_offer.dart';
import '../../state/prefs.dart';
import '../../state/services.dart'
    show
        fetcherProvider,
        legacyRootProvider,
        nativeProvider,
        updateInstallerProvider;

import '../../core/app_version.dart';
import '../../core/platform.dart';

export '../../core/app_version.dart' show kAppVersion;

class AboutPage extends ConsumerStatefulWidget {
  const AboutPage({super.key});
  @override
  ConsumerState<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends ConsumerState<AboutPage> {
  bool _checking = false;
  bool _checked = false;
  UpdateInfo? _update;
  String? _failure;
  bool _staged =
      false; // the found version is downloaded and checked, ready to install
  double? _progress; // a download is running (null with _downloading: its size isn't known)
  bool _downloading = false, _installing = false;

  /// An update the app can download and install itself (macOS, and a release that has the archive and its checksum).
  bool get _selfInstall =>
      isMacOS && _update?.zip != null && _update?.sha256 != null;

  Future<void> _download() async {
    final u = _update;
    if (u == null) return;
    final installer = ref.read(updateInstallerProvider);
    final blocked = installer.blockedReason();
    if (blocked != null) {
      setState(() => _failure = blocked);
      return;
    }
    setState(() {
      _downloading = true;
      _progress = 0;
      _failure = null;
    });
    try {
      await installer.download(
        u,
        progress: (v) {
          if (mounted) setState(() => _progress = v);
        },
      );
      if (mounted) setState(() => _staged = true);
    } on FetchError catch (e) {
      if (mounted) setState(() => _failure = e.message);
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _install() async {
    final u = _update;
    if (u == null) return;
    setState(() {
      _installing = true;
      _failure = null;
    });
    try {
      await ref.read(updateInstallerProvider).install(u.version, kAppVersion);
      await ref
          .read(nativeProvider)
          .terminateApp(); // the swap script waits for this process to end
    } on FetchError catch (e) {
      if (mounted) setState(() => _failure = e.message);
    } finally {
      if (mounted) setState(() => _installing = false);
    }
  }

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _checked = false;
      _update = null;
      _failure = null;
      _staged = false;
    });
    UpdateInfo? found;
    String? failure;
    try {
      found = await checkForUpdate(ref.read(fetcherProvider), kAppVersion);
    } on FetchError catch (e) {
      failure = e.message;
    }
    if (mounted) {
      setState(() {
        _checking = false;
        _checked = failure == null && found == null;
        _update = found;
        _failure = failure;
        _staged =
            found != null &&
            isMacOS &&
            ref.read(updateInstallerProvider).ready(kAppVersion) ==
                found.version;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final p = ref.watch(prefsProvider);
    final set = ref.read(prefsProvider.notifier).set;
    return settingsPage(
      context,
      title: l.about,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Panel(
            radius: Radii.card,
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [c.accentLight, c.accentDeep],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: c.accent.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    LucideIcons.shieldCheck,
                    size: 34,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.appName,
                        style: AppText.title.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l.version(kAppVersion),
                        style: AppText.body.copyWith(color: c.inkSecondary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.aboutTagline,
                        style: AppText.body.copyWith(color: c.inkSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SettingsSection(
          title: l.about,
          children: [
            FormRow(
              title: l.checkUpdates,
              subtitle: _downloading && _update != null
                  ? l.updateDownloading(
                      _update!.version,
                      ((_progress ?? 0) * 100).round(),
                    )
                  : _failure != null && _update != null
                  ? l.updateFailed(_failure!)
                  : _staged
                  ? l.updateReady(_update!.version)
                  : _update != null
                  ? l.updateAvailable(_update!.version)
                  : (_failure != null
                        ? l.updateCheckFailed(_failure!)
                        : (_checked ? l.upToDate : null)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_update != null) ...[
                    if (_selfInstall)
                      _staged
                          ? AppButton(
                              l.installUpdate,
                              kind: ButtonKind.solid,
                              compact: true,
                              busy: _installing,
                              onPressed: _install,
                            )
                          : AppButton(
                              l.downloadUpdate,
                              kind: ButtonKind.solid,
                              compact: true,
                              busy: _downloading,
                              onPressed: _download,
                            )
                    else
                      AppButton(
                        l.openReleasePage,
                        kind: ButtonKind.solid,
                        compact: true,
                        onPressed: () => launchUrl(Uri.parse(_update!.url)),
                      ),
                  ],
                  // With an update found there is nothing left to check: checking again would drop the found version, and a download
                  // in progress with it.
                  if (_update == null)
                    AppButton(
                      l.checkUpdates,
                      busy: _checking,
                      compact: true,
                      onPressed: _check,
                    ),
                ],
              ),
            ),
            ToggleRow(
              title: l.autoCheck,
              value: p.get(K.autoUpdateCheck),
              onChanged: (v) => set(K.autoUpdateCheck, v),
            ),
            ToggleRow(
              title: l.autoDownload,
              value: p.get(K.autoUpdateDownload),
              enabled: p.get(K.autoUpdateCheck),
              onChanged: (v) => set(K.autoUpdateDownload, v),
            ),
          ],
        ),
        if (ref.watch(legacyRootProvider).exists)
          SettingsSection(
            children: [
              FormRow(
                title: l.legacyRow,
                subtitle: l.legacyRowDesc,
                trailing: AppButton(
                  l.legacyImport,
                  compact: true,
                  onPressed: () => offerLegacyImport(context, ref, ask: false),
                ),
              ),
            ],
          ),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4),
          child: Text(
            l.geoCredit,
            style: AppText.secondary.copyWith(color: c.inkSecondary),
          ),
        ),
      ],
    );
  }
}
