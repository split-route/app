import Cocoa
import FlutterMacOS
import Network
import ServiceManagement
import UserNotifications

/// The things only macOS can say or do, over one method channel (no plugins: each one here would be one more thing to build on every
/// platform). Dart sends the menu bar item's menu, asks for launch at login and for notifications; this side tells Dart when a menu
/// item was chosen, when the Mac goes to sleep or wakes, when the network changes, and when the app is asked to quit.
final class NativeBridge: NSObject {
  static let shared = NativeBridge()
  private var channel: FlutterMethodChannel?
  private var item: NSStatusItem?
  private var monitor: NWPathMonitor?
  private var signature: String?
  /// Set once Dart has answered a quit request: the next terminate goes through.
  private(set) var quitAllowed = false

  var attached: Bool { channel != nil }

  func attach(_ messenger: FlutterBinaryMessenger) {
    guard channel == nil else { return }
    let ch = FlutterMethodChannel(name: "splitroute/native", binaryMessenger: messenger)
    ch.setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
    channel = ch
    let nc = NSWorkspace.shared.notificationCenter
    nc.addObserver(self, selector: #selector(willSleep), name: NSWorkspace.willSleepNotification, object: nil)
    nc.addObserver(self, selector: #selector(didWake), name: NSWorkspace.didWakeNotification, object: nil)
    startNetworkWatch()
  }

  // MARK: Dart -> native

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    switch call.method {
    case "tray.set":
      setTray(args ?? [:])
      result(nil)
    case "tray.hide":
      if let i = item { NSStatusBar.system.removeStatusItem(i); item = nil }
      result(nil)
    case "window.dragEnabled":
      MainFlutterWindow.dragEnabled = call.arguments as? Bool ?? true
      result(nil)
    case "window.dragRegion":
      if let a = call.arguments as? [String: Any], let id = a["id"] as? Int {
        if a["remove"] as? Bool == true {
          MainFlutterWindow.dragRegions[id] = nil
        } else if let x = a["x"] as? Double, let y = a["y"] as? Double, let w = a["w"] as? Double, let h = a["h"] as? Double {
          MainFlutterWindow.dragRegions[id] = NSRect(x: x, y: y, width: w, height: h)
        }
      }
      result(nil)
    case "window.show":
      showWindow()
      result(nil)
    case "quit.terminate":
      // The menu's Quit: the same road as ⌘Q (applicationShouldTerminate asks Dart, which may ask the person).
      NSApp.terminate(nil)
      result(nil)
    case "quit.reply":
      let ok = (call.arguments as? Bool) ?? false
      quitAllowed = ok
      NSApp.reply(toApplicationShouldTerminate: ok)
      result(nil)
    case "login.get":
      result(SMAppService.mainApp.status == .enabled)
    case "login.set":
      do {
        if (call.arguments as? Bool) == true { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        result(nil)
      } catch {
        result(error.localizedDescription)
      }
    case "notify.request":
      UNUserNotificationCenter.current().requestAuthorization(options: [.alert]) { _, _ in }
      result(nil)
    case "notify":
      let c = UNMutableNotificationContent()
      c.title = args?["title"] as? String ?? ""
      c.body = args?["body"] as? String ?? ""
      UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString, content: c, trigger: nil))
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: The menu bar item

  private func setTray(_ m: [String: Any]) {
    if item == nil {
      item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    }
    item?.button?.image = Self.menuBarIcon(state: m["icon"] as? String ?? "off", tip: m["tooltip"] as? String)
    item?.button?.toolTip = m["tooltip"] as? String
    item?.menu = buildMenu((m["items"] as? [[String: Any]]) ?? [])
  }

  /// The menu bar icon of the Swift app: the branch symbol and a small dot, green when connected, orange when something is wrong or
  /// connecting, gray when idle, red when the service is not running. The dot has a gap cut around it so it reads on any menu bar.
  static func menuBarIcon(state: String, tip: String?) -> NSImage {
    let dot: NSColor
    switch state {
    case "on": dot = .systemGreen
    case "busy", "problem": dot = .systemOrange
    case "down": dot = .systemRed
    default: dot = .systemGray
    }
    let img = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
      let cfg = NSImage.SymbolConfiguration(pointSize: 13, weight: .medium)
      if let sym = NSImage(systemSymbolName: "arrow.triangle.branch", accessibilityDescription: tip)?.withSymbolConfiguration(cfg) {
        let s = sym.size
        let r = NSRect(x: (16 - s.width) / 2, y: 2 + (16 - s.height) / 2, width: s.width, height: s.height)
        sym.draw(in: r)
        NSColor.labelColor.set()
        r.fill(using: .sourceAtop)
      }
      let dotRect = NSRect(x: 11, y: 0.5, width: 7, height: 7)
      NSGraphicsContext.current?.compositingOperation = .clear
      NSBezierPath(ovalIn: dotRect.insetBy(dx: -1.5, dy: -1.5)).fill()
      NSGraphicsContext.current?.compositingOperation = .sourceOver
      dot.set()
      NSBezierPath(ovalIn: dotRect).fill()
      return true
    }
    img.isTemplate = false
    return img
  }

  private func buildMenu(_ items: [[String: Any]]) -> NSMenu {
    let m = NSMenu()
    m.autoenablesItems = false
    for d in items {
      if d["separator"] as? Bool == true { m.addItem(.separator()); continue }
      if d["header"] as? Bool == true { m.addItem(NSMenuItem.sectionHeader(title: d["title"] as? String ?? "")); continue }
      let mi = NSMenuItem(title: d["title"] as? String ?? "", action: #selector(menuClicked(_:)), keyEquivalent: d["key"] as? String ?? "")
      mi.target = self
      mi.representedObject = d["id"] as? String
      mi.isEnabled = d["enabled"] as? Bool ?? true
      mi.state = (d["checked"] as? Bool ?? false) ? .on : .off
      if let sub = d["submenu"] as? [[String: Any]] {
        mi.submenu = buildMenu(sub)
        mi.action = nil
      }
      m.addItem(mi)
    }
    return m
  }

  @objc private func menuClicked(_ sender: NSMenuItem) {
    if let id = sender.representedObject as? String { channel?.invokeMethod("tray.action", arguments: id) }
  }

  func showWindow() {
    NSApp.activate(ignoringOtherApps: true)
    for w in NSApp.windows where w.canBecomeMain || w.contentViewController is FlutterViewController {
      w.makeKeyAndOrderFront(nil)
      return
    }
  }

  // MARK: Native -> Dart

  func requestQuit() { channel?.invokeMethod("quit.request", arguments: nil) }

  @objc private func willSleep() { channel?.invokeMethod("power", arguments: "sleep") }
  @objc private func didWake() { channel?.invokeMethod("power", arguments: "wake") }

  /// Which interfaces carry traffic, ignoring the engine's own tunnel: a change from one set to another is a new network.
  private func startNetworkWatch() {
    guard monitor == nil else { return }
    let m = NWPathMonitor()
    m.pathUpdateHandler = { [weak self] path in
      let real = path.availableInterfaces.filter { $0.type != .other }.map(\.name).sorted()
      let sig = (path.status == .satisfied ? "up:" : "down:") + real.joined(separator: ",")
      DispatchQueue.main.async {
        guard let self else { return }
        if let old = self.signature, old != sig, path.status == .satisfied { self.channel?.invokeMethod("network", arguments: sig) }
        self.signature = sig
      }
    }
    m.start(queue: DispatchQueue(label: "splitroute.network"))
    monitor = m
  }
}

@main
class AppDelegate: FlutterAppDelegate {
  // The app lives in the menu bar: closing the window does not end it (the quit flow does).
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

  override func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
    guard NativeBridge.shared.attached, !NativeBridge.shared.quitAllowed else { return .terminateNow }
    NativeBridge.shared.requestQuit()
    return .terminateLater
  }

  override func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
    NativeBridge.shared.showWindow()
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool { true }
}
