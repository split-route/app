import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/flag_icon.dart';
import '../../domain/describe.dart';
import '../../domain/server_form.dart' as form;
import '../../domain/snapshot_builder.dart' show Secret, overrideRemote;
import '../../domain/warp.dart' show warpServer;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/prefs.dart';
import '../../state/services.dart';
import '../../store/database.dart' as db;
import '../../store/repository.dart' show StoreError;
import '../shared/privacy.dart' show SecureScreen;
import 'server_dialogs.dart' show Labeled;
import 'server_form_view.dart';
import 'warp_server.dart' show showWarpServer;

/// Edits a server: its name, its type, and every setting the engine has for it, in the macOS app's tabs (Connection, Transport,
/// Security) and as the JSON itself. What the form doesn't show is kept as it was. Saving checks the options through the core's
/// own importer, which applies every refusal (a key that reads a file, a detour).
Future<void> showEditServer(BuildContext context, Server s) =>
    s.kind == warpServer ? showWarpServer(context) : showAppDialog<void>(context, (_) => SecureScreen(child: _ServerEditor(server: s)));

class _ServerEditor extends ConsumerStatefulWidget {
  const _ServerEditor({required this.server});
  final Server server;
  @override
  ConsumerState<_ServerEditor> createState() => _ServerEditorState();
}

class _ServerEditorState extends ConsumerState<_ServerEditor> {
  late final _name = TextEditingController(text: widget.server.name);
  final _override = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  db.Server? _row;
  String _kind = '';
  ServerFormController? _fc;
  String _original = '';
  String? _via;
  bool _testing = false, _saving = false;
  String? _error;

  /// The last latency test: the button says it, and a failure's reason stands under it.
  ({String text, bool ok, String? why})? _result;
  final _whyKey = GlobalKey();

  bool get _openvpn => _kind == 'openvpn';

  /// Whether the server signs in with a user name and a password (kept apart from its options).
  bool get _signsIn => _openvpn || _fc != null && needsSignIn(_fc!.kind, jsonEncode(_opts));
  form.Options get _opts => _fc?.opts ?? const {};

  @override
  void initState() {
    super.initState();
    ref.read(repoProvider).servers().then((rows) {
      final r = rows.where((x) => x.id == widget.server.id).firstOrNull;
      if (r == null || !mounted) return;
      setState(() {
        _row = r;
        _kind = r.protocol;
        _via = r.viaServerId;
        _override.text = r.remoteOverride;
        _user.text = ref.read(secretsProvider).serverSecret(r.id)?.username ?? '';
        // The stored name (a provider's can start with a flag the list hides): saving it unchanged must not rename the server.
        _name.text = r.name;
        if (!_openvpn) {
          form.Options o;
          try {
            o = Map<String, dynamic>.from(jsonDecode(ref.read(secretsProvider).withCredentials(r.id, r.protocol, r.options)) as Map);
          } catch (_) {
            o = {'type': form.typeOf(_kind)};
          }
          _fc = ServerFormController(_kind, o);
          _original = form.prettyJson(o);
        }
      });
    });
  }

  @override
  void dispose() {
    _fc?.dispose();
    for (final c in [_name, _override, _user, _pass]) {
      c.dispose();
    }
    super.dispose();
  }

  // ───────────── actions

