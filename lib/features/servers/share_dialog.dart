import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/platform.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/toast.dart';
import '../../domain/share_export.dart';
import '../../domain/snapshot_builder.dart' show overrideRemote;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/services.dart' show repoProvider, secretsProvider;
import '../routing/rule_dialogs.dart' show MiddleEllipsis;
import '../shared/privacy.dart';

/// One file a server can be exported as: its name in the Export menu, and what is written.
typedef _Export = ({String label, String file, Uint8List bytes});

/// The system share sheet: the phones', and the Mac's. Windows and Linux have none worth offering, so there it is copy only.
final bool _canShareSheet = isMobile || isMacOS;

/// What a server's menu item says, by its protocol ([Server.kind]): Export with the export icon when it only has files, else Share &
/// export with the share icon (a link and a QR code, and files). Only a subscription is share-only (its menu says Share).
/// `short` is the label for a swipe button, which has no room for both words.
({String label, String short, IconData icon}) shareMenuOf(AppL10n l, String kind) => linkProtocols.contains(kind)
    ? (label: l.shareAndExport, short: l.share, icon: LucideIcons.share2)
    : (label: l.export, short: l.export, icon: LucideIcons.fileDown);

/// A server's share dialog: its link as a QR code and as text, and its files under Export. A server that only has files and has one
/// (OpenVPN) is exported at once, without a dialog.
Future<void> showShareServer(BuildContext context, WidgetRef ref, Server server) async {
  if (!await confirmOwner(context, ref) || !context.mounted) return;
  final l = AppL10n.of(context);
  final row = (await ref.read(repoProvider).servers()).where((r) => r.id == server.id).firstOrNull;
  if (row == null || !context.mounted) return;
  // The full options: what the database has, with the credentials from the secure store put back.
  final full = ref.read(secretsProvider).withCredentials(row.id, row.protocol, row.options);
  final name = row.name;
  String? link;
  final exports = <_Export>[];
  if (row.protocol == 'openvpn') {
    var profile = full;
    if (row.remoteOverride.trim().isNotEmpty) {
      try {
        profile = overrideRemote(full, row.remoteOverride);
      } on FormatException {
        // An override the service refuses too: the profile as imported.
      }
    }
    exports.add((label: l.exportOpenVpnProfile, file: fileNameOf(name, 'ovpn'), bytes: utf8.encode(profile)));
  } else {
    final Json o;
    try {
      o = Map<String, dynamic>.from(jsonDecode(full) as Map);
    } catch (_) {
      return;
    }
    if (linkProtocols.contains(row.protocol)) link = shareLink(name, o);
    exports.add((label: l.exportSingBoxJson, file: fileNameOf(name, 'json'), bytes: utf8.encode(singBoxJson(name, o))));
    if (wireGuardConf(o) case final conf?) {
      exports.add((label: l.exportWireGuardConf, file: fileNameOf(name, 'conf'), bytes: utf8.encode(conf)));
    }
  }
  if (!linkProtocols.contains(row.protocol) && exports.length == 1) return sendFile(context, exports.single.file, exports.single.bytes);
  await showAppDialog<void>(
    context,
    (_) => _ShareDialog(
      title: name,
      text: link,
      note: l.shareServerNote,
      exports: exports,
      // A protocol that has links, with a setting this one can't carry.
      problem: linkProtocols.contains(row.protocol) && link == null ? l.noConfigLink : null,
    ),
  );
}

/// A subscription's share dialog: its address as a QR code and as text.
Future<void> showShareSubscription(BuildContext context, WidgetRef ref, Subscription sub) async {
  final url = ref.read(secretsProvider).subscriptionUrl(sub.id) ?? '';
  if (url.isEmpty || !await confirmOwner(context, ref) || !context.mounted) return;
  final l = AppL10n.of(context);
  await showAppDialog<void>(context, (_) => _ShareDialog(title: sub.name, text: url, note: l.shareSubscriptionNote, exports: const []));
}

class _ShareDialog extends ConsumerStatefulWidget {
  const _ShareDialog({required this.title, required this.text, required this.note, required this.exports, this.problem});
  final String title;

