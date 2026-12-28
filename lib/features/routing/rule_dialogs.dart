import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grpc/grpc.dart' show GrpcError;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';
import '../../core/widgets/app_menu.dart' show SprMenuAction, SprMenuDivider, SprMenuEntry, SprMenuOption;
import '../../core/widgets/basics.dart';
import '../../core/widgets/controls.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/toast.dart';
import '../../domain/builtin_rules.dart';
import '../../domain/releases.dart' show catalog, describeRelease, releaseNames;
import '../../domain/rule_match.dart';
import '../../domain/snapshot_builder.dart' show networkRev;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../native/installed_apps.dart';
import '../../state/app_state.dart';
import '../../state/services.dart' show apiProvider, fetcherProvider, nativeProvider, syncProvider;
import '../../store/repository.dart' show StoreError;
import '../servers/add_flow.dart' show HowRow;
import '../servers/server_dialogs.dart' show Labeled;
import 'add_to_rule.dart' show showAddSites;
import 'country_select.dart';
import 'routing_page.dart' show actionIcon, actionLabel, actionTone, ruleTitle, storedRuleTitle;
import 'rule_parts.dart';

Future<void> showEditRule(BuildContext context, RoutingRule rule) => _open(context, editing: rule);

/// Opens a rule, or a copy of one: a custom one that is a plain list of sites, addresses and apps in the simple editor, any other in the full
/// one.
Future<void> _open(BuildContext context, {RoutingRule? editing, RoutingRule? copyOf}) async {
  final rule = (editing ?? copyOf)!;
  List<RuleMatch>? plain;
  if (rule.kind == RuleKind.custom) {
    final saved = await ProviderScope.containerOf(context, listen: false).read(rulesProvider.notifier).builderOf(rule.id);
    if (saved != null) plain = plainMatches(saved.$1, saved.$2);
    if (!context.mounted) return;
  }
  await showAppDialog<void>(context, (_) => plain == null ? _RuleDialog(editing: editing, copyOf: copyOf) : _ListDialog(rule: rule, copying: copyOf != null, matches: plain));
}

/// Whether a rule downloads its lists, so an update fetches them again (a custom rule's URLs are known only in its editor).
bool ruleDownloads(RoutingRule r) => r.kind == RuleKind.url || r.kind == RuleKind.ready || BuiltinRule.of(r.builtin)?.ruleSets != null;

/// Asks, then deletes one of the person's own rules; true when it was deleted.
Future<bool> confirmDeleteRule(BuildContext context, WidgetRef ref, String id) async {
  final l = AppL10n.of(context);
  final r = await showConfirm(context, title: l.deleteRuleTitle, message: l.deleteRuleMsg, confirmLabel: l.delete, destructive: true);
  if (!r.ok) return false;
  await ref.read(rulesProvider.notifier).remove(id);
  return true;
}

/// The Add button: asks where the rule comes from, then opens the dialog for that. A file is picked first, so its dialog opens with
/// the file read and only the name and action left to fill in.
Future<void> showAddRule(BuildContext context) async {
  final kind = await showAppDialog<_Kind>(context, (_) => const _AddRuleHowDialog());
  if (kind == null || !context.mounted) return;
  if (kind == _Kind.custom) return showAddSites(context);
  _File? file;
  if (kind == _Kind.file) {
    try {
      file = await _readRuleFile(AppL10n.of(context));
    } on StoreError catch (e) {
      if (context.mounted) showToast(context, e.message);
      return;
    }
    if (file == null || !context.mounted) return;
  }
  await showAppDialog<void>(context, (_) => _RuleDialog(kind: kind, file: file));
}

/// A custom rule already filled in: its name, its values by field (sing-box's names) and what it does.
typedef RuleDraft = ({String name, Map<String, List<String>> fields, RuleAction action, String? serverId});

/// Opens the custom rule's dialog with [draft] filled in, to check and add.
Future<void> showDraftRule(BuildContext context, RuleDraft draft) => showAppDialog<void>(context, (_) => _RuleDialog(kind: _Kind.custom, draft: draft));

class _AddRuleHowDialog extends StatelessWidget {
  const _AddRuleHowDialog();

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final options = <(_Kind, IconData, String, String)>[
      (_Kind.custom, LucideIcons.listPlus, l.ruleAddCustom, l.ruleAddCustomHelp),
      (_Kind.ready, LucideIcons.library, l.ruleAddReady, l.ruleAddReadyHelp),
      (_Kind.url, LucideIcons.link, l.ruleAddUrl, l.ruleAddUrlHelp),
      (_Kind.file, LucideIcons.fileDown, l.ruleAddFile, l.ruleAddFileHelp),
    ];
    return SprDialog(
      title: l.addHow,
      width: 420,
      scrollable: false,
      bodyPadding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
      actions: [SprButton(l.cancel, onPressed: () => Navigator.pop(context))],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [for (final (kind, icon, label, help) in options) HowRow(icon: icon, label: label, help: help, onTap: () => Navigator.pop(context, kind))],
      ),
    );
  }
}

typedef _File = ({String name, List<int> bytes});

/// Asks for a file and reads it. Null when none was chosen; a [StoreError] says why a chosen one can't be used.
Future<_File?> _readRuleFile(AppL10n l) async {
  final r = await FilePicker.pickFiles(type: FileType.any);
  final path = r.firstOrNull?.path;
  if (path == null) return null;
  try {
    final f = File(path);
    if (await f.length() > 16 << 20) throw StoreError(l.ruleFileTooBig);
    return (name: path.split(RegExp(r'[\\/]')).last, bytes: await f.readAsBytes());
  } on FileSystemException catch (e) {
    throw StoreError(e.message);
  }
}
Future<void> showRouteTest(BuildContext context) => showAppDialog<void>(context, (_) => const _RouteTestDialog());

Future<void> showNewProfile(BuildContext context, WidgetRef ref) async {
  final l = AppL10n.of(context);
  final name = await showValueDialog(context, title: l.newProfile.replaceAll('…', ''), hint: l.name, mono: false);
  if (name != null && name.isNotEmpty) await ref.read(rulesProvider.notifier).addProfile(name);
}

/// Makes [id] the routing profile, asking first.
Future<void> switchProfile(BuildContext context, WidgetRef ref, String id) async {
  final l = AppL10n.of(context);
  if (id == ref.read(rulesProvider).profileId) return;
  if (!(await showConfirm(context, title: l.confirmProfileTitle, message: l.confirmProfileMsg, confirmLabel: l.change)).ok || !context.mounted) return;
  ref.read(rulesProvider.notifier).setProfile(id);
}

/// What follows the profiles in their menu: a new profile.
List<SprMenuEntry<String>> profileMenuFooter(BuildContext context, WidgetRef ref, AppL10n l, AppColors c) => [
      const SprMenuDivider<String>(),
      SprMenuOption<String>(null, l.newProfile, icon: LucideIcons.plus, tone: c.accent, onTap: () => showNewProfile(context, ref)),
    ];

