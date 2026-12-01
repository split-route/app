import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/dialogs.dart';
import '../../domain/smart_lists.dart';
import '../../domain/smart_select.dart' show hasSession;
import '../../l10n/app_localizations.dart';
import '../../state/prefs.dart';
import '../../state/services.dart';
import '../../store/database.dart' as db;
import 'server_dialogs.dart' show Labeled;

/// Makes or edits a custom list: its name and the proxy servers in it. Saved only with Save; a new list becomes the one Auto
/// Select uses.
Future<void> showSmartList(BuildContext context, {String? editing}) => showAppDialog<void>(context, (_) => _SmartListDialog(editing: editing));

class _SmartListDialog extends ConsumerStatefulWidget {
  const _SmartListDialog({this.editing});
  final String? editing;
  @override
  ConsumerState<_SmartListDialog> createState() => _SmartListDialogState();
}

class _SmartListDialogState extends ConsumerState<_SmartListDialog> {
  final _name = TextEditingController();
  final _query = TextEditingController();
  final _chosen = <String>{};
  List<db.Server> _servers = const [];
  List<db.Subscription> _subs = const [];

  @override
  void initState() {
    super.initState();
    final repo = ref.read(repoProvider);
    Future.wait([repo.servers(), repo.subscriptions()]).then((r) {
      if (!mounted) return;
      final existing = widget.editing == null ? null : decodeSmartLists(ref.read(prefsProvider).get(K.smartLists)).where((l) => l.id == widget.editing).firstOrNull;
      setState(() {
        _servers = [for (final s in r[0] as List<db.Server>) if (!hasSession(s)) s];
        _subs = r[1] as List<db.Subscription>;
        if (existing != null) {
          _name.text = existing.name;
          _chosen.addAll(existing.servers);
        }
      });
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _query.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final prefs = ref.read(prefsProvider.notifier);
    final lists = decodeSmartLists(ref.read(prefsProvider).get(K.smartLists));
    final id = widget.editing ?? 'l${DateTime.now().microsecondsSinceEpoch}';
    final next = [for (final l in lists) if (l.id != id) l, SmartList(id, _name.text.trim(), {..._chosen})];
    await prefs.set(K.smartLists, encodeSmartLists(next));
    // A new list becomes the one in use; an emptied one that was in use sends Auto Select back to every server.
    if (widget.editing == null) {
      await prefs.set(K.smartScope, scopeOfList(id));
    } else {
      await prefs.set(K.smartScope, validScope(ref.read(prefsProvider).get(K.smartScope), next));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final q = _query.text.trim().toLowerCase();
    final groupName = {for (final s in _subs) s.id: s.name};
    final groups = <String, List<db.Server>>{};
    for (final s in _servers) {
      final g = s.subscriptionId == null ? l.addedServers : (groupName[s.subscriptionId] ?? l.addedServers);
      if (q.isNotEmpty && !'${s.name} $g'.toLowerCase().contains(q)) continue;
      groups.putIfAbsent(g, () => []).add(s);
    }
    return AppDialog(
      title: widget.editing == null ? l.smartListNew : l.smartListEdit,
      width: 520,
      actions: [
        AppButton(l.cancel, onPressed: () => Navigator.pop(context)),
        AppButton(l.save, kind: ButtonKind.solid, onPressed: _name.text.trim().isEmpty ? null : _save),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Labeled(l.smartListName, AppField(controller: _name, hint: l.smartListNameHint, onChanged: (_) => setState(() {}))),
        Text(l.smartListChosen(_chosen.length), style: AppText.secondary.copyWith(color: c.inkSecondary)),
        const SizedBox(height: 10),
        AppField(controller: _query, hint: l.searchServers, onChanged: (_) => setState(() {})),
        const SizedBox(height: 8),
        if (groups.isEmpty)
          Padding(padding: const EdgeInsets.all(20), child: Center(child: Text(_servers.isEmpty ? l.noProxyServers : l.noServersMatch, style: AppText.body.copyWith(color: c.inkSecondary))))
        else
          for (final e in groups.entries) ...[
            Padding(padding: const EdgeInsets.only(top: 10, bottom: 2), child: Text(e.key, style: AppText.secondary.copyWith(color: c.inkSecondary, fontWeight: FontWeight.w600))),
            for (final s in e.value)
              Pressable(
                onTap: () => setState(() => _chosen.contains(s.id) ? _chosen.remove(s.id) : _chosen.add(s.id)),
                builder: (_, hover, _, _) => Container(
                  color: hover ? c.hover : Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  child: Row(children: [AppCheck(value: _chosen.contains(s.id)), const SizedBox(width: 12), Expanded(child: Text(s.name, style: AppText.body.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis))]),
                ),
              ),
          ],
      ]),
    );
  }
}