  Future<void> _test() async {
    final l = AppL10n.of(context);
    final p = ref.read(prefsProvider);
    setState(() {
      _testing = true;
      _result = null;
    });
    ({String text, bool ok, String? why}) result;
    try {
      final r = await ref
          .read(apiProvider)
          .test(
            [widget.server.id],
            url: p.get(K.testUrl),
            timeoutMs: testTimeoutSec * 1000,
          );
      final t = r.results[widget.server.id];
      result = t != null && t.error.isEmpty && t.ms > 0
          ? (text: '${t.ms} ms', ok: true, why: null)
          : t == null || t.error.isEmpty || t.error == 'Timeout'
          ? (text: l.timeout, ok: false, why: null)
          : (text: l.testFailed, ok: false, why: t.detail.isEmpty ? t.error : '${t.error}: ${t.detail}');
    } on GrpcError catch (e) {
      result = (text: l.testFailed, ok: false, why: e.message);
    }
    if (mounted) {
      setState(() {
        _testing = false;
        _result = result;
      });
      // The reason is at the form's end, which may be out of sight.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final why = _whyKey.currentContext;
        if (why != null) unawaited(Scrollable.ensureVisible(why, duration: Motion.medium, alignment: 1));
      });
    }
  }

  Future<void> _save() async {
    final r = _row;
    if (r == null) return;
    final l = AppL10n.of(context);
    if (_fc != null && !_fc!.flush()) return;
    if (_fc != null) _kind = _fc!.kind;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(repoProvider);
      var changed = false;
      if (_name.text.trim().isNotEmpty && _name.text.trim() != r.name) {
        await repo.renameServer(r.id, _name.text);
      }
      if (_signsIn) {
        // The sign-in: a new user name or password replaces the saved one; an empty password keeps it.
        final saved = ref.read(secretsProvider).serverSecret(r.id);
        if (_user.text != (saved?.username ?? '') || _pass.text.isNotEmpty) {
          if (utf8.encode(_user.text).length > 128 || utf8.encode(_pass.text).length > 128) {
            throw StoreError(l.passwordTooLong);
          }
          await ref.read(secretsProvider).saveServer(
            r.id,
            Secret(username: _user.text, password: _pass.text.isEmpty ? (saved?.password ?? '') : _pass.text, keyPassword: saved?.keyPassword ?? ''),
          );
          changed = true;
        }
      }
      if (_openvpn) {
        final o = _override.text.trim();
        if (o != r.remoteOverride) {
          if (o.isNotEmpty) overrideRemote(r.options, o);
          await repo.updateServer(
            r.id,
            db.ServersCompanion(
              remoteOverride: Value(o),
            ),
          );
          changed = true;
        }
      } else if (form.prettyJson(_opts) != _original || _kind != r.protocol) {
        final why = form.problem(_kind, _opts);
        if (why != null) throw StoreError(why);
        final nodes = await ref
            .read(apiProvider)
            .parseLinks(form.wrapped(form.normalized(_opts)));
        if (nodes.nodes.isEmpty) {
          throw StoreError(
            nodes.skipped.isEmpty
                ? 'These options are not valid.'
                : nodes.skipped.map((x) => x.reason).join('\n'),
          );
        }
        await repo.updateServer(
          r.id,
          db.ServersCompanion(
            protocol: Value(nodes.nodes.first.protocol),
            options: Value(utf8.decode(nodes.nodes.first.options)),
          ),
        );
        changed = true;
      }
      if (_via != r.viaServerId) {
        await repo.updateServer(r.id, db.ServersCompanion(viaServerId: Value(_via)));
        changed = true;
      }
      // A server that failed on its old options is tried again with the new ones.
      // Its flag stays until that test finds the new exit.
      if (changed) {
        ref.read(syncProvider.notifier).sync.retry([r.id]);
        unawaited(ref.read(serversProvider.notifier).testAfterSync([r.id]));
      }
      if (mounted) Navigator.pop(context);
    } on StoreError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on FormatException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on GrpcError catch (e) {
      if (mounted) {
        setState(() => _error = e.message ?? 'The service refused it.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final s = widget.server;
    final r = _row;
    final others = ref
        .watch(serversProvider)
        .servers
        .where((x) => x.id != s.id)
        .toList();
    final deleteButton = SprButton(
      l.delete,
      kind: SprButtonKind.danger,
      icon: LucideIcons.trash2,
      onPressed: () async {
        final ok = await showConfirm(context, title: l.deleteServerTitle, message: l.removeServerMsg, confirmLabel: l.delete, destructive: true);
        if (!ok.ok || !context.mounted) return;
        final why = await ref.read(serversProvider.notifier).remove(s.id);
        if (!context.mounted) return;
        if (why == null) {
          Navigator.pop(context);
        } else {
          setState(() => _error = why);
        }
      },
    );
    final result = _result;
    final testButton = SprButton(
      result?.text ?? l.test,
      icon: LucideIcons.gauge,
      tone: result == null ? null : (result.ok ? c.success : c.danger),
      busy: _testing,
      onPressed: _test,
    );
    return SprDialog(
      title: s.name,
      subtitle: describeProtocol(
        _kind.isEmpty ? '' : _kind,
        r?.options ?? '{}',
      ),
      leading: SprFlagIcon(s.flag, size: 28, cdn: s.cdn),
      width: 640,
      actions: [
        if (!context.isCompact) ...[deleteButton, testButton],
        const Spacer(),
        SprButton(l.cancel, onPressed: () => Navigator.pop(context)),
        SprButton(
          l.save,
          kind: SprButtonKind.solid,
          busy: _saving,
          onPressed: r == null ? null : _save,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Labeled(l.name, SprTextField(controller: _name, hint: l.serverNameHint)),
          if (_openvpn) ...[
            Labeled(
              l.serverOverride,
              SprTextField(
                controller: _override,
                mono: true,
                hint: 'vpn.example.com:443',
              ),
            ),
          ] else if (_fc != null) ...[
            ServerFormView(controller: _fc!),
            if (const {
              'vless',
              'vmess',
              'trojan',
              'shadowsocks',
            }.contains(_fc!.kind))
              Labeled(
                l.connectThrough,
                SprSelect<String?>(
                  options: [null, ...others.map((x) => x.id)],
                  selected: _via,
                  label: (id) => id == null
                      ? l.connectDirect
                      : others.firstWhere((x) => x.id == id).name,
                  onChanged: (v) => setState(() => _via = v),
                  field: true,
                ),
              ),
          ],
          // Follows the form: another type, or a certificate or a shared key typed in, changes whether there is a sign-in.
          ListenableBuilder(
            listenable: _fc ?? _user,
            builder: (_, _) => !_signsIn
                ? const SizedBox.shrink()
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Labeled(l.signInUser, SprTextField(controller: _user, keyboard: TextInputType.emailAddress, hint: l.optional)),
                    Labeled(l.signInPassword, SprTextField(controller: _pass, obscure: true, hint: l.passwordKeepHint)),
                  ]),
          ),
          // A phone's button bar has no room for these: they are the last thing in the sheet.
          if (context.isCompact)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: SprSheetButtons(child: Row(children: [Expanded(child: testButton), const SizedBox(width: 8), Expanded(child: deleteButton)])),
            ),
          if (result?.why case final why? when why.isNotEmpty)
            Padding(key: _whyKey, padding: const EdgeInsets.only(top: 10), child: Text(why, style: AppText.secondary.copyWith(color: c.danger))),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: AppText.secondary.copyWith(color: c.danger),
              ),
            ),
        ],
      ),
    );
  }
}
