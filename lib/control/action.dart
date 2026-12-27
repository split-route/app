import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Args = Map<String, Object?>;

/// Why an action was not done, in words for whoever asked for it.
class ControlError implements Exception {
  const ControlError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// What the person is asked before an action that takes protection away, moves traffic or deletes something.
enum AskKind {
  disconnect,
  pause,
  server,
  auto,
  profile,
  defaultRoute,
  addRule,
  changeRule,
  removeRule,
  addSubscription,
  changeSubscription,
  removeSubscription,
  changeServer,
  removeServers,
  signIn,
  removeProfile,
  removeMode,
  settings,
  warp,
  serviceInstall,
  serviceRestart,
  serviceUninstall,
  appUpdate,
  resetStatistics,
  closeConnections,
}

/// The question: what it is about, and what exactly changes, a line each.
class Ask {
  const Ask(this.kind, {this.name = '', this.details = const []});
  final AskKind kind;
  final String name;
  final List<String> details;
}

/// An action whose arguments were checked: what to ask first (null: nothing), and the work. What it names is already looked up, so what
/// the person said yes to is what is done.
class Plan {
  const Plan(this.run, {this.ask});
  final Ask? ask;
  final Future<Object?> Function() run;
}

/// One thing another program can have the app do. The MCP server and the command line both offer exactly these.
class ControlAction {
  const ControlAction(
    this.name,
    this.description,
    this.prepare, {
    this.properties = const {},
    this.required = const [],
    this.reads = false,
    this.cuts = false,
    this.private = false,
  });

  final String name;
  final String description;

  /// The arguments, as JSON Schema.
  final Map<String, Object?> properties;
  final List<String> required;

  /// It changes nothing.
  final bool reads;

  /// It can cut off the program that asked: when the person was not asked, it is undone after a while unless it is kept (see `UndoNotifier`).
  final bool cuts;

  /// It tells which sites were visited: only with the switch for it on (`K.controlPrivate`).
  final bool private;

  /// Checks the arguments; throws [ControlError] for what can't be done.
  final Future<Plan> Function(Ref ref, Args args) prepare;

  Map<String, Object?> get schema => {
    'type': 'object',
    'properties': {
      ...properties,
      if (cuts)
        'revert_after': {
          'type': 'integer',
          'minimum': 0,
          'maximum': 600,
          'description': 'Seconds until the change is undone by itself unless keep_changes is called; 0 keeps it at once. Default: 0 when the person approved it, else 60.',
        },
    },
    'required': required,
    'additionalProperties': false,
  };
}
