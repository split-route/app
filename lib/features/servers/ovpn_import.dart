import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../domain/snapshot_builder.dart' show Secret;
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../state/services.dart' show apiProvider;
import '../../store/repository.dart' show StoreError;
import '../../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'server_dialogs.dart' show Labeled;

/// Imports the OpenVPN profile at [path] after the person has seen it: its server, a name, and the sign-in when it needs one. The
/// sign-in is optional: left empty, it is asked for when the server connects.
Future<void> showOpenVpnImport(BuildContext context, String path) => showAppDialog<void>(context, (_) => _OpenVpnImport(path: path));

class _OpenVpnImport extends ConsumerStatefulWidget {
  const _OpenVpnImport({required this.path});
  final String path;
  @override
  ConsumerState<_OpenVpnImport> createState() => _OpenVpnImportState();
}

class _OpenVpnImportState extends ConsumerState<_OpenVpnImport> {
  final _name = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _key = TextEditingController();
  String _file = '', _text = '';
  pb.TunnelCheck? _check;
  String? _error;
  bool _busy = false;
  bool _save = false; // off: the sign-in is asked for when it connects

  @override
  void initState() {
    super.initState();
    _load(widget.path);
  }

  @override
  void dispose() {
    for (final c in [_name, _user, _pass, _key]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Reads the file and asks the service whether it can run it: what it says shows here, before anything is saved.
  Future<void> _load(String path) async {
    setState(() {
      _check = null;
      _error = null;
    });
    try {
      final f = File(path);
      if (await f.length() > 8 << 20) throw const StoreError('The file is larger than 8 MB.');
      final text = utf8.decode(await f.readAsBytes(), allowMalformed: true);
      final file = path.split(RegExp(r'[\\/]')).last;
      final check = await ref.read(apiProvider).checkProfile(text);
      if (!mounted) return;
      setState(() {
        _file = file;
        _text = text;
        _check = check;
        _name.text = file.replaceFirst(RegExp(r'\.[^.]*$'), '');
        if (check.refused.isNotEmpty) _error = check.refused;
      });
    } on StoreError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on GrpcError catch (e) {
      if (mounted) setState(() => _error = e.message ?? 'The service refused it.');
    } on FileSystemException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _chooseAnother() async {
    final r = await FilePicker.pickFiles(type: FileType.any);
    final path = r.firstOrNull?.path;
    if (path != null && mounted) await _load(path);
  }

  Future<void> _import() async {
    setState(() => _busy = true);
    try {
      await ref
          .read(serversProvider.notifier)
          .addOpenVpn(
            _name.text.trim().isEmpty ? _file : _name.text.trim(),
            _text,
            signIn: _save ? Secret(username: _user.text, password: _pass.text, keyPassword: _key.text) : null,
          );
      if (mounted) Navigator.pop(context);
    } on StoreError catch (e) {
      if (mounted) setState(() => _fail(e.message));
    } on GrpcError catch (e) {
      if (mounted) setState(() => _fail(e.message ?? 'The service refused it.'));
    }
  }

  void _fail(String message) {
    _error = message;
    _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final check = _check;
    final auth = check?.needsAuth ?? false, key = check?.keyEncrypted ?? false;
    // Saving the sign-in means giving all of it: a half one would be refused at the first connection.
    final filled = (!auth || (_user.text.isNotEmpty && _pass.text.isNotEmpty)) && (!key || _key.text.isNotEmpty);
    final ok = check != null && check.refused.isEmpty && !_busy && (!_save || filled);
    void changed(String _) => setState(() {});
    return AppDialog(
      title: l.ovpnImportTitle,
      subtitle: l.ovpnImportSubtitle,
      width: 520,
      actions: [
        AppButton(l.cancel, onPressed: () => Navigator.pop(context)),
        AppButton(l.importBtn, kind: ButtonKind.solid, onPressed: ok ? _import : null),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              border: Border.all(color: c.hairline),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.fileText, color: c.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _file,
                        style: AppText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (check != null && check.remotes.isNotEmpty)
                        Text(
                          l.ovpnImportServer(check.remotes.first),
                          style: AppText.secondary.copyWith(color: c.inkSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AppButton(l.ovpnChooseAnother, onPressed: _busy ? null : _chooseAnother),
              ],
            ),
          ),
          Labeled(l.name, AppField(controller: _name)),
          if (auth || key)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  AppSwitch(value: _save, onChanged: (v) => setState(() => _save = v)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l.ovpnSaveSignIn, style: AppText.body.copyWith(color: c.ink))),
                ],
              ),
            ),
          if (_save && auth) ...[
            Labeled(l.signInUser, AppField(controller: _user, autofocus: true, onChanged: changed)),
            Labeled(
              l.signInPassword,
              AppField(controller: _pass, obscure: true, onChanged: changed, onSubmitted: (_) => ok ? _import() : null),
            ),
          ],
          if (_save && key) Labeled(l.signInKeyPassword, AppField(controller: _key, obscure: true, onChanged: changed)),
          if (_save)
            Row(
              children: [
                Icon(LucideIcons.lock, size: 14, color: c.inkSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l.ovpnImportSignInNote, style: AppText.secondary.copyWith(color: c.inkSecondary)),
                ),
              ],
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(LucideIcons.circleAlert, size: 16, color: c.danger),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_error!, style: AppText.body.copyWith(color: c.danger)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
