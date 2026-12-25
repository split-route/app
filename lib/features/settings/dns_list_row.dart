import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart' show SprDialogMenuButton;
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../domain/dns_list.dart';
import '../../domain/resolver_address.dart';
import '../../l10n/app_localizations.dart';

const _providers = [('Cloudflare', '1.1.1.1'), ('Google', '8.8.8.8'), ('Quad9', '9.9.9.9'), ('AdGuard', '94.140.14.14'), ('AliDNS', '223.5.5.5')];
const _protocols = [('udp', 'UDP', 'UDP'), ('tcp', 'TCP', 'TCP'), ('tls', 'TLS (DoT)', 'DoT'), ('https', 'HTTPS (DoH)', 'DoH'), ('h3', 'HTTP/3 (DoH3)', 'DoH3'), ('quic', 'QUIC (DoQ)', 'DoQ')];

String _short(String type) => _protocols.firstWhere((p) => p.$1 == type, orElse: () => (type, type, type)).$3;

/// The address a preset or a typed resolver is asked at, written the way a URL would.
String _address(DnsEntry e) {
  final ep = e.endpoint;
  if (ep == null) return '';
  if (e.text.contains('://')) return e.text;
  final host = ep.host.contains(':') ? '[${ep.host}]' : ep.host;
  return switch (ep.type) { 'tcp' => 'tcp://$host', 'tls' => 'tls://$host', 'https' => 'https://$host/dns-query', 'h3' => 'h3://$host/dns-query', 'quic' => 'quic://$host', _ => ep.host };
}

/// How a resolver is named: a preset by its provider and protocol, anything else by what was typed.
String dnsEntryLabel(AppL10n l, DnsEntry e) {
  if (e.isNetwork) return e.isSystem ? l.dnsSystem : l.dnsDhcp;
  for (final (name, ip) in _providers) {
    if (e.text == ip) return '$name ${_short(e.type)}';
  }
  return e.text.contains('://') ? e.text : '${e.text} ${_short(e.type)}';
}

/// A settings row for a list of resolvers: it shows the first and how many more, and opens a dialog where resolvers are picked and
/// ordered. [allowSystem] puts the system's own on top (a direct list).
class DnsListRow extends StatelessWidget {
  const DnsListRow({super.key, required this.title, required this.subtitle, required this.entries, required this.allowSystem, required this.onChanged});
  final String title;
  final String subtitle;
  final List<DnsEntry> entries;
  final bool allowSystem;
  final ValueChanged<List<DnsEntry>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final first = dnsEntryLabel(l, entries.first);
    return SprFormRow(
      title: title,
      subtitle: subtitle,
      trailing: SprDialogMenuButton(
        label: entries.length == 1 ? first : l.dnsListSummary(first, entries.length - 1),
        onTap: () async {
          final r = await showDnsListDialog(context, title: title, entries: entries, allowSystem: allowSystem);
          if (r != null) onChanged(r);
        },
      ),
    );
  }
}

/// The picker: tick a resolver to add it to the end of the list, tick it again to take it out. The numbers are the order it is asked in.
/// Null when cancelled; the list is never empty (a direct list with nothing ticked is the system's own, saved as the default).
Future<List<DnsEntry>?> showDnsListDialog(BuildContext context, {required String title, required List<DnsEntry> entries, required bool allowSystem}) {
  final l = AppL10n.of(context);
  final picked = [...entries];
  String? note;
  return showAppDialog<List<DnsEntry>>(
    context,
    (ctx) => StatefulBuilder(builder: (ctx, setState) {
      final c = ctx.c;
      final catalog = <DnsEntry>[for (final (t, _, _) in _protocols) for (final (_, ip) in _providers) DnsEntry(t, ip)];
      final custom = [for (final e in picked) if (!e.isNetwork && !catalog.contains(e)) e];

      void toggle(DnsEntry e) {
        setState(() {
          note = null;
          if (picked.contains(e)) {
            picked.remove(e);
          } else if (picked.length >= maxDnsResolvers) {
            note = l.dnsListFull(maxDnsResolvers);
          } else {
            picked.add(e);
          }
        });
      }

      Widget row(DnsEntry e, {String? sub}) {
        final at = picked.indexOf(e);
        return SprPressable(
          onTap: () => toggle(e),
          builder: (_, hover, _, _) => Container(
            color: hover ? c.hover : Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(children: [
              SprCheckbox(value: at >= 0),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(dnsEntryLabel(l, e), style: AppText.body.copyWith(color: c.ink)),
                  if ((sub ?? _address(e)).isNotEmpty) Text(sub ?? _address(e), style: AppText.secondary.copyWith(color: c.inkSecondary)),
                ]),
              ),
              if (at >= 0) Text('${at + 1}', style: AppText.secondary.copyWith(color: c.accent)),
            ]),
          ),
        );
      }

      Widget heading(String text) => Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 4),
            child: Text(text, style: AppText.secondary.copyWith(color: c.inkSecondary)),
          );

      Future<void> add() async {
        final v = await showValueDialog(ctx, title: l.dnsServer, hint: 'https://dns.example.com/dns-query', note: l.dnsValueNote, check: (v) => parseResolverEndpoint(v) == null ? l.dnsValueError : null);
        final ep = v == null ? null : parseResolverEndpoint(v);
        if (ep == null) return;
        final e = DnsEntry(ep.type, ep.text);
        if (!picked.contains(e)) toggle(e);
      }

      final empty = picked.isEmpty && !allowSystem;
      return SprDialog(
        title: title,
        subtitle: l.dnsListOrder,
        width: 460,
        bodyPadding: EdgeInsets.zero,
        actions: [
          SprButton(l.cancel, onPressed: () => Navigator.pop(ctx)),
          SprButton(l.save, kind: SprButtonKind.solid, onPressed: empty ? null : () => Navigator.pop(ctx, picked.isEmpty ? const [DnsEntry.system] : picked)),
        ],
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          if (allowSystem) row(DnsEntry.system, sub: l.dnsSystemDesc),
          // Android gives no application the port DHCP answers on.
          if (allowSystem && (!isAndroid || picked.contains(DnsEntry.dhcp))) row(DnsEntry.dhcp, sub: l.dnsDhcpDesc),
          for (final e in custom) row(e),
          SprPressable(
            onTap: add,
            builder: (_, hover, _, _) => Container(
              color: hover ? c.hover : Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(children: [
                Icon(LucideIcons.plus, size: 18, color: c.accent),
                const SizedBox(width: 12),
                Text(l.dnsListAdd, style: AppText.body.copyWith(color: c.accent)),
              ]),
            ),
          ),
          for (final (t, group, _) in _protocols) ...[
            heading(group),
            for (final (_, ip) in _providers) row(DnsEntry(t, ip)),
          ],
          if (note != null || empty)
            Padding(padding: const EdgeInsets.fromLTRB(24, 10, 24, 12), child: Text(note ?? l.dnsListNeedOne, style: AppText.secondary.copyWith(color: c.danger))),
        ]),
      );
    }),
  );
}