/// Rename, copy and delete, on each profile's row of the menu. The last profile can't go.
List<SprMenuAction> profileActions(BuildContext context, WidgetRef ref, AppL10n l, AppColors c, RulesState st, String id) => [
      SprMenuAction(LucideIcons.pencil, l.rename, () => showRenameProfile(context, ref, id, st.profiles.firstWhere((p) => p.id == id).name)),
      SprMenuAction(LucideIcons.copyPlus, l.copyProfile, () => showCopyProfile(context, ref, id, st.profiles.firstWhere((p) => p.id == id).name)),
      if (st.profiles.length > 1) SprMenuAction(LucideIcons.trash2, l.delete, () => showDeleteProfile(context, ref, id), tone: c.danger),
    ];

Future<void> showRenameProfile(BuildContext context, WidgetRef ref, String id, String current) async {
  final l = AppL10n.of(context);
  final name = await showValueDialog(context, title: l.renameProfile.replaceAll('…', ''), hint: l.name, current: current, mono: false);
  if (name != null && name.isNotEmpty && name != current) await ref.read(rulesProvider.notifier).renameProfile(id, name);
}

Future<void> showCopyProfile(BuildContext context, WidgetRef ref, String id, String current) async {
  final l = AppL10n.of(context);
  final name = await showValueDialog(context, title: l.copyProfile, hint: l.name, current: l.autoModeCopy(current), mono: false);
  if (name != null && name.isNotEmpty) await ref.read(rulesProvider.notifier).copyProfile(id, name);
}

Future<void> showDeleteProfile(BuildContext context, WidgetRef ref, String id) async {
  final l = AppL10n.of(context);
  final r = await showConfirm(context, title: l.deleteProfileTitle, message: l.deleteProfileMsg, confirmLabel: l.delete, destructive: true);
  if (r.ok) await ref.read(rulesProvider.notifier).removeProfile(id);
}

enum _Kind { ready, url, file, custom }

/// The fields of a custom rule, grouped by what they match (an address and its port are one group): sing-box's own names and meanings.
typedef _Field = ({String key, String title, String hint, String example});

List<(String, List<_Field>)> _fieldGroups(AppL10n l) => [
      (l.ruleGroupDomain, [
        (key: 'domain', title: l.fDomain, hint: l.fDomainHint, example: 'www.example.com'),
        (key: 'domain_suffix', title: l.fDomainSuffix, hint: l.fDomainSuffixHint, example: 'example.com'),
        (key: 'domain_keyword', title: l.fDomainKeyword, hint: l.fDomainKeywordHint, example: 'google'),
        (key: 'domain_regex', title: l.fDomainRegex, hint: l.fDomainRegexHint, example: r'^ads[0-9]+\.example\.com$'),
      ]),
      (l.ruleGroupAddress, [
        (key: 'ip_cidr', title: l.fIpCidr, hint: l.fIpCidrHint, example: '203.0.113.7\n203.0.113.0/24\n2400:cb00::/32'),
        (key: 'port', title: l.fPort, hint: l.fPortHint, example: '443'),
        (key: 'port_range', title: l.fPortRange, hint: l.fPortRangeHint, example: '8000:9000\n:1023'),
      ]),
      (l.ruleGroupProgram, [
        (key: 'process_name', title: l.fProcessName, hint: l.fProcessNameHint, example: 'curl'),
        (key: 'process_path', title: l.fProcessPath, hint: l.fProcessPathHint, example: '/usr/bin/curl'),
        (key: 'process_path_regex', title: l.fProcessPathRegex, hint: l.fProcessPathRegexHint, example: '^/opt/tools/'),
        (key: 'applications', title: l.fApplications, hint: l.fApplicationsHint, example: '/Applications/Safari.app'),
      ]),
      (l.ruleGroupNetwork, [
        (key: 'gateway_mac_address', title: l.fRouter, hint: l.fRouterHint, example: '1c:3b:f3:00:11:22'),
        (key: 'wifi_ssid', title: l.fWifiSsid, hint: l.fWifiSsidHint, example: 'Home'),
        (key: 'wifi_bssid', title: l.fWifiBssid, hint: l.fWifiBssidHint, example: '1c:3b:f3:00:11:22'),
      ]),
    ];

const _networkTypes = ['wifi', 'ethernet', 'cellular'];
const _networks = ['tcp', 'udp', 'icmp'];
const _protocols = ['bittorrent', 'dtls', 'http', 'ntp', 'quic', 'rdp', 'ssh', 'stun', 'tls'];
const _clients = ['chromium', 'firefox', 'quic-go', 'safari', 'unknown'];

class _RuleDialog extends ConsumerStatefulWidget {
  const _RuleDialog({this.editing, this.copyOf, this.kind = _Kind.ready, this.file, this.draft});
  final RoutingRule? editing;

  /// A rule this one is a copy of: its dialog filled in, added on save (a built-in rule's as a custom rule, see [canDuplicate]).
  final RoutingRule? copyOf;

  /// What is being added (ignored when editing).
  final _Kind kind;

  /// The file already picked, for [_Kind.file].
  final _File? file;

  /// What an added custom rule starts with, or what was changed of an edited one before this dialog was opened for it.
  final RuleDraft? draft;
  @override
  ConsumerState<_RuleDialog> createState() => _RuleDialogState();
}

class _RuleDialogState extends ConsumerState<_RuleDialog> {
  late final _Kind _kind = switch (_src?.kind) {
    RuleKind.builtin when _copying => _Kind.custom,
    RuleKind.url => _Kind.url,
    RuleKind.file => _Kind.file,
    RuleKind.custom => _Kind.custom,
    null => widget.kind,
    _ => _Kind.ready,
  };
  late final _name = TextEditingController(text: switch (widget.draft) {
    final draft? => _editing ? draft.name : freeRuleName(ref.read(rulesProvider).rules, draft.name),
    null when _copying => freeRuleName(ref.read(rulesProvider).rules, ruleTitle(AppL10n.of(context), widget.copyOf!)),
    null => widget.editing?.name ?? '',
  });
  final _url = TextEditingController();
  final _query = TextEditingController();
  final _fieldCtl = <String, TextEditingController>{};
  late RuleAction _action = widget.draft?.action ?? _src?.action ?? usualAction(ref.read(rulesProvider));
  late String? _serverId = widget.draft == null ? _src?.serverId : widget.draft!.serverId;
  late String? _country = widget.editing?.country;
  List<String>? _countrySets; // the country rule's new rule-sets, once another country is picked
  late final _apps = {...?widget.editing?.apps}; // the apps rule's apps
  String _mode = 'or';
  bool _invert = false;
  final _networkType = <String>{}, _network = <String>{}, _protocol = <String>{}, _client = <String>{};
  int _ipVersion = 0;
  List<String>? _releaseNames; // null: loading
  bool _releaseFailed = false;
  String? _fileName;
  List<int>? _fileBytes;
  String? _error;
  bool _busy = false;
  final _readyActions = <String, RuleAction>{};

