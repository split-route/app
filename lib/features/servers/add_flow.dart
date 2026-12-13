import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/toast.dart';
import '../../domain/deep_link.dart' show LinkImport, asciiHostOf;
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../store/repository.dart' show StoreError;
import 'server_dialogs.dart' show showAddManually, showAddSubscription;

enum _How { clipboard, qr, file, subscription, manual }

/// Scanning is for phones; a desktop has no use for it.
final bool canScanQr = Platform.isAndroid || Platform.isIOS;

/// Where an import that could not finish lands: the dialog for that kind of thing, with what was read already in it.
class _Next {
  const _Next(this.how, this.text);
  final _How how;
  final String text;
}

/// The Add button: asks how to add, then does it (a sheet on a phone, a dialog elsewhere).
Future<void> showAddServers(BuildContext context, WidgetRef ref) async {
  final r = await showAppDialog<Object>(context, (_) => _AddHowDialog(importClipboard: () => _fromClipboard(context, ref)));
  if (r == null || !context.mounted) return;
  switch (r) {
    case _Next(:final how, :final text):
      await (how == _How.subscription ? showAddSubscription(context, url: text) : showAddManually(context, text: text));
    case _How.qr:
      await scanQrAndImport(context, ref);
    case _How.file:
      await _importFile(context, ref);
    case _How.subscription:
      await showAddSubscription(context);
    case _How.manual:
      await showAddManually(context);
    default:
      break; // the clipboard was imported
  }
}

/// A link that asks to add something (see `parseDeepLink`): says what it asks, adds nothing until the person agrees, then imports it
/// like pasted text. The host is shown in ASCII, so a look-alike letter can not pass for another.
Future<void> importFromLink(BuildContext context, WidgetRef ref, LinkImport link) async {
  final l = AppL10n.of(context);
  final web = _isSubscriptionLink(link.data);
  final String message;
  if (web) {
    final host = asciiHostOf(link.data) ?? '';
    message = l.linkAddSubscriptionMsg(host) + (link.name.isEmpty ? '' : '\n${l.linkNameLine(link.name)}');
  } else {
    message = l.linkAddServersMsg + (link.name.isEmpty ? '' : '\n${l.linkNameLine(link.name)}');
  }
  final r = await showConfirm(context, title: web ? l.linkAddSubscriptionTitle : l.linkAddServersTitle, message: message, confirmLabel: l.add);
  if (!r.ok || !context.mounted) return;
  ref.read(navProvider.notifier).go(Destination.servers);
  final n = ref.read(serversProvider.notifier);
  try {
    if (web) {
      if (await n.addSubscription(link.name, link.data) != null) return;
    } else if ((await n.addFromText(link.data)).added > 0) {
      return;
    }
  } on StoreError {
    // handed over below
  } on GrpcError {
    // handed over below
  }
  if (!context.mounted) return;
  // It did not go through (the address did not answer, the text held no server): the dialog for that, with what came in it.
  await (web ? showAddSubscription(context, url: link.data) : showAddManually(context, text: link.data));
}

/// Scans a QR code with the camera and imports what it holds like pasted text.
Future<void> scanQrAndImport(BuildContext context, WidgetRef ref) async {
  final text = await showAppDialog<String>(context, (_) => const _QrDialog());
  if (text == null || !context.mounted) return;
  final next = await _tryText(ref, text);
  if (next != null && context.mounted) await (next.how == _How.subscription ? showAddSubscription(context, url: next.text) : showAddManually(context, text: next.text));
}

/// Reads the clipboard and imports it: true when done, a [_Next] when the person has to take over, null when it was empty.
Future<Object?> _fromClipboard(BuildContext context, WidgetRef ref) async {
  final d = await Clipboard.getData(Clipboard.kTextPlain);
  if (!context.mounted) return null;
  final text = d?.text?.trim() ?? '';
  if (text.isEmpty) {
    showToast(context, AppL10n.of(context).clipboardEmpty);
    return null;
  }
  return await _tryText(ref, text) ?? true;
}

class _AddHowDialog extends StatefulWidget {
  const _AddHowDialog({required this.importClipboard});

  /// Imports the clipboard; the sheet shows progress meanwhile.
  /// Returns a [_Next] when the person has to take over, true when it was imported, null when there was nothing to import.
  final Future<Object?> Function() importClipboard;

  @override
  State<_AddHowDialog> createState() => _AddHowDialogState();
}

class _AddHowDialogState extends State<_AddHowDialog> {
  bool _busy = false;

  Future<void> _clipboard() async {
    setState(() => _busy = true);
    final r = await widget.importClipboard();
    if (!mounted) return;
    // Imported, or it needs the person: either way the sheet is done. An empty clipboard (said by a toast) keeps it open.
    if (r == null) return setState(() => _busy = false);
    Navigator.pop(context, r);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final options = <(_How, IconData, String)>[
      (_How.clipboard, LucideIcons.clipboardPaste, l.addFromClipboard),
      if (canScanQr) (_How.qr, LucideIcons.scanLine, l.addScanQr),
      (_How.subscription, LucideIcons.link, l.addSubscription),
      (_How.file, LucideIcons.fileDown, l.addImportFile),
      (_How.manual, LucideIcons.pencil, l.addManually),
    ];
    return AppDialog(
      title: l.addHow,
      width: 420,
      scrollable: false,
      // The rows have 10 px of their own: the icons line up with the title.
      bodyPadding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
      actions: [AppButton(l.cancel, onPressed: _busy ? null : () => Navigator.pop(context))],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (how, icon, label) in options)
            HowRow(
              icon: icon,
              label: label,
              busy: _busy && how == _How.clipboard,
              onTap: _busy ? null : (how == _How.clipboard ? _clipboard : () => Navigator.pop(context, how)),
            ),
        ],
      ),
    );
  }
}

