import AppIntents
import FlutterMacOS

/// Runs what a shortcut asks for in Dart, which holds the state (lib/state/commands.dart). The system may have started the app only for
/// this, with no window: the engine is started here then, and Dart says when it is ready.
@MainActor
final class CommandBridge {
  static let shared = CommandBridge()
  private var channel: FlutterMethodChannel?
  private weak var engine: FlutterEngine?
  private var ready = false

  func attach(_ engine: FlutterEngine) {
    self.engine = engine
    let ch = FlutterMethodChannel(name: "splitroute/commands", binaryMessenger: engine.binaryMessenger)
    ch.setMethodCallHandler { [weak self] call, result in
      guard call.method == "ready" else { return result(FlutterMethodNotImplemented) }
      self?.ready = true
      result(nil)
    }
    channel = ch
  }

  func call(_ method: String, _ args: [String: Any] = [:]) async throws -> Any? {
    for i in 0..<150 where !ready {
      // Does nothing when it runs already.
      if i == 10 { _ = engine?.run(withEntrypoint: nil) }
      try await Task.sleep(for: .milliseconds(100))
    }
    guard ready, let channel else { throw CommandError("Split Route is not ready yet. Try again.") }
    return try await withCheckedThrowingContinuation { (c: CheckedContinuation<Any?, Error>) in
      channel.invokeMethod(method, arguments: args) { answer in
        if let e = answer as? FlutterError {
          c.resume(throwing: CommandError(e.message ?? e.code))
        } else if let o = answer as? NSObject, o === FlutterMethodNotImplemented {
          c.resume(throwing: CommandError("Split Route is not ready yet. Try again."))
        } else {
          c.resume(returning: answer)
        }
      }
    }
  }

  /// Dart answers with why it did not work, or with nothing.
  func run(_ action: String, _ args: [String: Any] = [:]) async throws {
    if let why = try await call("run", args.merging(["action": action]) { a, _ in a }) as? String { throw CommandError(why) }
  }

  func list(_ what: String) async throws -> [(id: String, name: String)] {
    let rows = try await call(what) as? [[String: String]] ?? []
    return rows.compactMap { r in r["id"].flatMap { id in r["name"].map { (id, $0) } } }
  }
}

struct CommandError: Error, CustomLocalizedStringResourceConvertible {
  let message: String
  init(_ message: String) { self.message = message }
  var localizedStringResource: LocalizedStringResource { "\(message)" }
}

// MARK: What a shortcut can choose

struct ServerEntity: AppEntity {
  static let typeDisplayRepresentation: TypeDisplayRepresentation = "Server"
  static let defaultQuery = ServerQuery()
  let id: String
  let name: String
  var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(name)") }
}

struct ServerQuery: EntityStringQuery {
  func suggestedEntities() async throws -> [ServerEntity] {
    try await CommandBridge.shared.list("servers").map { ServerEntity(id: $0.id, name: $0.name) }
  }
  func entities(for ids: [String]) async throws -> [ServerEntity] { try await suggestedEntities().filter { ids.contains($0.id) } }
  func entities(matching text: String) async throws -> [ServerEntity] {
    try await suggestedEntities().filter { $0.name.localizedCaseInsensitiveContains(text) }
  }
}

struct ProfileEntity: AppEntity {
  static let typeDisplayRepresentation: TypeDisplayRepresentation = "Routing Profile"
  static let defaultQuery = ProfileQuery()
  let id: String
  let name: String
  var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(name)") }
}

struct ProfileQuery: EntityStringQuery {
  func suggestedEntities() async throws -> [ProfileEntity] {
    try await CommandBridge.shared.list("profiles").map { ProfileEntity(id: $0.id, name: $0.name) }
  }
  func entities(for ids: [String]) async throws -> [ProfileEntity] { try await suggestedEntities().filter { ids.contains($0.id) } }
  func entities(matching text: String) async throws -> [ProfileEntity] {
    try await suggestedEntities().filter { $0.name.localizedCaseInsensitiveContains(text) }
  }
}

// MARK: The actions

struct ConnectIntent: AppIntent {
  static let title: LocalizedStringResource = "Connect"
  static let description = IntentDescription("Connects to the chosen server and waits until the connection is up.")
  func perform() async throws -> some IntentResult {
    try await CommandBridge.shared.run("connect")
    return .result()
  }
}

