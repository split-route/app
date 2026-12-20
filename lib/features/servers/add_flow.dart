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
import '../../domain/deep_link.dart' show LinkImport, asciiHostOf, isSubscriptionLink;
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/services.dart' show nativeProvider;
import '../../store/repository.dart' show StoreError;
import 'ovpn_import.dart';
import 'server_dialogs.dart' show showAddManually, showAddSubscription;

enum _How { clipboard, qr, qrImage, file, subscription, manual }

/// Scanning with the camera: phones and Macs (mobile_scanner has no Windows or Linux camera).
final bool canScanQr = Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

/// A Mac also reads QR codes in an image (a file, or a ⌘⌃⇧4 screenshot on the clipboard), with Vision: no camera, no permission.
final bool canReadQrImage = Platform.isMacOS;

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
    case _How.qrImage:
      await qrImageAndImport(context, ref);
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
  final web = isSubscriptionLink(link.data);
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
  await _importScanned(context, ref, text);
}

/// Picks an image and imports what its QR codes hold like pasted text (see [canReadQrImage]).
Future<void> qrImageAndImport(BuildContext context, WidgetRef ref) async {
  final r = await FilePicker.pickFiles(type: FileType.image);
  final path = r.firstOrNull?.path;
  if (path == null || !context.mounted) return;
  await _importQrImage(context, ref, path);
}

/// What the QR codes in the image at [path] (null: the clipboard's) hold, one per line (a page of codes is a list). [image] is false
/// when there is no image to read; [text] is null when there is nothing to import, which a toast has said (except for no image on the
/// clipboard, which its caller says).
Future<({bool image, String? text})> _readQr(BuildContext context, WidgetRef ref, String? path) async {
  final codes = await ref.read(nativeProvider).readQr(path: path);
  if (!context.mounted) return (image: codes != null, text: null);
  final l = AppL10n.of(context);
  if (codes == null) {
    if (path != null) showToast(context, l.qrImageUnreadable);
    return (image: false, text: null);
  }
  if (codes.isEmpty) showToast(context, l.qrNotFound);
  return (image: true, text: codes.isEmpty ? null : codes.join('\n'));
}

Future<void> _importQrImage(BuildContext context, WidgetRef ref, String path) async {
  final text = (await _readQr(context, ref, path)).text;
  if (text != null && context.mounted) await _importScanned(context, ref, text);
}

Future<void> _importScanned(BuildContext context, WidgetRef ref, String text) async {
  final next = await _tryText(ref, text);
  if (next != null && context.mounted) await (next.how == _How.subscription ? showAddSubscription(context, url: next.text) : showAddManually(context, text: next.text));
}

/// Reads the clipboard and imports it: true when done, a [_Next] when the person has to take over, null when it was empty.
Future<Object?> _fromClipboard(BuildContext context, WidgetRef ref) async {
  final d = await Clipboard.getData(Clipboard.kTextPlain);
  if (!context.mounted) return null;
  final text = d?.text?.trim() ?? '';
  if (text.isEmpty) {
    // No text: a screenshot of a QR code (⌘⌃⇧4) is read where that can be done.
    if (canReadQrImage) {
      final qr = await _readQr(context, ref, null);
      if (qr.text != null) return await _tryText(ref, qr.text!) ?? true;
      if (qr.image || !context.mounted) return null; // an image without a code: said by a toast
    }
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
      if (canReadQrImage) (_How.qrImage, LucideIcons.qrCode, l.addQrImage),
      (_How.subscription, LucideIcons.link, l.addSubscription),
      (_How.file, LucideIcons.fileDown, l.addImportFile),
      (_How.manual, LucideIcons.pencil, l.addManually),
    ];
    return SprDialog(
      title: l.addHow,
      width: 420,
      scrollable: false,
      // The rows have 10 px of their own: the icons line up with the title.
      bodyPadding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
      actions: [SprButton(l.cancel, onPressed: _busy ? null : () => Navigator.pop(context))],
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
    return SprPressable(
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
    return SprDialog(
      title: l.addScanQr,
      width: 420,
      scrollable: false,
      actions: [SprButton(l.cancel, onPressed: () => Navigator.pop(context))],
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

/// Imports text that is a subscription link or holds servers. Null when it worked; otherwise where the person goes on from: a
/// subscription link that did not answer opens the subscription dialog with the address in it, anything else the manual dialog with the
/// text in it (its Add button says what is wrong).
Future<_Next?> _tryText(WidgetRef ref, String text) async {
  final t = text.trim();
  final n = ref.read(serversProvider.notifier);
  final sub = isSubscriptionLink(t);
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
  // An OpenVPN profile has its own dialog: what it is, a name, and the sign-in (optional), before anything is saved.
  if (path.toLowerCase().endsWith('.ovpn')) return showOpenVpnImport(context, path);
  // An image is read for its QR codes where that can be done.
  if (canReadQrImage && RegExp(r'\.(png|jpe?g|heic|gif|tiff?|bmp|webp)$', caseSensitive: false).hasMatch(path)) {
    await _importQrImage(context, ref, path);
    return;
  }
  await _run(context, () async {
    final f = File(path);
    if (await f.length() > 8 << 20) throw const StoreError('The file is larger than 8 MB.');
    final text = utf8.decode(await f.readAsBytes(), allowMalformed: true);
    // Everything but an OpenVPN profile (share links, a WireGuard file, sing-box JSON) is read like pasted text.
    final res = await ref.read(serversProvider.notifier).addFromText(text);
    if (res.added == 0) throw StoreError(res.skipped.isEmpty ? 'No server found in the file.' : res.skipped.join('\n'));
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
