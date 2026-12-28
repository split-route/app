import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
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
import '../../domain/deep_link.dart' show isSubscriptionLink;
import '../../domain/server_form.dart' as form;
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/services.dart' show repoProvider, secretsProvider;
import '../../store/database.dart' show SubscriptionsCompanion;
import '../../store/repository.dart' show StoreError;
import '../shared/privacy.dart' show SecureScreen;
import 'server_form_view.dart';

/// The add dialog for one way of adding: a subscription, or a pasted text and a hand-made server (the two tabs).
/// [url] and [text] fill the form when an import that could not finish hands over to it.
Future<void> showAddSubscription(BuildContext context, {String url = ''}) => showAppDialog<void>(context, (_) => SecureScreen(child: _AddServersDialog(tabs: const [_Tab.subscription], url: url)));
Future<void> showAddManually(BuildContext context, {String text = ''}) => showAppDialog<void>(context, (_) => SecureScreen(child: _AddServersDialog(tabs: const [_Tab.paste, _Tab.manual], text: text)));
Future<void> showSubscriptionDialog(BuildContext context, Subscription s) => showAppDialog<void>(context, (_) => SecureScreen(child: _SubscriptionDialog(sub: s)));

/// A caption over a field.
class Labeled extends StatelessWidget {
  const Labeled(this.label, this.child, {super.key, this.trailing, this.help});
  final String label;
  final Widget child;

  /// What to put in, under the label: read before typing, and never behind the keyboard. (What is wrong goes under the field.)
  final String? help;

  /// At the end of the label's line.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: help == null ? 6 : 2),
          child: Row(children: [
            Expanded(child: Text(label, style: AppText.secondary.copyWith(color: context.c.inkSecondary, fontWeight: FontWeight.w600))),
            ?trailing,
          ]),
        ),
        if (help != null) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(help!, style: AppText.secondary.copyWith(color: context.c.inkSecondary))),
        child,
      ],
    ),
  );
}

enum _Tab { paste, subscription, manual }

class _AddServersDialog extends ConsumerStatefulWidget {
  const _AddServersDialog({required this.tabs, this.url = '', this.text = ''});
  final List<_Tab> tabs;
  final String url, text;
  @override
  ConsumerState<_AddServersDialog> createState() => _AddServersDialogState();
}

class _AddServersDialogState extends ConsumerState<_AddServersDialog> {
  late _Tab _tab = widget.tabs.first;
  final _paste = TextEditingController();
  final _subName = TextEditingController();
  final _subUrl = TextEditingController();
  final _ua = TextEditingController();
  final _max = TextEditingController();
  final _include = TextEditingController();
  final _exclude = TextEditingController();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _port = TextEditingController(text: '443');
  final _secret = TextEditingController();
  bool _advanced = false;

  @override
  void initState() {
    super.initState();
    _subUrl.text = widget.url;
    _paste.text = widget.text;
  }

