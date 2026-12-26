import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../state/diagnosis.dart';
import '../servers/share_dialog.dart' show sendFile;

/// What the checks found, the settings and the logs, for whoever helps.
Future<void> showDiagnosticsReport(BuildContext context, WidgetRef ref) {
  final l = AppL10n.of(context), text = ref.read(diagnosisProvider.notifier).report();
  return showTextReport(context, title: l.whyReport, note: l.whyReportDesc, fileName: 'splitroute-report.txt', text: (_) => text);
}

/// Text to read before it is copied or sent: what is shown is what goes. With [choice] the person may put the addresses back, which
/// [text] is told.
Future<void> showTextReport(BuildContext context, {required String title, required String note, required String fileName, required Future<String> Function(bool full) text, bool choice = false}) =>
    showAppDialog<void>(context, (_) => _TextReport(title: title, note: note, fileName: fileName, text: text, choice: choice));

class _TextReport extends StatefulWidget {
  const _TextReport({required this.title, required this.note, required this.fileName, required this.text, required this.choice});
  final String title, note, fileName;
  final Future<String> Function(bool full) text;
  final bool choice;

  @override
  State<_TextReport> createState() => _TextReportState();
}

class _TextReportState extends State<_TextReport> {
  bool _full = false;
  String? _text;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final full = _full, text = await widget.text(full);
    if (mounted && full == _full) setState(() => _text = text);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final text = _text;
    return SprDialog(
      title: widget.title,
      subtitle: widget.note,
      width: 560,
      actions: [
        SprButton(l.cancel, onPressed: () => Navigator.pop(context)),
        SprButton(
          isMobile ? l.share : l.save,
          icon: isMobile ? LucideIcons.share2 : LucideIcons.download,
          onPressed: text == null ? null : () => sendFile(context, widget.fileName, Uint8List.fromList(utf8.encode(text))),
        ),
        SprButton(
          l.copy,
          kind: SprButtonKind.solid,
          icon: LucideIcons.copy,
          onPressed: text == null
              ? null
              : () async {
                  await Clipboard.setData(ClipboardData(text: text));
                  if (!context.mounted) return;
                  showToast(context, l.copied);
                  Navigator.pop(context);
                },
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.choice) ...[
            SprSection(
              boxed: false,
              gap: 0,
              children: [
                SprToggleRow(
                  title: l.logsAddresses,
                  subtitle: l.logsAddressesDesc,
                  value: _full,
                  onChanged: (v) {
                    setState(() => _full = v);
                    _load();
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          SprPanel(
            padding: const EdgeInsets.all(12),
            child: text == null
                ? const SizedBox(height: 120, child: Center(child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))))
                : Directionality(
                    textDirection: TextDirection.ltr,
                    child: SizedBox(width: double.infinity, child: SelectableText(text, style: AppText.mono(12, 400).copyWith(color: context.c.ink, height: 1.5))),
                  ),
          ),
        ],
      ),
    );
  }
}
