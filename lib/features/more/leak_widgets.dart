import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/colors.dart';
import '../../core/widgets/flag_icon.dart';
import '../../domain/describe.dart' show flagOf;
import '../../domain/leak.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/leak_test.dart';
import '../../state/leak_watch.dart' show leakFix, leakReason;
import '../../state/prefs.dart';
import '../../state/security.dart';
import '../routing/routing_page.dart' show storedRuleTitle;
import 'speed_page.dart' show lineTestsProvider;
import 'speed_widgets.dart' show CardPair, Detail, DetailCard, addressOf;

/// Why the test can't run now, or null.
String? leakBlocker(AppL10n l, WidgetRef ref) {
  if (!ref.watch(lineTestsProvider)) return l.toolOldService;
  if (ref.watch(connectionProvider.select((s) => s.phase)) != Phase.on) return l.leakNeedsVpn;
  return ref.pref(D.proxyMode) ? l.leakProxyMode : null;
}

(IconData, Color) leakMark(AppColors c, LeakVerdict v) => switch (v) {
  LeakVerdict.safe => (LucideIcons.circleCheck, c.success),
  LeakVerdict.byRule => (LucideIcons.route, c.warning),
  LeakVerdict.leak => (LucideIcons.circleAlert, c.danger),
  LeakVerdict.unknown => (LucideIcons.circleQuestionMark, c.inkSecondary),
};

/// What the person can turn on against the leaks of [s], where it is still off.
Map<LeakCheck, SecurityCheck> leakFixes(LeakState s, List<SecurityResult> checks) => {
  for (final MapEntry(:key, :value) in s.answers.entries)
    if (value.verdict == LeakVerdict.leak)
      if (leakFix(key) case final fix? when checks.any((r) => r.check == fix && r.isOpen)) key: fix,
};

/// Turns on Block IPv6 or Block STUN.
void turnOnCheck(WidgetRef ref, SecurityCheck check) {
  if (check == SecurityCheck.stun) return ref.setPref(K.blockStun, true);
  final id = ref.read(ipv6RuleProvider)?.id;
  if (id != null) unawaited(ref.read(rulesProvider.notifier).setEnabled(id, true));
}

String leakTitle(AppL10n l, LeakVerdict v) => switch (v) {
  LeakVerdict.safe => l.leakSafe,
  LeakVerdict.byRule => l.leakByRule,
  LeakVerdict.leak => l.leakFound,
  LeakVerdict.unknown => l.leakUnknown,
};

String leakName(AppL10n l, LeakCheck k) => switch (k) {
  LeakCheck.address => l.leakIpv4,
  LeakCheck.dns => l.leakDns,
  LeakCheck.webrtc => l.leakWebrtc,
  LeakCheck.ipv6 => l.leakIpv6,
};

/// What an answer that is not simply fine means.
String leakWhy(AppL10n l, WidgetRef ref, LeakCheck k, LeakAnswer a) => switch (a.verdict) {
  LeakVerdict.byRule => a.rule!.kind == 'default' ? l.leakRuleDefault : l.leakRule(a.rule!.kind == 'list' ? storedRuleTitle(l, ref.read(rulesProvider).rules, a.rule!.list) : a.rule!.tunnel),
  LeakVerdict.leak => leakReason(l, k),
  _ => l.leakCheckUnknown,
};

/// The connection that was tested, and beside it what each check saw, in the color of its verdict.
class LeakDetails extends ConsumerWidget {
  const LeakDetails(this.s, {super.key});
  final LeakState s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final c = context.c;
    final id = s.running ? (ref.watch(autoPooledProvider) ? '' : ref.watch(effectiveServerIdProvider)) : s.tunnel;
    final server = ref.watch(serversProvider.select((x) => x.servers.where((e) => e.id == id).firstOrNull));
    // The two addresses are asked for first; an answer means that both are in, or failed.
    final asking = s.running && s.answers.isEmpty;
    String? own(String? v) => v == null || v.isEmpty ? (asking ? null : l.leakNotKnown) : v;
    Detail seen(LeakCheck k, IconData icon) {
      final a = s.answers[k];
      return Detail(
        icon,
        leakName(l, k),
        a == null ? (s.running ? null : '–') : (a.seen.isNotEmpty ? a.seen.map(k == LeakCheck.dns ? _tidy : (x) => x).toSet().join('\n') : (a.verdict == LeakVerdict.safe ? l.leakNotSeen : l.leakNotKnown)),
        networks: k == LeakCheck.dns,
        tone: a == null || a.verdict == LeakVerdict.unknown ? null : leakMark(c, a.verdict).$2,
      );
    }

    final country = s.own?.country ?? '';
    final connection = DetailCard(title: l.connection, rows: Detail.connection(l, server: server, direct: false, address: addressOf(s.exit), loading: asking && s.exit == null, gone: id.isNotEmpty));
    final outside = DetailCard(
      title: l.leakSeen,
      rows: [
        seen(LeakCheck.address, LucideIcons.globe),
        seen(LeakCheck.ipv6, LucideIcons.network),
        seen(LeakCheck.dns, LucideIcons.bookOpen),
        seen(LeakCheck.webrtc, LucideIcons.video),
        Detail(LucideIcons.house, l.leakOwn, own(s.own?.ip), mark: country.isEmpty ? null : SprFlagIcon(flagOf(country), size: 16)),
        Detail(LucideIcons.building2, l.leakOwnProvider, own(networkName(s.own?.provider ?? '')), networks: true),
      ],
    );
    return CardPair(connection, outside);
  }

  /// "CLOUDFLARENET, DE" as "Cloudflare, DE".
  static String _tidy(String network) {
    final key = networkKey(network), comma = network.lastIndexOf(', ');
    return key.isEmpty ? network : networkName(key) + (comma < 0 ? '' : network.substring(comma));
  }
}