/// One choice of an "add" dialog: an icon, a title, and an optional line of help. Shared with the routing page's Add dialog.
class HowRow extends StatelessWidget {
  const HowRow({super.key, required this.icon, required this.label, required this.onTap, this.help, this.busy = false});
  final IconData icon;
  final String label;
  final String? help;
  final VoidCallback? onTap;

  /// Progress in place of the chevron.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      // The same states as the other sheets' rows: the pressed fill on a touch, the hover fill under a mouse or the keyboard's focus.
      builder: (_, hover, pressed, focused) => AnimatedContainer(
        duration: kFast,
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(color: pressed ? c.control : (hover || focused ? c.hover : Colors.transparent), borderRadius: BorderRadius.circular(12)),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 18, color: c.accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: AppText.bodyStrong.copyWith(color: c.ink)),
                if (help != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(help!, style: AppText.secondary.copyWith(color: c.inkSecondary))),
              ]),
            ),
            if (busy)
              SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: c.accent))
            else
              Icon(Directionality.of(context) == TextDirection.rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight, size: 14, color: c.inkSecondary),
          ],
        ),
      ),
    );
  }
}

class _QrDialog extends StatefulWidget {
  const _QrDialog();
  @override
  State<_QrDialog> createState() => _QrDialogState();
}

class _QrDialogState extends State<_QrDialog> {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return AppDialog(
      title: l.addScanQr,
      width: 420,
      scrollable: false,
      actions: [AppButton(l.cancel, onPressed: () => Navigator.pop(context))],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 280,
              child: MobileScanner(
                controller: _controller,
                onDetect: (capture) {
                  final text = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
                  if (text == null || _done) return;
                  _done = true;
                  Navigator.pop(context, text);
                },
                errorBuilder: (_, _) => Center(child: Text(l.qrFailed, style: AppText.body.copyWith(color: c.danger))),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(l.qrHint, textAlign: TextAlign.center, style: AppText.secondary.copyWith(color: c.inkSecondary)),
        ],
      ),
    );
  }
}

/// Text that is one http or https address is a subscription; anything else (share links, sing-box JSON, a WireGuard file) goes to the core's
/// importer, which says what it found.
bool _isSubscriptionLink(String text) {
  final t = text.trim();
  if (t.contains(RegExp(r'\s'))) return false;
  final u = Uri.tryParse(t);
  return u != null && const {'http', 'https'}.contains(u.scheme) && u.host.isNotEmpty;
}

/// Imports text that is a subscription link or holds servers. Null when it worked; otherwise where the person goes on from: a
/// subscription link that did not answer opens the subscription dialog with the address in it, anything else the manual dialog with the
/// text in it (its Add button says what is wrong).
Future<_Next?> _tryText(WidgetRef ref, String text) async {
  final t = text.trim();
  final n = ref.read(serversProvider.notifier);
  final sub = _isSubscriptionLink(t);
  try {
    if (sub) {
      if (await n.addSubscription('', t) != null) return null;
    } else {
      final r = await n.addFromText(t);
      if (r.added > 0) return null;
    }
  } on StoreError {
    // handed over below
  } on GrpcError {
    // handed over below
  }
  return _Next(sub ? _How.subscription : _How.manual, t);
}

Future<void> _importFile(BuildContext context, WidgetRef ref) async {
  final r = await FilePicker.pickFiles(type: FileType.any);
  final path = r.firstOrNull?.path;
  if (path == null || !context.mounted) return;
  await _run(context, () async {
    final f = File(path);
    if (await f.length() > 8 << 20) throw const StoreError('The file is larger than 8 MB.');
    final text = utf8.decode(await f.readAsBytes(), allowMalformed: true);
    final name = path.split(RegExp(r'[\\/]')).last;
    final n = ref.read(serversProvider.notifier);
    // An OpenVPN profile has its own steps; everything else (share links, a WireGuard file, sing-box JSON) is read like pasted text.
    if (name.toLowerCase().endsWith('.ovpn')) {
      await n.addOpenVpn(name.replaceFirst(RegExp(r'\.[^.]*$'), ''), text);
    } else {
      final res = await n.addFromText(text);
      if (res.added == 0) throw StoreError(res.skipped.isEmpty ? 'No server found in the file.' : res.skipped.join('\n'));
    }
  });
}

/// Runs an import; what goes wrong is said in a dialog.
Future<void> _run(BuildContext context, Future<void> Function() job) async {
  try {
    await job();
  } on StoreError catch (e) {
    if (context.mounted) await _fail(context, e.message);
  } on GrpcError catch (e) {
    if (context.mounted) await _fail(context, e.message ?? 'The service refused it.');
  } on FileSystemException catch (e) {
    if (context.mounted) await _fail(context, e.message);
  }
}

Future<void> _fail(BuildContext context, String message) =>
    showConfirm(context, title: AppL10n.of(context).addServers, message: message, confirmLabel: AppL10n.of(context).close, hideCancel: true);
