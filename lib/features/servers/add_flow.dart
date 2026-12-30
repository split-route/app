import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/platform.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/toast.dart';
import '../../domain/deep_link.dart' show LinkImport, asciiHostOf, cleanLinkName, isSubscriptionLink;
import '../../domain/server_file.dart';
import '../../l10n/app_localizations.dart';
import '../../native/native_api.dart' show ScreenCaptureDenied;
import '../../state/app_state.dart';
import '../../state/services.dart' show apiProvider, nativeProvider;
import '../../store/repository.dart' show StoreError;
import '../../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'file_import.dart';
import 'ovpn_import.dart';
import 'server_dialogs.dart' show showAddManually, showAddSubscription;

enum _How { clipboard, file, subscription, manual }

/// Scanning with the camera: phones and Macs (mobile_scanner has no Windows or Linux camera).
final bool canScanQr = Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

/// QR codes in an image file: Vision on a Mac, the scanner's own reader on Android. No camera, no permission.
final bool canReadQrImage = isMacOS || isAndroid;

/// QR codes in the clipboard's image (a ⌘⌃⇧4 screenshot, an image copied in Finder or a browser) and on the screen: a Mac only.
final bool canReadQrClipboard = isMacOS;
final bool canReadQrScreen = isMacOS;

/// Whether there is any way to add from a QR code here (the QR button).
final bool canAddFromQr = canScanQr || canReadQrImage;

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

/// The QR button: asks where the code is, then reads it. With one way only (an iPhone's camera) there is nothing to ask.
Future<void> showAddFromQr(BuildContext context, WidgetRef ref) async {
  final l = AppL10n.of(context);
  final ways = <(IconData, String, Future<void> Function(BuildContext, WidgetRef))>[
    if (canScanQr) (LucideIcons.scanLine, l.addQrCamera, scanQrAndImport),
    if (canReadQrImage) (LucideIcons.qrCode, l.addQrImage, qrImageAndImport),
    if (canReadQrScreen) (LucideIcons.scanQrCode, l.addQrScreen, qrScreenAndImport),
  ];
  final go = ways.length == 1
      ? ways.single.$3
      : await showAppDialog<Future<void> Function(BuildContext, WidgetRef)>(
          context,
          (ctx) => SprDialog(
            title: l.addScanQr,
            width: 420,
            scrollable: false,
            // As in the Add dialog: the icons line up with the title.
            bodyPadding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
            actions: [SprButton(l.cancel, onPressed: () => Navigator.pop(ctx))],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [for (final (icon, label, way) in ways) HowRow(icon: icon, label: label, onTap: () => Navigator.pop(ctx, way))],
            ),
          ),
        );
  if (go != null && context.mounted) await go(context, ref);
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

/// The person selects a part of the screen, and what the QR codes in it hold is imported like pasted text.
Future<void> qrScreenAndImport(BuildContext context, WidgetRef ref) async {
  final l = AppL10n.of(context);
  final List<String>? codes;
  try {
    codes = await ref.read(nativeProvider).readScreenQr();
  } on ScreenCaptureDenied {
    if (!context.mounted) return;
    final r = await showConfirm(context, title: l.qrScreenDeniedTitle, message: l.qrScreenDeniedMsg, confirmLabel: l.openSystemSettings);
    if (r.ok) await launchUrl(Uri.parse('x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture'));
    return;
  } on PlatformException catch (e) {
    debugPrint('qr.screen: $e');
    if (context.mounted) showErrorToast(context, l.qrScreenFailed, e.message ?? e.code);
    return;
  }
  if (codes == null || !context.mounted) return; // cancelled
  if (codes.isEmpty) return showToast(context, l.qrNotFound);
  await _importScanned(context, ref, codes.join('\n'));
}

/// The text of every QR code in the image file at [path]: null when it can not be read as an image.
Future<List<String>?> _qrOfFile(WidgetRef ref, String path) async {
  if (!isAndroid) return ref.read(nativeProvider).readQr(path: path);
  final scanner = MobileScannerController(autoStart: false);
  try {
    final found = await scanner.analyzeImage(path, formats: const [BarcodeFormat.qrCode]);
    return [for (final b in found?.barcodes ?? const <Barcode>[]) ?b.rawValue];
  } on MobileScannerBarcodeException {
    return null;
  } finally {
    await scanner.dispose();
  }
}

