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
import '../shared/privacy.dart' show SecureScreen;
import 'server_dialogs.dart' show Labeled;

/// Shows what another VPN client's file holds ([nodes], read from [data]) before anything is saved. A certificate in it can need a
/// password first: the service then reads the file again with it.
Future<void> showFileImport(BuildContext context, String path, List<int> data, pb.Nodes nodes) =>
    showAppDialog<void>(context, (_) => SecureScreen(child: _FileImport(path: path, data: data, nodes: nodes)));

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
    return SprDialog(
      title: l.fileImportTitle,
      subtitle: cleanLinkName(fileNameOf(widget.path)),
      width: 520,
      actions: [
        SprButton(l.cancel, onPressed: () => Navigator.pop(context)),
        SprButton(locked ? l.fileOpen : l.importBtn, kind: SprButtonKind.solid, onPressed: go),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (locked)
          Labeled(
            l.filePassword,
            help: l.filePasswordNote,
            SprTextField(controller: _password, obscure: true, autofocus: true, onChanged: (_) => setState(() {}), onSubmitted: (_) => go?.call()),
          ),
        if (_nodes.nodes.isNotEmpty)
          SprPanel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final (i, n) in _nodes.nodes.indexed) ...[
                if (i > 0) const SprHairline(),
                SprRow(title: cleanLinkName(n.name), subtitle: '${protocolName(n.protocol)} · ${n.server}'),
                if (n.warning.isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(Space.l, 0, Space.l, Space.m),
                    child: Text(n.warning, style: context.t.label.copyWith(color: c.warning)),
                  ),
              ],
            ]),
          ),
        if (_nodes.skipped.isNotEmpty) ...[
          const SizedBox(height: Space.l),
          Text(l.fileImportSkipped, style: context.t.labelStrong.copyWith(color: c.inkSecondary)),
          for (final s in _nodes.skipped)
            Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: Text('${s.label}: ${s.reason}', style: context.t.label.copyWith(color: c.inkSecondary)),
            ),
        ],
        if (!locked) ...[const SizedBox(height: Space.l), SprAlert(_nodes.signed ? l.fileImportSigned : l.openFilesMsg, icon: LucideIcons.shieldAlert)],
        if (_error case final error?) ...[const SizedBox(height: Space.m), SprAlert(error, error: true, icon: LucideIcons.circleAlert)],
      ]),
    );
  }
}
