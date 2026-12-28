import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/app_localizations.dart';
import '../../state/backup.dart';
import '../../store/backup.dart';
import '../servers/server_dialogs.dart' show Labeled;
import '../servers/share_dialog.dart' show sendFile;
import '../shared/privacy.dart';

/// Settings > General: everything of the app in one file, and back.
class BackupSection extends ConsumerWidget {
  const BackupSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);

    Future<void> save() async {
      if (!await confirmOwner(context, ref) || !context.mounted) return;
      final bytes = await showAppDialog<Uint8List>(context, (_) => const _PasswordDialog(null));
      if (bytes == null || !context.mounted) return;
      final day = DateFormat('yyyy-MM-dd', 'en').format(DateTime.now());
      try {
        await sendFile(context, 'splitroute-$day.$backupExtension', bytes);
      } catch (e) {
        if (context.mounted) showErrorToast(context, l.backupFailed, '$e');
      }
    }

    Future<void> restore() async {
      // Any file: Android and macOS don't know the extension.
      final picked = (await FilePicker.pickFiles(type: FileType.any)).firstOrNull?.path;
      if (picked == null || !context.mounted) return;
      final Uint8List file;
      try {
        file = await File(picked).readAsBytes();
      } on FileSystemException catch (e) {
        if (context.mounted) showErrorToast(context, l.backupNotOne, '$e');
        return;
      }
      if (context.mounted) await showAppDialog<void>(context, (_) => _PasswordDialog(file));
    }

    return SprSection(title: l.backup, children: [
      SprFormRow(title: l.backupSave, subtitle: l.backupSaveDesc, beside: true, trailing: SprButton(l.backupSaveGo, size: SprSize.small, onPressed: save)),
      SprFormRow(title: l.backupRestore, subtitle: l.backupRestoreDesc, beside: true, trailing: SprButton(l.backupChoose, size: SprSize.small, onPressed: restore)),
    ]);
  }
}

/// Asks for a new backup's password and makes it (popped with its bytes), or for [file]'s and restores it.
class _PasswordDialog extends ConsumerStatefulWidget {
  const _PasswordDialog(this.file);
  final Uint8List? file;

  @override
  ConsumerState<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends ConsumerState<_PasswordDialog> {
  final _password = TextEditingController(), _again = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _again.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy) return;
    final l = AppL10n.of(context);
    final file = widget.file, password = _password.text;
    final wrong = file != null ? null : (password.length < backupMinPassword ? l.backupShort : (password != _again.text ? l.backupDiffer : null));
    if (wrong != null) return setState(() => _error = wrong);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final actions = ref.read(backupProvider);
      if (file == null) {
        final made = await actions.make(password);
        if (mounted) Navigator.pop(context, made);
      } else {
        await actions.restore(file, password); // the app starts over, and this dialog goes with it
      }
    } catch (e) {
      debugPrint('backup: ${e.runtimeType}');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = switch (e) {
          BackupException(why: BackupFailure.password) => l.backupWrong,
          BackupException(why: BackupFailure.newer) => l.backupNewer,
          BackupException() => l.backupNotOne,
          _ => l.backupFailed,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final restoring = widget.file != null;
    Widget field(TextEditingController t, {bool first = false}) =>
        SprTextField(controller: t, obscure: true, autofocus: first, onSubmitted: (_) => _go());
    return PopScope(
      canPop: !_busy,
      child: SecureScreen(child: SprDialog(
        title: restoring ? l.backupRestore : l.backupSave,
        width: 420,
        actions: [
          SprButton(l.cancel, onPressed: _busy ? null : () => Navigator.pop(context)),
          SprButton(restoring ? l.backupRestoreGo : l.backupSaveGo, kind: restoring ? SprButtonKind.danger : SprButtonKind.solid, busy: _busy, onPressed: _go),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(restoring ? l.backupRestoreNote : l.backupSaveNote, style: AppText.body.copyWith(color: c.inkSecondary, height: 1.45)),
            const SizedBox(height: 14),
            Labeled(l.proxyPassword, field(_password, first: true)),
            if (!restoring) Labeled(l.backupAgain, field(_again)),
            AnimatedSize(
              duration: Motion.medium,
              alignment: Alignment.topCenter,
              child: _error == null ? const SizedBox(width: double.infinity) : Text(_error!, style: AppText.secondary.copyWith(color: c.danger)),
            ),
          ],
        ),
      )),
    );
  }
}