  @override
  void dispose() {
    for (final c in [_paste, _subName, _subUrl, _ua, _max, _include, _exclude, _name, _address, _port, _secret]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _canAdd => switch (_tab) {
    _Tab.paste => _paste.text.trim().isNotEmpty,
    _Tab.subscription => _subUrl.text.trim().startsWith(RegExp('https?://', caseSensitive: false)),
    _Tab.manual => true,
  };

  String _udp = '', _insecure = '', _tfo = '';
  final _manual = ServerFormController('vless', form.blank('vless'));
  String? _error;
  bool _busy = false;

  Future<void> _add() async {
    final n = ref.read(serversProvider.notifier);
    final l0 = AppL10n.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      switch (_tab) {
        case _Tab.manual:
          // The same form as the editor: checked here, then by the core's importer (every refusal applies), then added.
          if (!_manual.flush()) throw StoreError(l0.jsonNotValid);
          final why = form.problem(_manual.kind, _manual.opts);
          if (why != null) throw StoreError(why);
          final tag = _name.text.trim().isEmpty
              ? (form.string(_manual.opts, ['server']).isEmpty ? form.string(_manual.opts, ['peers', '0', 'address']) : form.string(_manual.opts, ['server']))
              : _name.text.trim();
          final r = await n.addFromText(form.wrapped(form.normalized(_manual.opts), tag: tag));
          if (r.added == 0) throw StoreError(r.skipped.isEmpty ? 'Nothing was added.' : r.skipped.join('\n'));
        case _Tab.paste:
          // A subscription address pasted here (people do not always know which is which) is added as one.
          if (isSubscriptionLink(_paste.text)) {
            final sub = await n.addSubscription('', _paste.text.trim());
            if (sub == null) throw StoreError(ref.read(serversProvider).message ?? 'The subscription could not be added.');
            break;
          }
          final r = await n.addFromText(_paste.text);
          if (r.added == 0) throw StoreError(r.skipped.isEmpty ? 'No server found in the text.' : r.skipped.join('\n'));
        case _Tab.subscription:
          final sub = await n.addSubscription(
            _subName.text,
            _subUrl.text,
            userAgent: _ua.text.trim(),
            max: int.tryParse(_max.text) ?? 0,
            include: _include.text.trim(),
            exclude: _exclude.text.trim(),
            udpRelay: _udp,
            allowInsecure: _insecure,
            tcpFastOpen: _tfo,
          );
          if (sub == null) throw StoreError(ref.read(serversProvider).message ?? 'The subscription could not be added.');
      }
      if (mounted) Navigator.pop(context);
    } on StoreError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on GrpcError catch (e) {
      if (mounted) setState(() => _error = e.message ?? 'The service refused it.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    String tabLabel(_Tab t) => switch (t) {
      _Tab.paste => l.tabPaste,
      _Tab.subscription => l.tabSubscription,
      _Tab.manual => l.tabManual,
    };
    return SprDialog(
      title: switch (widget.tabs) { [_Tab.subscription] => l.addSubscription, [_Tab.paste, _Tab.manual] => l.addManually, _ => l.addServers },
      width: 560,
      actions: [
        SprButton(l.cancel, onPressed: () => Navigator.pop(context)),
        SprButton(l.add, kind: SprButtonKind.solid, busy: _busy, onPressed: _canAdd ? _add : null),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.tabs.length > 1) ...[
            SprSegmentTabs<_Tab>(
              options: widget.tabs,
              selected: _tab,
              label: tabLabel,
              onChanged: (t) => setState(() => _tab = t),
              expand: true,
              iconOf: (t) => switch (t) {
                _Tab.paste => LucideIcons.clipboard,
                _Tab.subscription => LucideIcons.link,
                _Tab.manual => LucideIcons.pencil,
              },
            ),
            const SizedBox(height: 18),
          ],
          AnimatedSize(
            duration: Motion.medium,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: Motion.fast,
              child: KeyedSubtree(
                key: ValueKey(_tab),
                child: switch (_tab) {
                  _Tab.paste => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SprTextField(controller: _paste, hint: l.pasteHint, mono: true, minLines: 7, maxLines: 7, onChanged: (_) => setState(() {})),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          SprButton(
                            l.tabPaste,
                            icon: LucideIcons.clipboard,
                            size: SprSize.small,
                            onPressed: () async {
                              final d = await Clipboard.getData(Clipboard.kTextPlain);
                              if (d?.text != null) setState(() => _paste.text = d!.text!);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  _Tab.subscription => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Labeled(l.subscriptionUrl, SprTextField(controller: _subUrl, keyboard: TextInputType.url, hint: 'https://', onChanged: (_) => setState(() {}))),
                      Labeled(l.subscriptionName, SprTextField(controller: _subName, hint: l.optional)),
                      SprPressable(
                        onTap: () => setState(() => _advanced = !_advanced),
                        builder: (_, _, _, _) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              AnimatedRotation(
                                turns: _advanced ? (context.isRtl ? -0.25 : 0.25) : 0,
                                duration: Motion.fast,
                                child: const SprChevron(size: 14),
                              ),
                              const SizedBox(width: 6),
                              Text(l.advancedOptions, style: AppText.bodyStrong.copyWith(color: c.inkSecondary)),
                            ],
                          ),
                        ),
                      ),
                      if (_advanced) ...[
                        Labeled(l.userAgent, SprTextField(controller: _ua, keyboard: TextInputType.text, hint: 'ExampleClient/1.0')),
                        Labeled(l.maxServers, SprTextField(controller: _max, hint: '∞', keyboard: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly])),
                        Labeled(l.includeFilter, SprTextField(controller: _include, mono: true, hint: '^(DE|NL)')),
                        Labeled(l.excludeFilter, SprTextField(controller: _exclude, mono: true, hint: 'test|expired')),
                        _forcedRow(l.subUdpRelay, _udp, (v) => setState(() => _udp = v), l),
                        _forcedRow(l.subAllowInsecure, _insecure, (v) => setState(() => _insecure = v), l),
                        _forcedRow(l.subTcpFastOpen, _tfo, (v) => setState(() => _tfo = v), l),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(l.subForcedNote, style: AppText.secondary.copyWith(color: c.inkSecondary)),
                        ),
                      ],
                    ],
                  ),
                  _Tab.manual => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Labeled(l.name, SprTextField(controller: _name, hint: l.serverNameHint)),
                      ServerFormView(controller: _manual),
                    ],
                  ),
                },
              ),
            ),
          ),
          if (_error != null) ...[const SizedBox(height: 12), Text(_error!, style: AppText.secondary.copyWith(color: c.danger))],
        ],
      ),
    );
  }
}

class _SubscriptionDialog extends ConsumerStatefulWidget {
  const _SubscriptionDialog({required this.sub});
  final Subscription sub;
  @override
  ConsumerState<_SubscriptionDialog> createState() => _SubscriptionDialogState();
}

