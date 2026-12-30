import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../domain/snapshot_builder.dart' show Secret;
import '../../l10n/app_localizations.dart';
import '../../state/connection.dart' show connectionProvider;
import '../../state/services.dart';
import '../shared/privacy.dart' show SecureScreen;
import 'server_dialogs.dart' show Labeled;

/// Asks for the sign-in of a server that needs one (OpenVPN, OpenConnect, SSTP, IKEv1, IKEv2) and tries it. The sign-in goes to the service in the
/// snapshot, in its memory only. [rejected]: the server refused the saved one; cancelling keeps it, and Retry tries it again.
Future<void> showSignIn(BuildContext context, String serverId, {bool rejected = false}) =>
    showAppDialog<void>(context, (_) => _SignIn(serverId: serverId, rejected: rejected));

class _SignIn extends ConsumerStatefulWidget {
  const _SignIn({required this.serverId, this.rejected = false});
  final String serverId;
  final bool rejected;
  @override
  ConsumerState<_SignIn> createState() => _SignInState();
}

class _SignInState extends ConsumerState<_SignIn> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _key = TextEditingController();
  bool _remember = true;
  bool _keyNeeded = false;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(secretsProvider).serverSecret(widget.serverId);
    _user.text = saved?.username ?? '';
    ref.read(repoProvider).servers().then((rows) {
      final r = rows.where((x) => x.id == widget.serverId).firstOrNull;
      if (r != null && mounted) setState(() => _keyNeeded = r.keyEncrypted);
    });
  }

  @override
  void dispose() {
    for (final c in [_user, _pass, _key]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _go() async {
    await ref.read(secretsProvider).saveServer(
          widget.serverId,
          Secret(username: _user.text, password: _pass.text, keyPassword: _key.text),
          remember: _remember,
        );
    // The new sign-in is a new attempt: the server may be tried again, and the snapshot goes out with it. Refused again, it is asked again.
    ref.read(connectionProvider.notifier).markAttempt();
    ref.read(syncProvider.notifier).sync.retry([widget.serverId]);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return SecureScreen(child: SprDialog(
      title: l.signInTitle,
      subtitle: l.signInNote,
      width: 440,
      actions: [
        SprButton(l.cancel, onPressed: () => Navigator.pop(context)),
        SprButton(l.signInTitle, kind: SprButtonKind.solid, onPressed: _user.text.isEmpty && _pass.text.isEmpty ? null : _go),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (widget.rejected)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(l.signInRejected, style: context.t.body.copyWith(color: c.danger))),
        Labeled(l.signInUser, SprTextField(controller: _user, keyboard: TextInputType.emailAddress, hint: l.signInUserHint, autofocus: true, onChanged: (_) => setState(() {}))),
        Labeled(l.signInPassword, SprTextField(controller: _pass, hint: l.signInPasswordHint, obscure: true, onChanged: (_) => setState(() {}), onSubmitted: (_) => _go())),
        if (_keyNeeded) Labeled(l.signInKeyPassword, SprTextField(controller: _key, hint: l.signInKeyPasswordHint, obscure: true)),
        Row(children: [
          SprSwitch(value: _remember, onChanged: (v) => setState(() => _remember = v)),
          const SizedBox(width: 10),
          Expanded(child: Text(l.signInRemember, style: context.t.body.copyWith(color: c.ink))),
        ]),
      ]),
    ));
  }
}
