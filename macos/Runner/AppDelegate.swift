import Cocoa
import FlutterMacOS
import Network
import ServiceManagement
import UserNotifications
import Vision

/// The things only macOS can say or do, over one method channel (no plugins: each one here would be one more thing to build on every
/// platform). Dart sends the menu bar item's menu, asks for launch at login and for notifications; this side tells Dart when a menu
/// item was chosen, when the Mac goes to sleep or wakes, when the network changes, and when the app is asked to quit.
final class NativeBridge: NSObject {
  static let shared = NativeBridge()
  private var channel: FlutterMethodChannel?
  private var item: NSStatusItem?
  /// What the menu bar item shows while connected: the icon's state, when the connection came up (the clock counts from it), whether
  /// the speeds sit beside the icon, and the last speeds Dart wrote out.
  private var iconState = "off"
  private var tip: String?
  private var since: Date?
  private var timeTitle = "{time}"
  private var speedView = false
  private var speedLine = ""
  private var speedUp = ""
  private var speedDown = ""
  /// The menu's live items (ids `stat.time`, `stat.speed`): their titles change in place, so an open menu updates and stays open.
  private var statItems: [String: NSMenuItem] = [:]
  private var clock: Timer?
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
    case "tray.speed":
      speedLine = args?["line"] as? String ?? ""
      speedUp = args?["up"] as? String ?? ""
      speedDown = args?["down"] as? String ?? ""
      statItems["stat.speed"]?.title = speedLine
      if speedView && since != nil { drawButton() }
      result(nil)
    case "tray.hide":
      clock?.invalidate()
      clock = nil
      if let i = item { NSStatusBar.system.removeStatusItem(i); item = nil }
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
    case "qr.read":
      readQr(path: args?["path"] as? String, result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: QR codes in an image

  /// The text of every QR code in an image: the image file at [path], else the image on the clipboard (a ⌘⌃⇧4 screenshot). nil
  /// when there is no image to read; an empty list when the image holds no code. Vision reads it off the main thread.
  private func readQr(path: String?, _ result: @escaping FlutterResult) {
    let image: NSImage?
    if let path { image = NSImage(contentsOfFile: path) } else { image = NSImage(pasteboard: .general) }
    guard let image, let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return result(nil) }
    DispatchQueue.global(qos: .userInitiated).async {
      let request = VNDetectBarcodesRequest()
      request.symbologies = [.qr]
      var texts: [String] = []
      do {
        try VNImageRequestHandler(cgImage: cg).perform([request])
        texts = (request.results ?? []).compactMap(\.payloadStringValue)
      } catch {
        NSLog("qr: %@", error.localizedDescription)
      }
      DispatchQueue.main.async { result(texts) }
    }
  }

  // MARK: The menu bar item

  private func setTray(_ m: [String: Any]) {
    if item == nil {
      item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    }
    iconState = m["icon"] as? String ?? "off"
    tip = m["tooltip"] as? String
    let ms = (m["sinceMs"] as? NSNumber)?.int64Value ?? 0
    let wasOn = since != nil
    since = ms > 0 ? Date(timeIntervalSince1970: TimeInterval(ms) / 1000) : nil
    if since == nil || !wasOn { speedLine = ""; speedUp = ""; speedDown = "" } // a new connection starts from nothing
    timeTitle = m["timeTitle"] as? String ?? "{time}"
    speedView = m["speedView"] as? Bool ?? false
    item?.button?.toolTip = tip
    statItems = [:]
    item?.menu = buildMenu((m["items"] as? [[String: Any]]) ?? [])
    tick()
    statItems["stat.speed"]?.title = speedLine.isEmpty ? "↓ –   ↑ –" : speedLine
    drawButton()
    // The clock runs here, not in Dart, and in the common run loop mode, so it keeps counting while the menu is open.
    clock?.invalidate()
    clock = nil
    if since != nil {
      let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in self?.tick() }
      RunLoop.main.add(t, forMode: .common)
      clock = t
    }
  }

  /// The time connected, `HH:MM:SS` like the app's own (format.dart `uptime`).
  private func tick() {
    guard let since, let mi = statItems["stat.time"] else { return }
    let s = max(0, Int(Date().timeIntervalSince(since)))
    let t = String(format: "%02d:%02d:%02d", s / 3600, s % 3600 / 60, s % 60)
    mi.title = timeTitle.replacingOccurrences(of: "{time}", with: t)
  }

  /// The icon alone, or with the speeds beside it while connected and the speed view is on.
  private func drawButton() {
    guard let item else { return }
    if speedView && since != nil {
      let img = Self.speedImage(state: iconState, tip: tip, up: speedUp.isEmpty ? "0↑" : speedUp, down: speedDown.isEmpty ? "0↓" : speedDown)
      item.length = img.size.width
      item.button?.image = img
    } else {
      item.length = NSStatusItem.squareLength
      item.button?.image = Self.menuBarIcon(state: iconState, tip: tip)
    }
  }

  private static let speedFont = NSFont.monospacedDigitSystemFont(ofSize: 9, weight: .medium)
  /// The widest speed text, so the item keeps one width and the menu bar does not shift as the numbers change.
  private static let speedWidth = ceil(max(
    ("888.8Mbps↓" as NSString).size(withAttributes: [.font: speedFont]).width,
    ("888.8MB/s↓" as NSString).size(withAttributes: [.font: speedFont]).width))

  /// The icon with two lines of speeds after it, up on top (Shadowrocket's speed view). Drawn at display time in the menu bar's own
  /// text color, so it reads on a light or a dark bar.
  static func speedImage(state: String, tip: String?, up: String, down: String) -> NSImage {
    let icon = menuBarIcon(state: state, tip: tip)
    let gap: CGFloat = 3
    let height = NSStatusBar.system.thickness
    let size = NSSize(width: icon.size.width + gap + speedWidth + 2, height: height)
    let img = NSImage(size: size, flipped: false) { _ in
      icon.draw(in: NSRect(x: 0, y: (height - icon.size.height) / 2, width: icon.size.width, height: icon.size.height))
      let style = NSMutableParagraphStyle()
      style.alignment = .right
      let attrs: [NSAttributedString.Key: Any] = [.font: speedFont, .foregroundColor: NSColor.labelColor, .paragraphStyle: style]
      let lineH = ceil(speedFont.ascender - speedFont.descender)
      let x = icon.size.width + gap
      let mid = height / 2
      (up as NSString).draw(in: NSRect(x: x, y: mid - 1, width: speedWidth, height: lineH), withAttributes: attrs)
      (down as NSString).draw(in: NSRect(x: x, y: mid - lineH + 1, width: speedWidth, height: lineH), withAttributes: attrs)
      return true
    }
    img.isTemplate = false
    return img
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
      if let id = d["id"] as? String, id.hasPrefix("stat.") { statItems[id] = mi }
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