  bool get _editing => widget.editing != null;
  bool get _copying => widget.copyOf != null;
  bool get _adding => !_editing && !_copying;
  RoutingRule? get _src => widget.editing ?? widget.copyOf;

  BuiltinRule? get _builtin => BuiltinRule.of(widget.editing?.builtin);

  TextEditingController _ctl(String key) => _fieldCtl.putIfAbsent(key, TextEditingController.new);

  @override
  void initState() {
    super.initState();
    if (!_adding && _kind == _Kind.custom && widget.draft == null) {
      unawaited(_loadEditing());
    } else if (_adding && _kind == _Kind.ready) {
      unawaited(_loadReleases());
    }
    final file = widget.file;
    if (file != null) _useFile(file);
    widget.draft?.fields.forEach((key, values) => _ctl(key).text = values.join('\n'));
  }

  Future<void> _loadReleases() async {
    try {
      final names = await releaseNames(ref.read(fetcherProvider));
      if (mounted) setState(() => _releaseNames = names);
    } catch (_) {
      // Offline: the catalog this build knows is still offered.
      if (mounted) {
        setState(() {
          _releaseNames = [for (final e in catalog) e.name];
          _releaseFailed = true;
        });
      }
    }
  }

  Future<void> _loadEditing() async {
    final saved = await ref.read(rulesProvider.notifier).builderOf(_src!.id);
    if (saved == null || !mounted) return;
    final (j, urls) = saved;
    _ctl(_urlsKey).text = urls.join('\n');
    for (final g in _fieldGroups(AppL10n.of(context))) {
      for (final f in g.$2) {
        final v = j[f.key];
        if (v is List) _ctl(f.key).text = v.join('\n');
      }
    }
    _mode = j['mode'] as String? ?? 'or';
    _invert = j['invert'] as bool? ?? false;
    _networkType.addAll([for (final v in (j['network_type'] as List? ?? const [])) '$v']);
    _network.addAll([for (final v in (j['network'] as List? ?? const [])) '$v']);
    _protocol.addAll([for (final v in (j['protocol'] as List? ?? const [])) '$v']);
    _client.addAll([for (final v in (j['client'] as List? ?? const [])) '$v']);
    _ipVersion = (j['ip_version'] as num?)?.toInt() ?? 0;
    setState(() {});
  }