/// Imports what the QR codes in an image hold, one per line (a page of codes is a list). A toast says when there is none.
Future<void> _importQrImage(BuildContext context, WidgetRef ref, String path) async {
  final codes = await _qrOfFile(ref, path);
  if (!context.mounted) return;
  final l = AppL10n.of(context);
  if (codes == null || codes.isEmpty) return showToast(context, codes == null ? l.qrImageUnreadable : l.qrNotFound);
  await _importScanned(context, ref, codes.join('\n'));
}

/// [_tryText] with a toast that stays until it ends (fetching a subscription can take a while), then one that says it was added.
/// [qr]: the text came from a QR code.
Future<_Next?> _tryTextShown(BuildContext context, WidgetRef ref, String text, {required bool qr, required String done}) async {
  final l = AppL10n.of(context);
  final work = _tryText(ref, text);
  final sub = isSubscriptionLink(text.trim());
  showToast(context, qr ? (sub ? l.qrFetching : l.qrAdding) : (sub ? l.pasteFetching : l.pasteAdding), until: work);
  final next = await work;
  if (next == null && context.mounted) showToast(context, done);
  return next;
}

/// Imports what a QR code held.
Future<void> _importScanned(BuildContext context, WidgetRef ref, String text) async {
  final next = await _tryTextShown(context, ref, text, qr: true, done: AppL10n.of(context).qrImported);
  if (context.mounted) await _handOver(context, next);
}

Future<void> _handOver(BuildContext context, _Next? next) async {
  if (next != null && context.mounted) await (next.how == _How.subscription ? showAddSubscription(context, url: next.text) : showAddManually(context, text: next.text));
}

/// Reads the clipboard and imports it: true when done, a [_Next] when the person has to take over, null when it was empty.
///
/// An image with a QR code wins over the text beside it: an image copied in Finder comes with its file's name as the text, one copied in
/// a browser may come with its address.
Future<Object?> _fromClipboard(BuildContext context, WidgetRef ref) async {
  final done = AppL10n.of(context).pasteImported;
  final codes = canReadQrClipboard ? await ref.read(nativeProvider).readQr() : null;
  if (!context.mounted) return null;
  if (codes != null && codes.isNotEmpty) return await _tryTextShown(context, ref, codes.join('\n'), qr: true, done: done) ?? true;
  final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim() ?? '';
  if (!context.mounted) return null;
  final next = text.isEmpty ? null : await _tryTextShown(context, ref, text, qr: false, done: done);
  if (text.isNotEmpty && next == null) return true;
  // An image without a code, and no text that is worth a dialog.
  final noCode = codes != null && next?.how != _How.subscription;
  if (next != null && !noCode) return next;
  if (context.mounted) showToast(context, noCode ? AppL10n.of(context).qrNotFound : AppL10n.of(context).clipboardEmpty);
  return null;
}

var _pasting = false;