  /// The link or address; null when there is none (then neither the QR code nor the line shows).
  final String? text;
  final String note;
  final List<_Export> exports;

  /// Why there is no link, when one was expected.
  final String? problem;

  @override
  ConsumerState<_ShareDialog> createState() => _ShareDialogState();
}

class _ShareDialogState extends ConsumerState<_ShareDialog> {
  final _card = GlobalKey();
  late final _code = widget.text == null ? null : _qr(widget.text!);

  /// The white card as a PNG (three times its size on screen, sharp enough to print), through the save dialog.
  Future<void> _sendImage() async {
    final boundary = _card.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) return;
    final image = await boundary.toImage(pixelRatio: 3);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (png == null || !mounted) return;
    await sendFile(context, fileNameOf(widget.title, 'png'), png.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final text = widget.text, code = _code, exports = widget.exports;
    final Widget? export = switch (exports.length) {
      0 => null,
      1 => SprButton(l.export, icon: LucideIcons.fileDown, onPressed: () => sendFile(context, exports.single.file, exports.single.bytes)),
      _ => SprMenuButton<int>(
        title: l.export,
        onSelected: (i) => sendFile(context, exports[i].file, exports[i].bytes),
        entries: [for (var i = 0; i < exports.length; i++) SprMenuOption<int>(i, exports[i].label, icon: LucideIcons.fileDown)],
        builder: (context, open, hover) => IgnorePointer(child: SprButton(l.export, icon: LucideIcons.fileDown, onPressed: () {})),
      ),
    };
    return SecureScreen(child: SprDialog(
      title: widget.title,
      subtitle: code != null ? l.qrScanHint : null,
      width: 400,
      footer: export == null ? null : Align(alignment: AlignmentDirectional.centerStart, child: export),
      actions: [SprButton(l.close, kind: SprButtonKind.solid, onPressed: () => Navigator.pop(context))],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (code != null) ...[
            Center(
              child: Stack(
                children: [
                  // Room on every side (so the card stays centered) for the button over its corner: a button past the Stack's own
                  // edge would not get taps.
                  Padding(padding: const EdgeInsets.all(12), child: RepaintBoundary(key: _card, child: _QrCard(code))),
                  // On the card's corner, and outside what is saved. A computer only: on a phone the code is there to be scanned, and
                  // the link's Share already hands over what it holds.
                  if (!isMobile)
                  PositionedDirectional(
                    end: 0,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle, border: Border.all(color: c.hairline)),
                      child: SprRoundButton(
                        icon: LucideIcons.download,
                        tooltip: l.saveImage,
                        onPressed: _sendImage,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],
          if (text != null)
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: context.controls.medium,
                    alignment: AlignmentDirectional.centerStart,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(color: c.control, borderRadius: BorderRadius.circular(Radii.row)),
                    child: MiddleEllipsis(text, style: context.t.mono.copyWith(color: c.inkSecondary)),
                  ),
                ),
                const SizedBox(width: 6),
                SprRoundButton(icon: LucideIcons.copy, tooltip: l.copy, size: SprSize.medium, onPressed: () => copySecret(context, ref, text)),
                if (_canShareSheet) const SizedBox(width: 6),
                if (_canShareSheet) SprRoundButton(icon: LucideIcons.share2, tooltip: l.share, size: SprSize.medium, onPressed: () => _shareText(context, text)),
              ],
            ),
          if (widget.problem != null) Text(widget.problem!, style: context.t.body.copyWith(color: c.ink)),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            // What is handed over unlocks the server or the subscription.
            child: Text(widget.note, style: context.t.label.copyWith(color: c.inkSecondary)),
          ),
        ],
      ),
    ));
  }
}

/// The QR code on white with a quiet zone, whatever the theme (what every scanner reads), the app's icon in the middle when there is
/// room for it.
class _QrCard extends StatelessWidget {
  const _QrCard(this.qr);
  final ({QrImage image, bool logo}) qr;