  @override
  void dispose() {
    for (final c in [_name, _url, _query, ..._fieldCtl.values]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Applications picked in the system's own panel are added as their paths: matched as the application and everything inside it.
  Future<void> _pickApplications() async {
    final r = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: const ['app'], initialDirectory: '/Applications');
    final paths = [for (final f in r) ?f.path];
    if (paths.isEmpty) return;
    final have = _lines('applications');
    setState(() => _ctl('applications').text = [...have, for (final p in paths) if (!have.contains(p)) p].join('\n'));
  }

  List<String> _lines(String key) => [for (final x in _ctl(key).text.split('\n')) if (x.trim().isNotEmpty) x.trim()];

  List<String> get _urls => _lines(_urlsKey);
  bool get _urlsValid => _urls.every((u) => Uri.tryParse(u)?.hasAuthority == true && u.toLowerCase().startsWith(RegExp('https?://')) && !_isSite(u));

  /// Whether [url] is a website's own address, which is never a file of rules: a site put in the wrong field.
  static bool _isSite(String url) => switch (Uri.tryParse(url)) { final u? => u.hasAuthority && u.path.length < 2 && !u.hasQuery, null => false };

  void _moveSites() => setState(() {
    final sites = [for (final u in _urls) if (_isSite(u)) ...parseSites(u).matches];
    _ctl(_urlsKey).text = [for (final u in _urls) if (!_isSite(u)) u].join('\n');
    for (final MapEntry(key: field, value: values) in fieldsOf(sites).entries) {
      _ctl(field).text = {..._lines(field), ...values}.join('\n');
    }
  });

  /// A field's values as they are saved: a name pasted as a link is the name in it.
  List<Object> _values(String key) => [
    for (final x in _lines(key))
      switch (key) { 'port' => int.tryParse(x) ?? -1, 'domain' || 'domain_suffix' when x.contains('/') => hostIn(x), _ => x },
  ];

  /// "Every field" with several ways to name a site or an address: hardly any connection is all of them.
  bool get _neverMatches => _mode == 'and' && [for (final k in const ['domain', 'domain_suffix', 'domain_keyword', 'domain_regex', 'ip_cidr', _urlsKey]) if (_lines(k).isNotEmpty) k].length > 1;

  Map<String, dynamic> _spec() => {
        if (_mode != 'or') 'mode': _mode,
        if (_invert) 'invert': true,
        for (final g in _fieldGroups(AppL10n.of(context)))
          for (final f in g.$2)
            if (_lines(f.key).isNotEmpty) f.key: _values(f.key),
        if (_networkType.isNotEmpty) 'network_type': _networkType.toList(),
        if (_network.isNotEmpty) 'network': _network.toList(),
        if (_protocol.isNotEmpty) 'protocol': _protocol.toList(),
        if (_client.isNotEmpty) 'client': _client.toList(),
        if (_ipVersion != 0) 'ip_version': _ipVersion,
      };

  String? _nameProblem(AppL10n l) => ruleNameProblem(l, ref.read(rulesProvider).rules, _name.text, except: widget.editing?.id);

  bool get _valid {
    final l = AppL10n.of(context);
    if (_builtin != null) return true;
    if (!_adding && _kind != _Kind.custom) return _nameProblem(l) == null;
    return switch (_kind) {
      _Kind.ready => false,
      _Kind.url => _nameProblem(l) == null && _url.text.trim().startsWith(RegExp('https?://', caseSensitive: false)),
      _Kind.file => _fileBytes != null && _nameProblem(l) == null,
      _Kind.custom => _nameProblem(l) == null && _urlsValid && (_urls.isNotEmpty || _spec().keys.any((k) => !const {'mode', 'invert'}.contains(k))),
    };
  }

  void _useFile(_File f) {
    _fileBytes = f.bytes;
    _fileName = f.name;
    if (_name.text.trim().isEmpty) _name.text = f.name.replaceFirst(RegExp(r'\.[^.]*$'), '');
    _error = null;
  }

  Future<void> _pickFile() async {
    try {
      final f = await _readRuleFile(AppL10n.of(context));
      if (f != null && mounted) setState(() => _useFile(f));
    } on StoreError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _delete() async {
    if (await confirmDeleteRule(context, ref, widget.editing!.id) && mounted) Navigator.pop(context);
  }

  /// Closes this dialog (its unsaved changes too) for one adding a copy of the rule as saved.
  void _duplicate() {
    final nav = Navigator.of(context);
    nav.pop();
    unawaited(_open(nav.context, copyOf: widget.editing));
  }

  Future<void> _save() async {
    final l = AppL10n.of(context);
    final n = ref.read(rulesProvider.notifier);
    setState(() {
      _busy = true;
      _error = null;
    });
    // A Wi-Fi's name typed by hand needs the same permission; without it the rule is saved, and never applies.
    if (_kind == _Kind.custom && isAndroid && (_lines('wifi_ssid').isNotEmpty || _lines('wifi_bssid').isNotEmpty)) {
      final n = await ref.read(nativeProvider).currentNetwork();
      if (!mounted) return;
      if (n == null) showToast(context, l.wifiNoAccess);
    }
    String? why;
    final name = _name.text.trim();
    final serverId = _action == RuleAction.tunnel ? _serverId : null;
    if (_editing) {
      final r = widget.editing!;
      if (_builtin == null) why = r.kind == RuleKind.custom ? await n.editCustom(r.id, name, _spec(), _urls) : await n.rename(r.id, name);
      if (_builtin == BuiltinRule.apps) {
        await n.setApps(r.id, [..._apps]); // always direct
      } else if (why == null) {
        await n.setAction(r.id, _action, serverId: serverId);
      }
      if (why == null && _countrySets != null && _country != r.country) await n.setCountry(r.id, _countrySets!);
    } else if (_copying && _kind != _Kind.custom) {
      why = await n.duplicate(widget.copyOf!.id, name, action: _action, serverId: serverId);
    } else {
      switch (_kind) {
        case _Kind.ready:
          return;
        case _Kind.url:
          why = await n.addUrl(name, _url.text, action: _action, serverId: serverId);
        case _Kind.file:
          final bytes = _fileBytes!;
          // A rule-set is binary (or sing-box's JSON source); a text list is read for its entries.
          final isText = _looksLikeText(bytes) && !_fileName!.toLowerCase().endsWith('.srs');
          why = isText && !_looksLikeJsonRuleSet(bytes)
              ? await n.addText(name, utf8.decode(bytes, allowMalformed: true), action: _action, serverId: serverId)
              : await n.addRuleSet(name, bytes, action: _action, serverId: serverId);
          if (why != null && !isText) why = l.ruleFileNotText;
        case _Kind.custom:
          // A built-in rule's copy goes where an added one goes.
          final after = widget.copyOf?.builtin == null ? widget.copyOf?.id : null;
          why = await n.addCustom(name, _spec(), _urls, action: _action, serverId: serverId, after: after);
      }
    }
    if (!mounted) return;
    if (why != null) {
      setState(() {
        _busy = false;
        _error = why;
      });
    } else {
      Navigator.pop(context);
    }
  }

  static bool _looksLikeText(List<int> b) {
    try {
      utf8.decode(b);
      return !b.take(4096).contains(0);
    } catch (_) {
      return false;
    }
  }

  static bool _looksLikeJsonRuleSet(List<int> b) {
    final t = utf8.decode(b, allowMalformed: true).trimLeft();
    return t.startsWith('{') && t.contains('"rules"');
  }

  // ───────────── pieces

  /// A setting with its control beside its title (a menu, a switch); [below] puts it under them instead (chips that need the width).
  Widget _row(String title, String? hint, Widget control, {bool below = false}) {
    final c = context.c;
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: AppText.body.copyWith(color: c.ink)),
      if (hint != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(hint, style: AppText.secondary.copyWith(color: c.inkSecondary))),
    ]);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: below
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [text, const SizedBox(height: 8), control])
          : Row(children: [Expanded(child: text), const SizedBox(width: 12), control]), // centered on the title and its hint
    );
  }

  Widget _chips(List<String> all, Set<String> picked, {String Function(String)? label}) => Wrap(spacing: 6, runSpacing: 6, children: [
        for (final v in all)
          SprPressable(
            onTap: () => setState(() => picked.contains(v) ? picked.remove(v) : picked.add(v)),
            builder: (_, hover, _, _) {
              final on = picked.contains(v);
              final c = context.c;
              return AnimatedContainer(
                duration: Motion.fast,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: on ? c.accent.withValues(alpha: 0.16) : (hover ? c.hover : c.control), borderRadius: BorderRadius.circular(14)),
                child: Text(label?.call(v) ?? v, style: AppText.mono(12, 600).copyWith(color: on ? c.accent : c.inkSecondary)),
              );
            },
          ),
      ]);

  Widget _actionRow(AppL10n l) => RuleActionField(
        action: _action,
        serverId: _serverId,
        onPick: (a, id) => setState(() {
          _action = a;
          _serverId = id;
        }),
      );

  Widget _field(_Field f, AppL10n l) {
    return Labeled(
      f.title,
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SprTextField(controller: _ctl(f.key), mono: true, hint: f.example.split('\n').first, minLines: 1, maxLines: 4, onChanged: (_) => setState(() {})),
        if (f.key == 'applications' && isMacOS) Padding(padding: const EdgeInsets.only(top: 6), child: SprButton(l.addApplications, size: SprSize.small, onPressed: _pickApplications)),
      ]),
      help: f.hint,
    );
  }

  Widget _customBuilder(AppL10n l) {
    final c = context.c;
    final traffic = _network.length + _protocol.length + _client.length + (_ipVersion == 0 ? 0 : 1);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Labeled(l.name, SprTextField(controller: _name, hint: l.ruleNameHint, onChanged: (_) => setState(() {}))),
      _actionRow(l),
      Labeled(
        l.ruleCombine,
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SprSegmentTabs<String>(options: const ['or', 'and'], selected: _mode, label: (v) => v == 'or' ? l.ruleAnyField : l.ruleEveryField, expand: true, onChanged: (v) => setState(() => _mode = v)),
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 6),
            child: _neverMatches ? SprAlert(l.ruleEveryWarning) : Text(_mode == 'or' ? l.ruleLogicOr : l.ruleLogicAnd, style: AppText.secondary.copyWith(color: c.inkSecondary)),
          ),
        ]),
      ),
      _row(l.ruleInvert, l.ruleInvertDesc, SprSwitch(value: _invert, onChanged: (v) => setState(() => _invert = v), label: l.ruleInvert)),
      // Said up here, not in the field's fold far below: Save is off until it is put right.
      if (_urls.any(_isSite))
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SprAlert('${l.ruleSetUrls}: ${_urls.where(_isSite).take(3).join(', ')}\n${l.ruleSetIsSite}', error: true),
            const SizedBox(height: 8),
            SprButton(l.ruleSetMove, size: SprSize.small, onPressed: _moveSites),
          ]),
        ),
      for (final g in _fieldGroups(l).where((g) => g.$1 != l.ruleGroupNetwork))
        _Fold(
          title: g.$1,
          // What most rules are about: ready to type in.
          startOpen: g.$1 == l.ruleGroupDomain && _adding ? true : null,
          count: [for (final f in g.$2) _lines(f.key).length].fold(0, (a, b) => a + b),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (g.$1 == l.ruleGroupProgram) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.ruleProgramNote, style: AppText.secondary.copyWith(color: c.inkSecondary))),
            for (final f in g.$2) _field(f, l),
          ]),
        ),
      _networkFold(l),
      _Fold(
        title: l.ruleGroupTraffic,
        count: traffic,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _row(l.fNetwork, l.fNetworkHint, _chips(_networks, _network), below: true),
          _row(l.fProtocol, l.fProtocolHint, _chips(_protocols, _protocol), below: true),
          _row(l.fClient, l.fClientHint, _chips(_clients, _client), below: true),
          _row(l.fIpVersion, l.fIpVersionHint, SprSelect<int>(options: const [0, 4, 6], selected: _ipVersion, label: (v) => v == 0 ? l.any : 'IPv$v', onChanged: (v) => setState(() => _ipVersion = v), width: 100)),
          Text(l.ruleTrafficNote, style: AppText.secondary.copyWith(color: c.inkSecondary)),
        ]),
      ),
      _Fold(
        title: l.ruleSetUrls,
        count: _urls.length,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(l.ruleSetUrlsHint, style: AppText.secondary.copyWith(color: _urlsValid || _urls.any(_isSite) ? c.inkSecondary : c.danger))),
          SprTextField(controller: _ctl(_urlsKey), invalid: !_urlsValid, mono: true, hint: 'https://example.com/rules.srs', minLines: 2, maxLines: 6, onChanged: (_) => setState(() {})),
          const SizedBox(height: 10),
        ]),
      ),
      Text(l.ruleOneValuePerLine, style: AppText.secondary.copyWith(color: c.inkSecondary)),
    ]);
  }

  /// The network this device is on. What names a network differs by system: only Android tells a background service the Wi-Fi's name (with
  /// a permission), and only the others tell the router's address. A field that has values is shown everywhere.
  Widget _networkFold(AppL10n l) {
    final c = context.c;
    final fields = _fieldGroups(l).firstWhere((g) => g.$1 == l.ruleGroupNetwork).$2;
    final here = isAndroid ? const {'wifi_ssid', 'wifi_bssid'} : const {'gateway_mac_address'};
    final old = (ref.watch(syncProvider).status?.apiRev ?? networkRev) < networkRev;
    return _Fold(
      title: l.ruleGroupNetwork,
      count: [for (final f in fields) _lines(f.key).length].fold(_networkType.length, (a, b) => a + b),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (old) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.networkOldService, style: AppText.secondary.copyWith(color: c.warning))),
        _row(
          l.fNetworkType,
          l.fNetworkTypeHint,
          _chips([for (final t in _networkTypes) if (t != 'cellular' || isAndroid || _networkType.contains(t)) t], _networkType, label: (v) => switch (v) { 'wifi' => l.netWifi, 'ethernet' => l.netEthernet, _ => l.netCellular }),
          below: true,
        ),
        for (final f in fields)
          if (here.contains(f.key) || _lines(f.key).isNotEmpty) _field(f, l),
        SprButton(l.useCurrentNetwork, size: SprSize.small, onPressed: _addCurrentNetwork),
        if (isAndroid) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.wifiAccessNote, style: AppText.caption.copyWith(color: c.inkSecondary))),
        Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l.ruleNetworkNote, style: AppText.secondary.copyWith(color: c.inkSecondary))),
      ]),
    );
  }

  Future<void> _addCurrentNetwork() async {
    final l = AppL10n.of(context);
    final n = await ref.read(nativeProvider).currentNetwork();
    if (!mounted) return;
    if (n == null) return showToast(context, l.wifiNoAccess);
    // The name covers every access point of the network, so the access point is left for the person to add.
    final (key, value) = isAndroid ? ('wifi_ssid', n.ssid) : ('gateway_mac_address', n.router);
    if (value.isEmpty) return showToast(context, l.networkNotFound);
    final have = _lines(key);
    if (!have.contains(value)) setState(() => _ctl(key).text = [...have, value].join('\n'));
  }

  /// A built-in rule: what it matches, its country for the country one, and where it sends that.
  Widget _builtinEditor(AppL10n l, BuiltinRule b) {
    final c = context.c;
    // What it matches, as the service gets it: the address ranges, or the addresses of its rule-sets.
    final matches = switch (b) {
      BuiltinRule.lan => lanCidrs,
      BuiltinRule.country => _countrySets ?? countryRuleSets(_country ?? defaultCountry),
      _ => b.ruleSets ?? const <String>[],
    };
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(builtinDescription(l, b), style: AppText.secondary.copyWith(color: c.inkSecondary)),
      ),
      if (b == BuiltinRule.apps) Flexible(child: _AppPicker(selected: _apps, onChanged: () => setState(() {}))),
      // What the person chooses first; the fixed match, which is only to read, under it.
      if (b == BuiltinRule.country)
        _row(
          l.country,
          null,
          CountrySelect(
            selected: _country,
            title: l.country,
            onChanged: (code, sets) => setState(() {
              _country = code;
              _countrySets = sets;
            }),
          ),
        ),
      if (b != BuiltinRule.apps) _actionRow(l), // the apps rule always goes direct
      if (matches.isNotEmpty) ...[
        const SizedBox(height: 6),
        // Plain rows, a hairline between them: a list to read and copy from, not a field. Folded: few people need it.
        _Fold(
          title: b == BuiltinRule.lan ? l.builtinRanges : l.ruleSetUrls,
          count: matches.length,
          startOpen: false,
          child: Column(children: [
          for (final (i, m) in matches.indexed) ...[
            if (i > 0) const SprHairline(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                Expanded(child: MiddleEllipsis(m, style: AppText.mono(12, 500).copyWith(color: c.inkSecondary))),
                const SizedBox(width: 8),
                _CopyButton(
                  tooltip: l.copy,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: m));
                    if (mounted) showToast(context, l.copied);
                  },
                ),
              ]),
            ),
          ],
          ]),
        ),
      ],
    ]);
  }

  Widget _readyList(AppL10n l, List<RoutingRule> have) {
    final c = context.c;
    final names = _releaseNames;
    if (names == null) return const Padding(padding: EdgeInsets.symmetric(vertical: 40), child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))));
    final added = {for (final r in have) r.name};
    final q = _query.text.trim().toLowerCase();
    final items = [
      for (final n in names)
        if (!added.contains(describeRelease(n).title) && (q.isEmpty || describeRelease(n).title.toLowerCase().contains(q) || describeRelease(n).description.toLowerCase().contains(q))) describeRelease(n),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SprTextField(controller: _query, hint: l.searchRules, onChanged: (_) => setState(() {})),
      const SizedBox(height: 12),
      if (_releaseFailed) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.readyUnreachable, style: AppText.secondary.copyWith(color: c.warning))),
      if (items.isEmpty)
        Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text(q.isEmpty ? l.readyAllAdded : l.noRulesMatch, style: AppText.body.copyWith(color: c.inkSecondary))))
      else
        for (final e in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.title, style: AppText.bodyStrong.copyWith(color: c.ink)),
                  if (e.description.isNotEmpty) Text(e.description, style: AppText.secondary.copyWith(color: c.inkSecondary)),
                ]),
              ),
              const SizedBox(width: 10),
              SprSelect<RuleAction>(
                options: const [RuleAction.direct, RuleAction.block, RuleAction.tunnel],
                selected: _readyActions[e.name] ?? actionOf(e.action),
                label: (a) => a == RuleAction.tunnel ? l.activeServer : actionLabel(l, a),
                onChanged: (a) => setState(() => _readyActions[e.name] = a),
                width: 150,
              ),
              const SizedBox(width: 8),
              SprButton(l.add, size: SprSize.small, onPressed: () async {
                final why = await ref.read(rulesProvider.notifier).addRelease(e.name, action: _readyActions[e.name] ?? actionOf(e.action));
                if (mounted) setState(() => _error = why);
              }),
            ]),
          ),
      const SizedBox(height: 8),
      Text(l.ruleActionsNote, style: AppText.secondary.copyWith(color: c.inkSecondary)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final rules = ref.watch(rulesProvider);
    final builtin = _builtin;
    final custom = _kind == _Kind.custom;
    final picking = _kind == _Kind.ready && _adding;
    return SprDialog(
      title: _editing
          ? ruleTitle(l, widget.editing!)
          : _copying
          ? l.duplicate
          : switch (_kind) { _Kind.ready => l.ruleAddReady, _Kind.url => l.ruleAddUrl, _Kind.file => l.ruleAddFile, _Kind.custom => l.ruleCreate },
      width: 620,
      // The apps rule keeps its sentence and search in place: only the list of apps scrolls.
      scrollable: builtin != BuiltinRule.apps,
      footer: builtin == BuiltinRule.apps ? Text(l.appsChosen(_apps.length), style: AppText.secondary.copyWith(color: c.inkSecondary)) : null,
      trailing: _editing && canDuplicate(widget.editing!)
          ? SprRoundButton(icon: LucideIcons.copyPlus, size: SprSize.small, tooltip: l.duplicate, onPressed: _busy ? null : _duplicate)
          : null,
      actions: [
        // Delete one of the person's own (Update now stays on the row's menu).
        if (_editing && widget.editing!.builtin == null)
          SprButton(l.delete, kind: SprButtonKind.danger, onPressed: _busy ? null : _delete),
        SprButton(picking ? l.done : l.cancel, onPressed: () => Navigator.pop(context)),
        if (!picking) SprButton(_editing || _copying ? l.save : (_kind == _Kind.file ? l.importBtn : l.add), kind: SprButtonKind.solid, onPressed: _valid && !_busy ? _save : null),
      ],
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (builtin == BuiltinRule.apps)
          Flexible(child: _builtinEditor(l, builtin!))
        else if (builtin != null)
          _builtinEditor(l, builtin)
        else if (custom)
          _customBuilder(l)
        else if (picking)
          _readyList(l, rules.rules)
        else ...[
          if (_kind == _Kind.file && _adding) ...[
            FormRowBox(title: _fileName ?? l.noFileChosen, trailing: SprButton(l.chooseFile, size: SprSize.small, onPressed: _pickFile)),
            const SizedBox(height: 14),
          ],
          Labeled(l.name, SprTextField(controller: _name, hint: l.ruleNameHint, onChanged: (_) => setState(() {}))),
          if (_kind == _Kind.url && _adding) Labeled(l.ruleUrlField, SprTextField(controller: _url, keyboard: TextInputType.url, hint: 'https://', mono: true, onChanged: (_) => setState(() {}))),
          if (_kind == _Kind.file && _adding) Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(l.ruleFileNote, style: AppText.secondary.copyWith(color: c.inkSecondary))),
          _actionRow(l),
        ],
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: AppText.secondary.copyWith(color: c.danger))),
      ]),
    );
  }
}