class _SubscriptionDialogState extends ConsumerState<_SubscriptionDialog> {
  late final _name = TextEditingController(text: widget.sub.name);
  late final _url = TextEditingController(text: ref.read(secretsProvider).subscriptionUrl(widget.sub.id) ?? '');
  final _ua = TextEditingController();
  final _max = TextEditingController();
  final _include = TextEditingController();
  final _exclude = TextEditingController();
  String _udp = '', _insecure = '', _tfo = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    ref.read(repoProvider).subscriptions().then((rows) {
      final r = rows.where((s) => s.id == widget.sub.id).firstOrNull;
      if (r == null || !mounted) return;
      _ua.text = r.userAgent;
      _max.text = r.maxServers == 0 ? '' : '${r.maxServers}';
      _include.text = r.includeFilter;
      _exclude.text = r.excludeFilter;
      setState(() {
        _udp = r.udpRelay;
        _insecure = r.allowInsecure;
        _tfo = r.tcpFastOpen;
      });
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _url, _ua, _max, _include, _exclude]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final url = Uri.tryParse(_url.text.trim());
    if (url == null || !const {'http', 'https'}.contains(url.scheme) || url.host.isEmpty) {
      setState(() => _error = 'A subscription address must be an http or https address.');
      return;
    }
    final repo = ref.read(repoProvider);
    await repo.updateSubscription(
      widget.sub.id,
      SubscriptionsCompanion(
        name: Value(_name.text.trim().isEmpty ? widget.sub.name : _name.text.trim()),
        userAgent: Value(_ua.text.trim()),
        maxServers: Value(int.tryParse(_max.text) ?? 0),
        includeFilter: Value(_include.text.trim()),
        excludeFilter: Value(_exclude.text.trim()),
        udpRelay: Value(_udp),
        allowInsecure: Value(_insecure),
        tcpFastOpen: Value(_tfo),
      ),
    );
    await ref.read(secretsProvider).saveSubscriptionUrl(widget.sub.id, _url.text.trim());
    if (!mounted) return;
    Navigator.pop(context);
    // The options change what the update keeps, so saving downloads it again.
    unawaited(ref.read(serversProvider.notifier).updateSubscription(widget.sub.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final c = context.c;
    return SprDialog(
      title: widget.sub.name,
      subtitle: l.subscriptionInfo,
      actions: [
        SprButton(
          l.delete,
          kind: SprButtonKind.danger,
          onPressed: () async {
            final r = await showConfirm(context, title: l.deleteSubscriptionTitle, message: l.deleteSubscriptionMsg, confirmLabel: l.delete, destructive: true);
            if (!r.ok || !context.mounted) return;
            final why = await ref.read(serversProvider.notifier).removeSubscription(widget.sub.id);
            if (!context.mounted) return;
            if (why == null) {
              Navigator.pop(context);
            } else {
              setState(() => _error = why);
            }
          },
        ),
        const Spacer(),
        SprButton(l.cancel, onPressed: () => Navigator.pop(context)),
        SprButton(l.save, kind: SprButtonKind.solid, onPressed: _save),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Labeled(l.name, SprTextField(controller: _name, hint: l.optional)),
          Labeled(
            l.subscriptionUrl,
            SprTextField(controller: _url, keyboard: TextInputType.url, hint: 'https://'),
          ),
          Labeled(l.userAgent, SprTextField(controller: _ua, keyboard: TextInputType.text, hint: 'ExampleClient/1.0')),
          Labeled(l.maxServers, SprTextField(controller: _max, hint: '∞', keyboard: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly])),
          Labeled(l.includeFilter, SprTextField(controller: _include, mono: true, hint: '^(DE|NL)')),
          Labeled(l.excludeFilter, SprTextField(controller: _exclude, mono: true, hint: 'test|expired')),
          _forcedRow(l.subUdpRelay, _udp, (v) => setState(() => _udp = v), l),
          _forcedRow(l.subAllowInsecure, _insecure, (v) => setState(() => _insecure = v), l),
          _forcedRow(l.subTcpFastOpen, _tfo, (v) => setState(() => _tfo = v), l),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l.subForcedNote, style: AppText.secondary.copyWith(color: c.inkSecondary)),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(_error!, style: AppText.secondary.copyWith(color: c.danger)),
            ),
        ],
      ),
    );
  }
}

/// One forced setting of a subscription: leave the provider's, or set it on or off.
Widget _forcedRow(String title, String value, ValueChanged<String> onChanged, AppL10n l) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Row(
    children: [
      Expanded(child: Text(title)),
      SprSelect<String>(
        options: const ['', 'on', 'off'],
        selected: value,
        label: (v) => switch (v) {
          'on' => l.forcedOn,
          'off' => l.forcedOff,
          _ => l.forcedDefault,
        },
        onChanged: onChanged,
        width: 130,
      ),
    ],
  ),
);
