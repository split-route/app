import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../domain/deep_link.dart' show cleanLinkName;
import '../../domain/describe.dart' show protocolName;
import '../../domain/server_file.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../store/repository.dart' show StoreError;
import '../../wire/splitroute/v1/supervisor.pb.dart' as pb;
import 'server_dialogs.dart' show Labeled;

/// Shows what another VPN client's file holds ([nodes], read from [data]) before anything is saved. A certificate in it can need a
/// password first: the service then reads the file again with it.
Future<void> showFileImport(BuildContext context, String path, List<int> data, pb.Nodes nodes) =>
    showAppDialog<void>(context, (_) => _FileImport(path: path, data: data, nodes: nodes));

class _FileImport extends ConsumerStatefulWidget {
  const _FileImport({required this.path, required this.data, required this.nodes});
  final String path;
  final List<int> data;
  final pb.Nodes nodes;
  @override
  ConsumerState<_FileImport> createState() => _FileImportState();
}

class _FileImportState extends ConsumerState<_FileImport> {
  final _password = TextEditingController();
  late pb.Nodes _nodes = widget.nodes;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() job) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await job();
    } on StoreError catch (e) {
      _error = e.message;
    } on GrpcError catch (e) {
      _error = e.message ?? 'The service refused it.';
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _open() => _run(() async => _nodes = await ref.read(serversProvider.notifier).readFile(widget.path, widget.data, password: _password.text));

  Future<void> _import() => _run(() async {
    await ref.read(serversProvider.notifier).addNodes(_nodes);
    if (mounted) Navigator.pop(context);
  });

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final locked = _nodes.needsPassword;
    final go = _busy || (locked ? _password.text.isEmpty : _nodes.nodes.isEmpty) ? null : (locked ? _open : _import);
    Widget note(IconData icon, Color tone, String text) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 14, color: tone)),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: AppText.secondary.copyWith(color: tone))),
      ]),
    );
    return SprDialog(
      title: l.fileImportTitle,
      subtitle: cleanLinkName(fileNameOf(widget.path)),
      width: 520,
      actions: [
        SprButton(l.cancel, onPressed: () => Navigator.pop(context)),
        SprButton(locked ? l.fileOpen : l.importBtn, kind: SprButtonKind.solid, onPressed: go),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (locked)
          Labeled(
            l.filePassword,
            help: l.filePasswordNote,
            SprTextField(controller: _password, obscure: true, autofocus: true, onChanged: (_) => setState(() {}), onSubmitted: (_) => go?.call()),
          ),
        for (final n in _nodes.nodes)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(cleanLinkName(n.name), style: AppText.bodyStrong.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text('${protocolName(n.protocol)} · ${n.server}', style: AppText.secondary.copyWith(color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
              if (n.warning.isNotEmpty) Text(n.warning, style: AppText.secondary.copyWith(color: c.warning)),
            ]),
          ),
        if (_nodes.skipped.isNotEmpty) ...[
          Padding(padding: const EdgeInsets.only(top: 4, bottom: 2), child: Text(l.fileImportSkipped, style: AppText.secondary.copyWith(color: c.inkSecondary, fontWeight: FontWeight.w600))),
          for (final s in _nodes.skipped) Text('${s.label}: ${s.reason}', style: AppText.secondary.copyWith(color: c.inkSecondary)),
        ],
        if (!locked) note(LucideIcons.shieldAlert, c.warning, _nodes.signed ? l.fileImportSigned : l.openFilesMsg),
        if (_error != null) note(LucideIcons.circleAlert, c.danger, _error!),
      ]),
    );
  }
}