/// A custom rule that is a plain list: its name, what it does, and its sites, addresses and apps. Everything else a rule can match is in
/// the full editor, a tap away with what was changed here.
class _ListDialog extends ConsumerStatefulWidget {
  const _ListDialog({required this.rule, required this.copying, required this.matches});
  final RoutingRule rule;

  /// Adds a copy of [rule] on save.
  final bool copying;
  final List<RuleMatch> matches;

  @override
  ConsumerState<_ListDialog> createState() => _ListDialogState();
}

class _ListDialogState extends ConsumerState<_ListDialog> {
  late final _name = TextEditingController(text: widget.copying ? freeRuleName(ref.read(rulesProvider).rules, widget.rule.name) : widget.rule.name);
  late RuleAction _action = widget.rule.action;
  late String? _serverId = widget.rule.serverId;
  late List<RuleMatch> _matches = widget.matches;
  final _sites = GlobalKey<SiteListState>();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _advanced() {
    _matches = _sites.currentState?.commit() ?? _matches;
    final nav = Navigator.of(context);
    final draft = (name: _name.text, fields: fieldsOf(_matches), action: _action, serverId: _serverId);
    nav.pop();
    unawaited(showAppDialog<void>(nav.context, (_) => _RuleDialog(editing: widget.copying ? null : widget.rule, copyOf: widget.copying ? widget.rule : null, draft: draft)));
  }

