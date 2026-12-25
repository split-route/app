import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/licenses.dart';
import '../../core/responsive.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../state/navigation.dart';
import '../more/tool_page.dart';

void openLicenses(BuildContext context, WidgetRef ref) => openTool(context, ref, Destination.licenses, const LicensesPage());

/// A package's short name and whose it is: a Go package is known by its address, "github.com/owner/name/v2".
({String name, String owner}) packageName(String path) {
  final parts = path.replaceFirst(RegExp(r'/v\d+$'), '').split('/');
  final skip = parts.first == 'github.com' && parts.length > 2 ? 2 : (parts.first.contains('.') && parts.length > 1 ? 1 : 0);
  return (name: parts.skip(skip).join('/'), owner: skip == 0 ? '' : parts[skip - 1]);
}

/// The app's own license and credits, then every package it is built with, by first letter; one opens its texts.
class LicensesPage extends StatefulWidget {
  const LicensesPage({super.key});
  @override
  State<LicensesPage> createState() => _LicensesPageState();
}

class _LicensesPageState extends State<LicensesPage> {
  Map<String, List<LicenseEntry>>? _packages;
  var _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final found = <String, List<LicenseEntry>>{};
    await for (final e in LicenseRegistry.licenses) {
      for (final p in e.packages) {
        (found[p] ??= []).add(e);
      }
    }
    if (mounted) setState(() => _packages = found);
  }

  void _open(String name) => showAppDialog<void>(context, (_) => _Texts(name, _packages![name]!));

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final all = _packages ?? const {};
    final q = _query.trim().toLowerCase();
    final names = [for (final n in all.keys) if (n != kOwnPackage && n.toLowerCase().contains(q)) (path: n, short: packageName(n))]
      ..sort((a, b) => a.short.name.toLowerCase().compareTo(b.short.name.toLowerCase()));
    final letters = <String, List<({String path, ({String name, String owner}) short})>>{};
    for (final n in names) {
      (letters[n.short.name[0].toUpperCase()] ??= []).add(n);
    }
    final c = context.c;
    final chevron = Icon(context.isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight, size: 16, color: c.inkSecondary);
    void visit(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    return SprPageScaffold(
      title: l.licenses,
      leading: const ToolBack(),
      children: [
        SprSection(
          children: [
            _Row(l.appName, 'GPL-3.0-or-later', trailing: chevron, onTap: all.containsKey(kOwnPackage) ? () => _open(kOwnPackage) : null),
            _Row(l.geoCredit, 'db-ip.com', trailing: Icon(LucideIcons.externalLink, size: 16, color: c.inkSecondary), onTap: () => visit('https://db-ip.com')),
          ],
        ),
        SprSearchField(value: _query, hint: l.searchPackages, onChanged: (v) => setState(() => _query = v)),
        const SizedBox(height: 20),
        for (final MapEntry(key: letter, value: group) in letters.entries)
          SprSection(
            key: ValueKey(letter),
            title: letter,
            children: [for (final n in group) _Row(n.short.name, n.short.owner.isEmpty ? null : n.short.owner, trailing: chevron, onTap: () => _open(n.path))],
          ),
        if (_packages != null && names.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(l.noPackages, textAlign: TextAlign.center, style: AppText.body.copyWith(color: c.inkSecondary)),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.title, this.subtitle, {required this.trailing, required this.onTap});
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SprPressable(
      onTap: onTap,
      semanticLabel: title,
      builder: (context, hover, pressed, focused) => focusRing(
        context,
        focused,
        ColoredBox(
          color: pressed ? c.control : (hover ? c.hover : Colors.transparent),
          child: SprFormRow(title: title, subtitle: subtitle, beside: true, trailing: trailing),
        ),
      ),
    );
  }
}

/// A package's license texts, one after the other; they are in English whatever the app's language.
class _Texts extends StatelessWidget {
  const _Texts(this.name, this.entries);
  final String name;
  final List<LicenseEntry> entries;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final style = AppText.secondary.copyWith(color: c.inkSecondary, height: 1.5);
    // Null: a line between two licenses.
    final parts = <LicenseParagraph?>[
      for (final (i, e) in entries.indexed) ...[if (i > 0) null, ...e.paragraphs],
    ];
    final about = [if (name.contains('/')) name, if (entries.length > 1) MaterialLocalizations.of(context).licensesPackageDetailText(entries.length)].join('\n');
    return SprDialog(
      title: packageName(name).name,
      subtitle: about.isEmpty ? null : about,
      width: 640,
      scrollable: false,
      actions: [SprButton(AppL10n.of(context).close, onPressed: () => Navigator.pop(context))],
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SelectionArea(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: parts.length,
            itemBuilder: (context, i) => switch (parts[i]) {
              null => const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: SprHairline()),
              final p when p.indent == LicenseParagraph.centeredIndent => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(p.text, textAlign: TextAlign.center, style: style.copyWith(color: c.ink, fontWeight: FontWeight.w600)),
              ),
              final p => Padding(
                padding: EdgeInsets.only(left: 14.0 * p.indent, bottom: 10),
                child: Text(p.text, style: style),
              ),
            },
          ),
        ),
      ),
    );
  }
}