  @override
  Widget build(BuildContext context) {
    const side = 220.0;
    final n = qr.image.moduleCount, cell = side / n;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.onAccent, borderRadius: BorderRadius.circular(Radii.hero)),
      child: SizedBox.square(
        dimension: side,
        child: Stack(alignment: Alignment.center, children: [
          Positioned.fill(child: CustomPaint(painter: _QrPainter(qr.image, logo: qr.logo))),
          if (qr.logo)
            // One module of white around it, inside the cleared square.
            ClipRRect(
              borderRadius: BorderRadius.circular(cell * 1.6),
              child: Image.asset('assets/app_icon.png', width: (_logoCells(n) - 2) * cell, height: (_logoCells(n) - 2) * cell),
            ),
        ]),
      ),
    );
  }
}

Future<void> _shareText(BuildContext context, String text) =>
    SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: _origin(context)));

/// A phone's share sheet (which can also save it to the device); on a computer, the save dialog.
Future<void> sendFile(BuildContext context, String fileName, Uint8List bytes) async {
  if (isMobile) {
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(bytes, name: fileName, mimeType: 'application/octet-stream')],
      fileNameOverrides: [fileName],
      sharePositionOrigin: _origin(context),
    ));
    return;
  }
  final saved = await FilePicker.saveFile(fileName: fileName, bytes: bytes);
  if (saved != null && context.mounted) showToast(context, AppL10n.of(context).savedFile);
}

/// Where an iPad's share popover points: the middle of the window (it needs a place, and the dialog that was tapped is gone).
Rect? _origin(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return Rect.fromCenter(center: box.localToGlobal(box.size.center(Offset.zero)), width: 1, height: 1);
}

/// [data] as a QR code, or null when it is too long for one. High error correction leaves room for the icon in the middle; a link
/// too long for that gets the plain code at the lowest level, without the icon.
({QrImage image, bool logo})? _qr(String data) {
  for (final (level, logo) in const [(QrErrorCorrectLevel.high, true), (QrErrorCorrectLevel.low, false)]) {
    try {
      return (image: QrImage(QrCode(payload: QrPayload.fromString(data), errorCorrectLevel: level)), logo: logo);
    } on InputTooLongException {
      continue;
    }
  }
  return null;
}

/// The modules the icon covers: about a fifth of the side (a twentieth of the code, well within what high correction restores), odd
/// so it sits on the middle module.
int _logoCells(int n) => (n * 0.22).round() | 1;


/// Rounded modules, rounded finder eyes, and the middle left clear for the icon.
class _QrPainter extends CustomPainter {
  _QrPainter(this.image, {required this.logo});
  final QrImage image;
  final bool logo;
  static const _ink = Color(0xFF0F172A);

  @override
  void paint(Canvas canvas, Size size) {
    final n = image.moduleCount, cell = size.width / n;
    final ink = Paint()..color = _ink;
    bool inEye(int x, int y) => (x < 7 && y < 7) || (x >= n - 7 && y < 7) || (x < 7 && y >= n - 7);
    final lc = logo ? _logoCells(n) : 0, l0 = (n - lc) ~/ 2;
    bool inLogo(int x, int y) => logo && x >= l0 && x < l0 + lc && y >= l0 && y < l0 + lc;
    final dots = Path();
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (!image.isDark(y, x) || inEye(x, y) || inLogo(x, y)) continue;
        // Nearly the full cell: rounded, yet dense enough that a scanner still sees squares.
        dots.addRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x * cell, y * cell, cell, cell).deflate(cell * 0.06), Radius.circular(cell * 0.32)),
        );
      }
    }
    canvas.drawPath(dots, ink);
    for (final (ex, ey) in [(0, 0), (n - 7, 0), (0, n - 7)]) {
      final outer = Rect.fromLTWH(ex * cell, ey * cell, 7 * cell, 7 * cell);
      // The 7-module ring (one module thick) and the 3-module center, as the standard has them, with round corners.
      canvas.drawDRRect(
        RRect.fromRectAndRadius(outer, Radius.circular(cell * 2.2)),
        RRect.fromRectAndRadius(outer.deflate(cell), Radius.circular(cell * 1.4)),
        ink,
      );
      canvas.drawRRect(RRect.fromRectAndRadius(outer.deflate(cell * 2), Radius.circular(cell * 1.0)), ink);
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.image != image || old.logo != logo;
}