  /// Closes this dialog (its unsaved changes too) for one adding a copy of the rule as saved.
  void _duplicate() {
    final nav = Navigator.of(context);
    nav.pop();
    unawaited(_open(nav.context, copyOf: widget.rule));
  }

  Future<void> _delete() async {
    if (await confirmDeleteRule(context, ref, widget.rule.id) && mounted) Navigator.pop(context);
  }

  Future<void> _save() async {
    final matches = _sites.currentState?.commit();
    if (matches == null) return;
    final n = ref.read(rulesProvider.notifier), r = widget.rule, name = _name.text.trim();
    var why = ruleNameProblem(AppL10n.of(context), ref.read(rulesProvider).rules, name, except: widget.copying ? null : r.id);
    setState(() {
      _error = why;
      _busy = why == null;
    });
    if (why != null) return;
    final serverId = _action == RuleAction.tunnel ? _serverId : null;
    if (widget.copying) {
      why = await n.addCustom(name, fieldsOf(matches), const [], action: _action, serverId: serverId, after: r.id);
    } else {
      why = await n.editCustom(r.id, name, fieldsOf(matches), const []);
      if (why == null) await n.setAction(r.id, _action, serverId: serverId);
    }
    if (!mounted) return;
    if (why == null) return Navigator.pop(context);
    setState(() {
      _busy = false;
      _error = why;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return SprDialog(
      title: widget.copying ? l.duplicate : widget.rule.name,
      width: 520,
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (!widget.copying) ...[SprRoundButton(icon: LucideIcons.copyPlus, size: SprSize.small, tooltip: l.duplicate, onPressed: _busy ? null : _duplicate), const SizedBox(width: 4)],
        SprButton(l.advanced, size: SprSize.small, kind: SprButtonKind.plain, onPressed: _busy ? null : _advanced),
      ]),
      actions: [
        if (!widget.copying) SprButton(l.delete, kind: SprButtonKind.danger, onPressed: _busy ? null : _delete),
        SprButton(l.cancel, onPressed: () => Navigator.pop(context)),
        SprButton(l.save, kind: SprButtonKind.solid, onPressed: _busy ? null : _save),
      ],
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Labeled(l.name, SprTextField(controller: _name, hint: l.ruleNameHint, onChanged: (_) => setState(() => _error = null))),
        RuleActionField(
          action: _action,
          serverId: _serverId,
          onPick: (a, id) => setState(() {
            _action = a;
            _serverId = id;
          }),
        ),
        SiteList(key: _sites, matches: _matches, onChanged: (v) => _matches = v),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: AppText.secondary.copyWith(color: context.c.danger))),
      ]),
    );
  }
}