struct DisconnectIntent: AppIntent {
  static let title: LocalizedStringResource = "Disconnect"
  static let description = IntentDescription("Turns the connection off. A pause ends too, and it stays off.")
  func perform() async throws -> some IntentResult {
    try await CommandBridge.shared.run("disconnect")
    return .result()
  }
}

struct ToggleIntent: AppIntent {
  static let title: LocalizedStringResource = "Connect or Disconnect"
  static let description = IntentDescription("Connects when the connection is off, and disconnects when it is on.")
  func perform() async throws -> some IntentResult {
    try await CommandBridge.shared.run("toggle")
    return .result()
  }
}

struct PauseIntent: AppIntent {
  static let title: LocalizedStringResource = "Pause"
  static let description = IntentDescription("Disconnects, and connects again by itself after some minutes.")
  static var parameterSummary: some ParameterSummary { Summary("Pause for \(\.$minutes) minutes") }

  @Parameter(title: "Minutes", default: 15, inclusiveRange: (1, 1440))
  var minutes: Int

  func perform() async throws -> some IntentResult {
    try await CommandBridge.shared.run("pause", ["minutes": minutes])
    return .result()
  }
}

struct SelectServerIntent: AppIntent {
  static let title: LocalizedStringResource = "Choose Server"
  static let description = IntentDescription("Chooses the server to use. While connected, the connection moves to it.")
  static var parameterSummary: some ParameterSummary { Summary("Use \(\.$server)") }

  @Parameter(title: "Server")
  var server: ServerEntity

  func perform() async throws -> some IntentResult {
    try await CommandBridge.shared.run("servers/use", ["id": server.id])
    return .result()
  }
}

struct SelectProfileIntent: AppIntent {
  static let title: LocalizedStringResource = "Choose Routing Profile"
  static let description = IntentDescription("Chooses the routing profile, which decides what goes through the server.")
  static var parameterSummary: some ParameterSummary { Summary("Use the \(\.$profile) profile") }

  @Parameter(title: "Profile")
  var profile: ProfileEntity

  func perform() async throws -> some IntentResult {
    try await CommandBridge.shared.run("routing/profile", ["id": profile.id])
    return .result()
  }
}

struct UpdateSubscriptionsIntent: AppIntent {
  static let title: LocalizedStringResource = "Update Subscriptions"
  static let description = IntentDescription("Gets the latest servers of every subscription.")
  func perform() async throws -> some IntentResult {
    try await CommandBridge.shared.run("update-subs")
    return .result()
  }
}

struct TestServersIntent: AppIntent {
  static let title: LocalizedStringResource = "Test Servers"
  static let description = IntentDescription("Starts a delay test of every server. The connection has to be on.")
  func perform() async throws -> some IntentResult {
    try await CommandBridge.shared.run("test")
    return .result()
  }
}

struct StatusIntent: AppIntent {
  static let title: LocalizedStringResource = "Get Status"
  static let description = IntentDescription("Whether the connection is on, to use in an If action.")
  func perform() async throws -> some IntentResult & ReturnsValue<Bool> & ProvidesDialog {
    let s = try await CommandBridge.shared.call("status") as? [String: Any] ?? [:]
    return .result(value: s["connected"] as? Bool ?? false, dialog: "\(s["text"] as? String ?? "")")
  }
}

struct SplitRouteShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(intent: ConnectIntent(), phrases: ["Connect \(.applicationName)"], shortTitle: "Connect", systemImageName: "bolt.fill")
    AppShortcut(intent: DisconnectIntent(), phrases: ["Disconnect \(.applicationName)"], shortTitle: "Disconnect", systemImageName: "bolt.slash.fill")
    AppShortcut(intent: ToggleIntent(), phrases: ["Toggle \(.applicationName)"], shortTitle: "Connect or Disconnect", systemImageName: "power")
    AppShortcut(intent: PauseIntent(), phrases: ["Pause \(.applicationName)"], shortTitle: "Pause", systemImageName: "pause.fill")
    AppShortcut(intent: StatusIntent(), phrases: ["Is \(.applicationName) connected"], shortTitle: "Get Status", systemImageName: "info.circle")
  }
}
