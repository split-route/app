import '../l10n/app_localizations.dart';
import 'action.dart';

String askTitle(AppL10n l, Ask a) => switch (a.kind) {
  AskKind.disconnect => l.linkDisconnectTitle,
  AskKind.pause => l.linkPauseTitle(int.parse(a.name)),
  AskKind.server => l.linkServerTitle(a.name),
  AskKind.auto => l.askAuto(a.name),
  AskKind.profile => l.linkProfileTitle(a.name),
  AskKind.defaultRoute => l.askDefaultRoute(a.name),
  AskKind.addRule => l.askAddRule(a.name),
  AskKind.changeRule => l.askChangeRule(a.name),
  AskKind.removeRule || AskKind.removeSubscription || AskKind.removeProfile || AskKind.removeMode => l.askRemove(a.name),
  AskKind.addSubscription => l.askAddSubscription(a.name),
  AskKind.changeSubscription || AskKind.changeServer => l.askChange(a.name),
  AskKind.removeServers => l.askRemoveServers(int.parse(a.name)),
  AskKind.signIn => l.askSignInSave(a.name),
  AskKind.settings => l.askSettings,
  AskKind.warp => l.askWarp,
  AskKind.serviceInstall => l.askServiceInstall,
  AskKind.serviceRestart => l.askServiceRestart,
  AskKind.serviceUninstall => l.askServiceUninstall,
  AskKind.appUpdate => l.askAppUpdate(a.name),
  AskKind.resetStatistics => l.askResetStatistics,
  AskKind.closeConnections => l.askCloseConnections(int.parse(a.name)),
};

/// What can't be brought back.
const _forGood = {AskKind.removeRule, AskKind.removeSubscription, AskKind.removeProfile, AskKind.removeMode, AskKind.removeServers, AskKind.resetStatistics, AskKind.serviceUninstall};

bool askForGood(Ask a) => _forGood.contains(a.kind);

/// The whole question as text, for a program that shows it to the person itself.
String askText(AppL10n l, Ask a) => [askTitle(l, a), ...a.details.map((d) => '  $d'), if (askForGood(a)) l.askForGood].join('\n');