/// The rule-set addresses' field in [_RuleDialogState]'s controllers.
const _urlsKey = 'rule_set_urls';

/// What a built-in rule matches, in a sentence.
String builtinDescription(AppL10n l, BuiltinRule b) => switch (b) {
  BuiltinRule.ipv6 => l.builtinIpv6Desc,
  BuiltinRule.lan => l.builtinLanDesc,
  BuiltinRule.apps => isAndroid ? l.builtinAppsDescAndroid : l.builtinAppsDesc,
  BuiltinRule.apple => l.builtinAppleDesc,
  BuiltinRule.ads => l.builtinAdsDesc,
  BuiltinRule.threats => l.threatsPageDesc,
  BuiltinRule.country => l.builtinCountryDesc,
};

/// A section of a custom rule that opens and closes, in a box: its title, how many values it holds, and the fields. One with values
/// starts open.
class _Fold extends StatefulWidget {
  const _Fold({required this.title, required this.count, required this.child, this.startOpen});
  final String title;
  final int count;

  /// Open at first; null opens one with values (and one whose values arrive later).
  final bool? startOpen;
  final Widget child;

  @override
  State<_Fold> createState() => _FoldState();
}

class _FoldState extends State<_Fold> {
  late bool _open = widget.startOpen ?? widget.count > 0;

  @override
  void didUpdateWidget(_Fold old) {
    super.didUpdateWidget(old);
    // Values that arrive after it was built (an edited rule loads them) open it.
    if (widget.startOpen == null && old.count == 0 && widget.count > 0 && !_open) _open = true;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: c.hairline)),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SprPressable(
            onTap: () => setState(() => _open = !_open),
            builder: (context, hover, _, _) => AnimatedContainer(
              duration: Motion.fast,
              color: hover ? c.hover : Colors.transparent,
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(children: [
                Expanded(child: Text(widget.title, style: AppText.bodyStrong.copyWith(color: c.ink))),
                if (widget.count > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: c.accent.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6)),
                    child: Text('${widget.count}', style: fontStyle(11.5, 600, c.accent)),
                  ),
                const SizedBox(width: 8),
                AnimatedRotation(turns: _open ? 0.5 : 0, duration: Motion.fast, child: Icon(LucideIcons.chevronDown, size: 16, color: c.inkSecondary)),
              ]),
            ),
          ),
          AnimatedSize(
            duration: Motion.fast,
            alignment: Alignment.topCenter,
            child: _open ? Padding(padding: const EdgeInsets.fromLTRB(14, 4, 14, 4), child: widget.child) : const SizedBox(width: double.infinity),
          ),
        ]),
      ),
    );
  }
}

/// A line of text with a control at its end, in a recessed box (the file picker's row).
class FormRowBox extends StatelessWidget {
  const FormRowBox({super.key, required this.title, required this.trailing});
  final String title;
  final Widget trailing;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: c.hairline)),
      child: Row(children: [Expanded(child: Text(title, style: AppText.body.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis)), trailing]),
    );
  }
}

/// What a route test asks about: a pasted link is its host (and port), anything else is as typed.
String routeQuery(String text) {
  final q = text.trim();
  final rest = q.replaceFirst(RegExp(r'^[a-z][a-z0-9+.-]*://', caseSensitive: false), '');
  final host = rest.split(RegExp(r'[/?#]')).first.split('@').last;
  // A plain http link goes to port 80; the service assumes 443 when none is given.
  final http = q.toLowerCase().startsWith('http://') && host.isNotEmpty && !RegExp(r':\d+$').hasMatch(host.replaceFirst(RegExp(r'^\[.*\]'), ''));
  return http ? '$host:80' : host;
}

class _RouteTestDialog extends StatelessWidget {
  const _RouteTestDialog();

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return SprDialog(
      title: l.moreRouteTitle,
      width: 480,
      scrollable: false,
      actions: [SprButton(l.close, onPressed: () => Navigator.pop(context))],
      child: const RouteTestForm(autofocus: true),
    );
  }
}

/// Asks the service where a site or address would go, and says what decided.
class RouteTestForm extends ConsumerStatefulWidget {
  const RouteTestForm({super.key, this.autofocus = false});
  final bool autofocus;
  @override
  ConsumerState<RouteTestForm> createState() => _RouteTestFormState();
}

class _RouteTestFormState extends ConsumerState<RouteTestForm> {
  final _ctl = TextEditingController();
  String? _result;

  /// What decided it; null for an error.
  String? _why;

  /// What the name was looked up as, or that it could not be; null when that decides nothing.
  String? _note;

  /// What the answer does with the address: its icon and color; null for an error.
  RuleAction? _action;
  bool _running = false;