/// Paste (⌘V, Ctrl+V) with no text field in focus: imports the clipboard, as the Add dialog's first choice does.
Future<void> pasteAndImport(BuildContext context, WidgetRef ref) async {
  if (_pasting) return;
  _pasting = true;
  try {
    final r = await _fromClipboard(context, ref);
    if (!context.mounted || r == null) return;
    if (r is _Next) await _handOver(context, r);
  } finally {
    _pasting = false;
  }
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
      (_How.subscription, LucideIcons.link, l.addSubscription),
      (_How.file, LucideIcons.fileDown, l.addImportFile),
      (_How.manual, LucideIcons.pencil, l.addManually),
    ];
    final dialog = SprDialog(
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
    // Paste is the first choice's shortcut.
    void paste() {
      if (!_busy) _clipboard();
    }

    return CallbackShortcuts(
      bindings: {SingleActivator(LogicalKeyboardKey.keyV, meta: isApple, control: !isApple, includeRepeats: false): paste},
      child: Focus(autofocus: true, child: dialog),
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
  final paths = [for (final f in await FilePicker.pickFiles(type: FileType.any)) ?f.path];
  if (paths.isNotEmpty && context.mounted) await importFiles(context, ref, paths);
}

final _imageFile = RegExp(r'\.(png|jpe?g|heic|gif|tiff?|bmp|webp)$', caseSensitive: false);

/// Files the system asked the app to open. Another app can send them too, so nothing is added before the person agrees: an OpenVPN
/// profile or another VPN client's file by itself has its own dialog for that, anything else is asked here.
Future<void> importOpenedFiles(BuildContext context, WidgetRef ref, List<String> paths) async {
  try {
    ref.read(navProvider.notifier).go(Destination.servers);
    if (paths.length > 1 || !paths.single.toLowerCase().endsWith('.ovpn') && !isClientFile(paths.single)) {
      final l = AppL10n.of(context);
      const shown = 8;
      final names = [for (final p in paths.take(shown)) cleanLinkName(fileNameOf(p)), if (paths.length > shown) '…'].join('\n');
      final r = await showConfirm(context, title: l.openFilesTitle(paths.length), message: '${l.openFilesMsg}\n\n$names', confirmLabel: l.importBtn);
      if (!r.ok || !context.mounted) return;
    }
    await importFiles(context, ref, paths);
  } finally {
    if (isAndroid) await _deleteCopies(paths);
  }
}

/// Android's copies of opened files hold keys: they go once read, each with the folder made for it.
Future<void> _deleteCopies(List<String> paths) async {
  for (final p in paths) {
    try {
      await File(p).parent.delete(recursive: true);
    } on FileSystemException catch (e) {
      debugPrint('deleting an opened file: $e');
    }
  }
}

/// Imports the files at [paths]. One OpenVPN profile has its own dialog: what it is, a name, and the sign-in (optional), before anything
/// is saved. Of several files every valid one is added with no dialog (a sign-in is asked for when the server connects), and what could
/// not be is listed at the end.
Future<void> importFiles(BuildContext context, WidgetRef ref, List<String> paths) async {
  if (paths.length == 1) {
    final path = paths.single;
    if (canReadQrImage && _imageFile.hasMatch(path)) return _importQrImage(context, ref, path);
    var openVpn = false;
    pb.Nodes? ask;
    var data = const <int>[];
    await _run(context, () async {
      data = await readServerBytes(path);
      openVpn = isOpenVpnFile(path, serverText(data));
      if (openVpn) return;
      final nodes = await ref.read(serversProvider.notifier).readFile(path, data);
      if (nodes.needsPassword || nodes.signed || isClientFile(path) && nodes.nodes.isNotEmpty) {
        ask = nodes;
      } else {
        await _addNodes(ref, path, nodes);
      }
    });
    if (!context.mounted) return;
    if (openVpn) return showOpenVpnImport(context, path);
    if (ask case final nodes?) await showFileImport(context, path, data, nodes);
    return;
  }
  final ids = <String>[];
  final failed = <String>[];
  for (final path in paths) {
    try {
      ids.addAll(await _addFile(ref, path, test: false));
    } on StoreError catch (e) {
      failed.add('${fileNameOf(path)}: ${e.message}');
    } on GrpcError catch (e) {
      failed.add('${fileNameOf(path)}: ${e.message ?? 'The service refused it.'}');
    } on FileSystemException catch (e) {
      failed.add('${fileNameOf(path)}: ${e.message}');
    }
  }
  unawaited(ref.read(serversProvider.notifier).testAfterSync(ids));
  if (!context.mounted) return;
  final l = AppL10n.of(context);
  if (failed.isEmpty) return showToast(context, l.filesImported(ids.length));
  await showAppDialog<void>(
    context,
    (ctx) => SprDialog(
      title: l.filesImported(ids.length),
      subtitle: l.filesNotImported(failed.length),
      width: 460,
      actions: [SprButton(l.close, onPressed: () => Navigator.pop(ctx))],
      child: Text(failed.join('\n\n'), style: AppText.body.copyWith(color: ctx.c.inkSecondary)),
    ),
  );
}

/// Adds the servers of one file and returns their IDs; throws when there is none.
Future<List<String>> _addFile(WidgetRef ref, String path, {bool test = true}) async {
  final n = ref.read(serversProvider.notifier);
  if (canReadQrImage && _imageFile.hasMatch(path)) {
    return _addNodes(ref, path, await ref.read(apiProvider).parseLinks((await _qrOfFile(ref, path) ?? const []).join('\n')), test: test);
  }
  final data = await readServerBytes(path);
  final text = serverText(data);
  if (isOpenVpnFile(path, text)) return [await n.addOpenVpn(serverNameOf(path), text, test: test)];
  final nodes = await n.readFile(path, data);
  if (nodes.needsPassword) throw const StoreError('A certificate in it needs its password: import this file by itself.');
  return _addNodes(ref, path, nodes, test: test);
}

Future<List<String>> _addNodes(WidgetRef ref, String path, pb.Nodes nodes, {bool test = true}) async {
  final name = serverNameOf(path);
  // A WireGuard file has no name for its server; a profile does.
  final r = await ref.read(serversProvider.notifier).addNodes(nodes, wireGuardName: name.isEmpty || isClientFile(path) ? null : name, test: test);
  if (r.added == 0) throw StoreError(r.skipped.isEmpty ? 'No server found in the file.' : r.skipped.join('\n'));
  return r.ids;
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