  /// Set once a test runs past a moment: a quick answer shows no spinner, a slow one (big lists to search) does.
  bool _slow = false;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final l = AppL10n.of(context);
    final q = routeQuery(_ctl.text);
    if (q.isEmpty || _running) return;
    _running = true;
    final slow = Timer(const Duration(milliseconds: 300), () => mounted ? setState(() => _slow = true) : null);
    try {
      final r = await ref.read(apiProvider).routeTest(q);
      // A bypass sends the address straight out, whatever the server's own action.
      final action = r.kind == 'bypass' ? RuleAction.direct : RuleAction.values.firstWhere((a) => a.name == r.action, orElse: () => RuleAction.tunnel);
      if (!mounted) return;
      setState(() {
        _action = action;
        // Where it goes; a rule for one server names it.
        _result = action == RuleAction.tunnel && r.tunnel.isNotEmpty ? r.tunnel : actionLabel(l, action);
        _why = switch (r.kind) {
          'list' => l.routeTestDecided(storedRuleTitle(l, ref.read(rulesProvider).rules, r.list)),
          'local' => l.routeTestDecided(l.builtinLan),
          'ipv6' => l.routeTestDecided(l.blockIpv6),
          'dns_bypass' => l.routeTestDecided(l.blockDnsBypass),
          'bypass' => l.routeTestBypass(r.tunnel), // the service sends the server's name
          _ => l.routeTestNoMatch,
        };
        // A rule that matched the name decided without its address.
        _note = switch (r.unresolved) {
          _ when r.address.isNotEmpty => l.routeTestAddress(r.address),
          _ when r.kind != 'default' => null,
          'off' => l.routeTestOff,
          'no_address' => l.routeTestNoAddress,
          'failed' => l.routeTestLookupFailed,
          _ => null,
        };
      });
    } on GrpcError catch (e) {
      if (mounted) {
        setState(() {
          _action = null;
          _why = null;
          _note = null;
          _result = e.message ?? 'The service could not answer.';
        });
      }
    } finally {
      slow.cancel();
      _running = false;
      if (mounted && _slow) setState(() => _slow = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    final action = _action;
    final tone = action == null ? c.danger : actionTone(c, action);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Expanded(child: SprTextField(controller: _ctl, hint: l.routeTestHint, mono: true, autofocus: widget.autofocus, onSubmitted: (_) => _run())),
          const SizedBox(width: 8),
          SprButton(l.routeTestAsk, kind: SprButtonKind.solid, busy: _slow, onPressed: _run),
        ]),
        AnimatedSize(
          duration: Motion.medium,
          alignment: Alignment.topCenter,
          child: _result == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: tone.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: 2, end: 10),
                        child: Icon(action == null ? LucideIcons.circleAlert : actionIcon(action), size: 16, color: tone),
                      ),
                      Expanded(
                        child: SelectionArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_result!, style: (action == null ? AppText.body : AppText.bodyStrong).copyWith(color: c.ink)),
                          for (final line in [?_why, ?_note]) Padding(padding: const EdgeInsets.only(top: 4), child: Text(line, style: AppText.secondary.copyWith(color: c.inkSecondary))),
                        ])),
                      ),
                    ]),
                  ),
                ),
        ),
      ]);
  }
}

/// The apps rule's list: every installed app with a box to tick, searchable. The ones already picked come first (as the dialog opened:
/// a tick doesn't move a row). A picked app no longer installed stays listed by its id, so it can be unticked.
class _AppPicker extends ConsumerStatefulWidget {
  const _AppPicker({required this.selected, required this.onChanged});

  /// Changed in place.
  final Set<String> selected;
  final VoidCallback onChanged;

  @override
  ConsumerState<_AppPicker> createState() => _AppPickerState();
}

class _AppPickerState extends ConsumerState<_AppPicker> {
  late final _first = {...widget.selected};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l = AppL10n.of(context);
    final apps = ref.watch(installedAppsProvider);
    final Widget body;
    if (apps.value case final all?) {
      final known = {for (final a in all) a.id};
      final q = _query.trim().toLowerCase();
      final items = [
        for (final id in _first) if (!known.contains(id)) InstalledApp(id, id.split('/').last.replaceAll('.app', ''), null),
        ...all.where((a) => _first.contains(a.id)),
        ...all.where((a) => !_first.contains(a.id)),
      ].where((a) => q.isEmpty || a.name.toLowerCase().contains(q) || a.id.toLowerCase().contains(q)).toList();
      body = items.isEmpty
          ? Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text(l.noAppsMatch, style: AppText.body.copyWith(color: c.inkSecondary))))
          : ListView.builder(shrinkWrap: true, itemCount: items.length, itemBuilder: (_, i) => _row(items[i]));
    } else if (apps.hasError) {
      body = Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text(l.appsUnreadable, style: AppText.body.copyWith(color: c.warning))));
    } else {
      body = const Padding(padding: EdgeInsets.symmetric(vertical: 40), child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))));
    }
    // The search stays where it is; the list under it takes the room that is left and scrolls.
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SprSearchField(value: _query, hint: l.searchApps, onChanged: (v) => setState(() => _query = v)),
      const SizedBox(height: 8),
      Flexible(child: body),
    ]);
  }

  Widget _row(InstalledApp a) {
    final c = context.c;
    final on = widget.selected.contains(a.id);
    return SprPressable(
      onTap: () {
        on ? widget.selected.remove(a.id) : widget.selected.add(a.id);
        widget.onChanged();
      },
      builder: (context, hover, _, _) => AnimatedContainer(
        duration: Motion.fast,
        height: 48,
        decoration: BoxDecoration(color: hover ? c.hover : Colors.transparent, borderRadius: BorderRadius.circular(Radii.row)),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(children: [
          SizedBox.square(
            dimension: 26,
            child: a.icon != null
                ? Image.memory(a.icon!, gaplessPlayback: true, filterQuality: FilterQuality.medium)
                : Icon(LucideIcons.appWindow, size: 20, color: c.inkSecondary),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(a.name, style: AppText.body.copyWith(color: c.ink), maxLines: 1, overflow: TextOverflow.ellipsis)),
          SprCheckbox(value: on),
        ]),
      ),
    );
  }
}

/// One line of text that, when it doesn't fit, keeps its start and its end and drops the middle (`https://raw…/geoip-ir.srs`). Left to
/// right always: it is for addresses and paths.
class MiddleEllipsis extends StatelessWidget {
  const MiddleEllipsis(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
    final scaler = MediaQuery.textScalerOf(context);
    bool fits(String s) {
      final p = TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 1)..layout();
      final ok = p.width <= box.maxWidth;
      p.dispose();
      return ok;
    }

    String cut(int keep) => '${text.substring(0, (keep + 1) ~/ 2)}…${text.substring(text.length - keep ~/ 2)}';
    var shown = text;
    if (!fits(text)) {
      // The most characters kept that still fit: a binary search over how many.
      var lo = 0, hi = text.length - 1;
      while (lo < hi) {
        final mid = (lo + hi + 1) ~/ 2;
        fits(cut(mid)) ? lo = mid : hi = mid - 1;
      }
      shown = cut(lo);
    }
    return Text(shown, style: style, maxLines: 1, softWrap: false, textDirection: TextDirection.ltr, overflow: TextOverflow.clip);
  });
}

/// Copy as a bare icon: no fill until the pointer is on it.
class _CopyButton extends StatelessWidget {
  const _CopyButton({required this.tooltip, required this.onPressed});
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SprPressable(
      onTap: onPressed,
      semanticLabel: tooltip,
      tooltip: tooltip,
      builder: (context, hover, pressed, focused) => focusRing(
        context,
        focused,
        AnimatedContainer(
          duration: Motion.fast,
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: hover || pressed ? c.hover : c.hover.withValues(alpha: 0), borderRadius: BorderRadius.circular(Radii.row)),
          child: Icon(LucideIcons.copy, size: 16, color: hover ? c.ink : c.inkSecondary),
        ),
        radius: Radii.row,
      ),
    );
  }
}
