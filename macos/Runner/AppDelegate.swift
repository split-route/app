import Carbon.HIToolbox
import Cocoa
import FlutterMacOS
import LocalAuthentication
import ServiceManagement
import SystemConfiguration
import UserNotifications
import Vision

/// The things only macOS can say or do, over one method channel (no plugins: each one here would be one more thing to build on every
/// platform). Dart sends the menu bar item's menu, asks for launch at login and for notifications; this side tells Dart when a menu
/// item was chosen, when the Mac goes to sleep or wakes, when the network changes, and when the app is asked to quit.
final class NativeBridge: NSObject, UNUserNotificationCenterDelegate {
  static let shared = NativeBridge()
  private var channel: FlutterMethodChannel?
  private var filesChannel: FlutterMethodChannel?
  /// Files the app was asked to open, kept until Dart takes them (it may not run yet).
  private var pendingFiles: [String] = []
  private var linksChannel: FlutterMethodChannel?
  /// The link the app was opened with, kept the same way.
  private var pendingLink: String?
  private var item: NSStatusItem?
  /// What the menu bar item shows while connected: the icon's state, when the connection came up (the clock counts from it), whether
  /// the speeds sit beside the icon, and the last speeds Dart wrote out.
  private var iconState = "off"
  private var tip: String?
  private var since: Date?
  /// When a pause ends.
  private var until: Date?
  private var timeTitle = "{time}"
  private var speedView = false
  private var timeView = false
  private var speedLine = ""
  private var speedUp = ""
  private var speedDown = ""
  /// The menu's live items (ids `stat.time`, `stat.speed`): their titles change in place, so an open menu updates and stays open.
  private var statItems: [String: NSMenuItem] = [:]
  /// The menu Dart asked for while the app is out of sight: set up when it is opened.
  private var hiddenTray: [String: Any]?
  private var clock: Timer?
  private var store: SCDynamicStore?
  private var networkLook: DispatchWorkItem?
  /// The system-wide shortcuts registered now, and the actions they stand for (a hot key's number is its place in the list).
  private var hotkeys: [EventHotKeyRef] = []
  private var hotkeyActions: [String] = []
  private var hotkeyHandler: EventHandlerRef?
  private var signature: String?
  /// Set once Dart has answered a quit request: the next terminate goes through.
  private(set) var quitAllowed = false

  /// Started by the system's hourly look to update the subscriptions: no window, no Dock icon and no menu bar item, until the person
  /// opens the app. Dart ends it when it is done.
  private(set) var background = CommandLine.arguments.contains("--background")

  /// Started by the command line (cli/main.go) to answer it: no window and no Dock icon until one is needed, but the menu bar item.
  private(set) var hidden = CommandLine.arguments.contains("--hidden")

  var attached: Bool { channel != nil }

  func attach(_ messenger: FlutterBinaryMessenger) {
    guard channel == nil else { return }
    let ch = FlutterMethodChannel(name: "splitroute/native", binaryMessenger: messenger)
    ch.setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
    channel = ch
    UNUserNotificationCenter.current().delegate = self
    let files = FlutterMethodChannel(name: "splitroute/files", binaryMessenger: messenger)
    files.setMethodCallHandler { [weak self] call, result in
      guard call.method == "take" else { return result(FlutterMethodNotImplemented) }
      result(self?.pendingFiles ?? [])
      self?.pendingFiles = []
    }
    filesChannel = files
    let links = FlutterMethodChannel(name: "splitroute/links", binaryMessenger: messenger)
    links.setMethodCallHandler { [weak self] call, result in
      guard call.method == "take" else { return result(FlutterMethodNotImplemented) }
      result(self?.pendingLink)
      self?.pendingLink = nil
    }
    linksChannel = links
    let nc = NSWorkspace.shared.notificationCenter
    nc.addObserver(self, selector: #selector(willSleep), name: NSWorkspace.willSleepNotification, object: nil)
    nc.addObserver(self, selector: #selector(didWake), name: NSWorkspace.didWakeNotification, object: nil)
    startNetworkWatch()
  }

  /// The network the Mac reaches the internet by: its kind, its router's hardware address (`key`, which the service matches a rule
  /// against too, read the same way) and an id that is this connection's own. An empty kind when there is none, or when it is another
  /// app's tunnel.
  private static func network() -> [String: String] {
    let global = SCDynamicStoreCopyValue(nil, "State:/Network/Global/IPv4" as CFString) as? [String: Any]
    guard let name = global?["PrimaryInterface"] as? String,
      let interface = (SCNetworkInterfaceCopyAll() as? [SCNetworkInterface])?.first(where: { SCNetworkInterfaceGetBSDName($0) as String? == name })
    else { return ["kind": "", "id": ""] }
    let services = SCDynamicStoreCopyMultiple(nil, nil, ["State:/Network/Service/[^/]+/IPv4"] as CFArray) as? [String: [String: Any]]
    let key = services?.values.first { $0["InterfaceName"] as? String == name && $0["ARPResolvedHardwareAddress"] != nil }?["ARPResolvedHardwareAddress"] as? String ?? ""
    let type = SCNetworkInterfaceGetInterfaceType(interface)
    let kind = type == kSCNetworkInterfaceTypeIEEE80211 ? "wifi" : type == kSCNetworkInterfaceTypeWWAN ? "cellular" : "ethernet"
    return ["kind": kind, "key": key, "id": [name, global?["Router"] as? String ?? "", key].joined(separator: "|")]
  }

  // MARK: Dart -> native

  /// Has the system ask for Touch ID, or the password in its place. A Mac with no Touch ID, or none set up, asks nothing.
  private func confirmOwner(_ reason: String, _ result: @escaping FlutterResult) {
    let context = LAContext()
    var why: NSError?
    if !context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &why) {
      // With the lid closed, or after too many wrong tries, it is there but can't be used: the password is asked for.
      if context.biometryType == .none || why?.code == LAError.biometryNotEnrolled.rawValue { return result(true) }
    }
    context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { ok, error in
      DispatchQueue.main.async {
        let canceled: Set<Int> = [LAError.userCancel.rawValue, LAError.appCancel.rawValue, LAError.systemCancel.rawValue]
        if let e = error as NSError?, !ok, !canceled.contains(e.code) {
          return result(FlutterError(code: "owner", message: e.localizedDescription, details: nil))
        }
        result(ok)
      }
    }
  }

  /// The mark clipboard managers leave alone (nspasteboard.org).
  private func copySecret(_ text: String) {
    let board = NSPasteboard.general
    board.clearContents()
    board.setString(text, forType: .string)
    board.setString("", forType: NSPasteboard.PasteboardType("org.nspasteboard.ConcealedType"))
  }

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
    case "background.set":
      setBackgroundUpdates(call.arguments as? Bool ?? false)
      result(nil)
    case "background.threats":
      setThreatWake(call.arguments as? Bool ?? false)
      result(nil)
    case "background.end":
      result(nil)
      if background {
        quitAllowed = true
        NSApp.terminate(nil)
      }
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
      if let link = args?["link"] as? String { c.userInfo = ["link": link] }
      UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: args?["id"] as? String ?? UUID().uuidString, content: c, trigger: nil)) { _ in
        DispatchQueue.main.async { result(nil) } // the system has it: an app started only for this may end now
      }
    case "notify.cancel":
      if let id = call.arguments as? String {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [id])
      }
      result(nil)
    case "owner.confirm":
      confirmOwner(args?["title"] as? String ?? "", result)
    case "clipboard.secret":
      copySecret(call.arguments as? String ?? "")
      result(nil)
    case "qr.read":
      readQr(path: args?["path"] as? String, result)
    case "qr.screen":
      readScreenQr(result)
    case "hotkeys.set":
      result(setHotkeys((call.arguments as? [[String: Any]]) ?? []))
    case "network.router":
      result(Self.network()["key"])
    case "network.now":
      result(Self.network())
    case "apps.list":
      DispatchQueue.global(qos: .userInitiated).async {
        let apps = Self.installedApps()
        DispatchQueue.main.async { result(apps) }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: Updates with the app closed

  /// A launch agent that looks every hour whether a subscription is due (the time Dart left in the preferences) and only then starts the
  /// app, out of sight. Not while the app runs: it updates by itself then, and a second start would bring its window up. When the app
  /// is gone the agent removes itself.
  private func setBackgroundUpdates(_ on: Bool) {
    guard let id = Bundle.main.bundleIdentifier else { return }
    setAgent("updates", on, when: ["StartInterval": 3600], check: """
      due=$(/usr/bin/defaults read \(id) flutter.subDue 2>/dev/null) || exit 0
      [ "$(/bin/date +%s)" -ge "$((due / 1000))" ] || exit 0
      """)
  }

  /// A launch agent that starts the app, out of sight, when the service has blocked a threat with no app there to tell of it: the service
  /// writes the file then (`threatMark` in the core), and it was written just now, not when the Mac started.
  private func setThreatWake(_ on: Bool) {
    let mark = "/Library/Application Support/splitroute-next/threat"
    setAgent("threats", on, when: ["WatchPaths": [mark]], check: """
      at=$(/usr/bin/stat -f %m "\(mark)" 2>/dev/null) || exit 0
      [ "$(($(/bin/date +%s) - at))" -lt 60 ] || exit 0
      """)
  }

  /// Adds, changes or removes the launch agent [what], which runs [when] and starts the app in the background unless [check] ends first.
  private func setAgent(_ what: String, _ on: Bool, when: [String: Any], check: String) {
    guard let id = Bundle.main.bundleIdentifier, let name = Bundle.main.executableURL?.lastPathComponent else { return }
    let label = "\(id).\(what)"
    let file = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/LaunchAgents/\(label).plist")
    let script = check + "\n" + """
      /usr/bin/pgrep -xq -U "$(/usr/bin/id -u)" \(name) && exit 0
      /usr/bin/open -gj -b \(id) --args --background || /bin/rm -f "$0"
      """
    let agent = when.merging([
      "Label": label,
      "ProgramArguments": ["/bin/sh", "-c", script, file.path],
      "ProcessType": "Background",
      "AssociatedBundleIdentifiers": [id],
    ]) { a, _ in a }
    let have = NSDictionary(contentsOf: file)
    if on ? have == agent as NSDictionary : have == nil { return }
    let domain = "gui/\(getuid())"
    DispatchQueue.global(qos: .utility).async {
      func launchctl(_ args: [String]) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/launchctl")
        p.arguments = args
        p.standardError = FileHandle.nullDevice
        try? p.run()
        p.waitUntilExit()
      }
      if have != nil { launchctl(["bootout", "\(domain)/\(label)"]) }
      do {
        guard on else { return try FileManager.default.removeItem(at: file) }
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try PropertyListSerialization.data(fromPropertyList: agent, format: .xml, options: 0).write(to: file, options: .atomic)
        launchctl(["bootstrap", domain, file.path])
      } catch {
        NSLog("the %@ launch agent: %@", what, error.localizedDescription)
      }
    }
  }

  // MARK: Installed applications

  /// The applications in the usual folders (and their Utilities), each with its name, its bundle's path and a 64-pixel icon as PNG,
  /// sorted by name. A path is what a rule matches: the application and everything inside it (its helpers).
  static func installedApps() -> [[String: Any]] {
    let fm = FileManager.default
    let home = fm.homeDirectoryForCurrentUser.path
    let roots = ["/Applications", "/Applications/Utilities", "/System/Applications", "/System/Applications/Utilities", "\(home)/Applications"]
    var seen = Set<String>()
    var apps: [[String: Any]] = []
    for root in roots {
      for item in (try? fm.contentsOfDirectory(atPath: root)) ?? [] where item.hasSuffix(".app") {
        let path = (root as NSString).appendingPathComponent(item)
        // An app reached by a link (Safari in /Applications) counts once, at its real place.
        let real = (path as NSString).resolvingSymlinksInPath
        guard seen.insert(real).inserted, real != Bundle.main.bundlePath else { continue }
        var name = fm.displayName(atPath: real)
        if name.hasSuffix(".app") { name = String(name.dropLast(4)) }
        var app: [String: Any] = ["id": real, "name": name]
        if let png = pngIcon(NSWorkspace.shared.icon(forFile: real), side: 64) { app["icon"] = FlutterStandardTypedData(bytes: png) }
        apps.append(app)
      }
    }
    return apps.sorted { ($0["name"] as! String).localizedStandardCompare($1["name"] as! String) == .orderedAscending }
  }

  private static func pngIcon(_ image: NSImage, side: Int) -> Data? {
    guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: side, pixelsHigh: side, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                                     isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { return nil }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    image.draw(in: NSRect(x: 0, y: 0, width: side, height: side))
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
  }

  // MARK: System-wide shortcuts

  /// Replaces the shortcuts and returns the actions whose keys the system refused. Carbon's hot keys: the one way that needs no
  /// Accessibility or Input Monitoring permission, and the app is told of these keys only.
  private func setHotkeys(_ keys: [[String: Any]]) -> [String] {
    hotkeys.forEach { UnregisterEventHotKey($0) }
    hotkeys = []
    hotkeyActions = keys.map { $0["id"] as? String ?? "" }
    if hotkeyHandler == nil && !keys.isEmpty {
      var pressed = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
      // Runs on the main thread, in the app's event loop.
      InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
        var id = EventHotKeyID()
        let err = GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
        guard err == noErr else { return err }
        NativeBridge.shared.hotkeyPressed(Int(id.id))
        return noErr
      }, 1, &pressed, nil, &hotkeyHandler)
    }
    var refused: [String] = []
    for (i, k) in keys.enumerated() {
      var ref: EventHotKeyRef?
      let id = EventHotKeyID(signature: 0x5370_526F, id: UInt32(i)) // "SpRo"
      let err = RegisterEventHotKey(
        UInt32(k["key"] as? Int ?? 0), UInt32(k["mods"] as? Int ?? 0), id, GetApplicationEventTarget(), OptionBits(kEventHotKeyExclusive), &ref)
      if err == noErr, let ref { hotkeys.append(ref) } else { refused.append(hotkeyActions[i]) }
    }
    return refused
  }

  private func hotkeyPressed(_ i: Int) {
    if hotkeyActions.indices.contains(i) { channel?.invokeMethod("tray.action", arguments: hotkeyActions[i]) }
  }

  // MARK: QR codes in an image

  /// The text of every QR code in an image: the image file at [path], else the image on the clipboard (a ⌘⌃⇧4 screenshot). nil
  /// when there is no image to read; an empty list when the image holds no code. Vision reads it off the main thread.
  private func readQr(path: String?, _ result: @escaping FlutterResult) {
    let image: NSImage?
    if let path { image = NSImage(contentsOfFile: path) } else { image = Self.clipboardImage() }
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

  /// The clipboard's image. A file copied in Finder comes as its address (and, as an image, only its icon): the file itself is read.
  private static func clipboardImage() -> NSImage? {
    let files = NSPasteboard.general.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL]
    if let file = files?.first { return NSImage(contentsOf: file) }
    return NSImage(pasteboard: .general)
  }

  /// The person selects a part of the screen with the system's own picker (⌘⇧4's), with this app out of the way, and the QR codes in it
  /// are read. nil when they cancelled. The picture is a private temporary file, deleted once it is read.
  private func readScreenQr(_ result: @escaping FlutterResult) {
    // Without the permission the picker takes a picture of the wallpaper alone. Asking shows the system's own prompt, the first time.
    guard CGPreflightScreenCaptureAccess() else {
      CGRequestScreenCaptureAccess()
      return result(FlutterError(code: "denied", message: "no Screen Recording permission", details: nil))
    }
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let file = dir.appendingPathComponent("screen.png")
    let errors = Pipe()
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
    p.arguments = ["-i", "-x", "-t", "png", file.path]
    p.standardError = errors
    let finish: (Any?) -> Void = { [weak self] value in
      try? FileManager.default.removeItem(at: dir)
      self?.showWindow()
      result(value)
    }
    p.terminationHandler = { [weak self] _ in
      let why = String(decoding: errors.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
      DispatchQueue.main.async {
        if FileManager.default.fileExists(atPath: file.path) {
          self?.readQr(path: file.path, finish)
        } else {
          // A cancel (Esc) leaves no file and says nothing.
          finish(why.isEmpty ? nil : FlutterError(code: "failed", message: why, details: nil))
        }
      }
    }
    NSApp.hide(nil)
    do {
      try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
      try p.run()
    } catch {
      finish(FlutterError(code: "failed", message: error.localizedDescription, details: nil))
    }
  }

  // MARK: The menu bar item

  private func setTray(_ m: [String: Any]) {
    if background { return hiddenTray = m }
    if item == nil {
      item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    }
    iconState = m["icon"] as? String ?? "off"
    tip = m["tooltip"] as? String
    let ms = (m["sinceMs"] as? NSNumber)?.int64Value ?? 0
    let wasOn = since != nil
    since = ms > 0 ? Date(timeIntervalSince1970: TimeInterval(ms) / 1000) : nil
    if since == nil || !wasOn { speedLine = ""; speedUp = ""; speedDown = "" } // a new connection starts from nothing
    let end = (m["untilMs"] as? NSNumber)?.int64Value ?? 0
    until = end > 0 ? Date(timeIntervalSince1970: TimeInterval(end) / 1000) : nil
    timeTitle = m["timeTitle"] as? String ?? "{time}"
    speedView = m["speedView"] as? Bool ?? false
    timeView = m["timeView"] as? Bool ?? false
    item?.button?.toolTip = tip
    statItems = [:]
    let menu = item?.menu ?? NSMenu()
    fill(menu, (m["items"] as? [[String: Any]]) ?? [])
    if item?.menu == nil { item?.menu = menu }
    tick()
    statItems["stat.speed"]?.title = speedLine.isEmpty ? "↓ –   ↑ –" : speedLine
    drawButton()
    // The clock runs here, not in Dart, and in the common run loop mode, so it keeps counting while the menu is open.
    clock?.invalidate()
    clock = nil
    if since != nil || until != nil {
      let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in self?.tick() }
      RunLoop.main.add(t, forMode: .common)
      clock = t
    }
  }

  /// The time connected, `HH:MM:SS`, or what is left of a pause, like the app's own (format.dart `uptime`, `countdown`).
  private var clockText: String? {
    if let until {
      let s = max(0, Int(until.timeIntervalSinceNow))
      return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s % 3600 / 60, s % 60) : String(format: "%02d:%02d", s / 60, s % 60)
    }
    guard let since else { return nil }
    let s = max(0, Int(Date().timeIntervalSince(since)))
    return String(format: "%02d:%02d:%02d", s / 3600, s % 3600 / 60, s % 60)
  }

  private func tick() {
    guard let t = clockText else { return }
    let title = timeTitle.replacingOccurrences(of: "{time}", with: t)
    statItems["stat.time"]?.title = title
    if until != nil { item?.button?.toolTip = title }
    if timeView { drawButton() }
  }

  /// The icon alone, or with the time (connected, or left of a pause) and, while connected, the speeds beside it when those views are on.
  private func drawButton() {
    guard let item else { return }
    if (speedView || timeView) && since != nil || timeView && until != nil {
      let img = Self.statusImage(
        state: iconState, tip: tip, time: timeView ? clockText : nil,
        speeds: speedView && since != nil ? (speedUp.isEmpty ? "0↑" : speedUp, speedDown.isEmpty ? "0↓" : speedDown) : nil)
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

  private static let timeFont = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium)
  private static let timeWidth = ceil(("88:88:88" as NSString).size(withAttributes: [.font: timeFont]).width)

  /// The icon, then the time connected on one line, then two lines of speeds, up on top (Shadowrocket's speed view): each only when
  /// given. Drawn at display time in the menu bar's own text color, so it reads on a light or a dark bar. Every part has a fixed
  /// width, so the menu bar does not shift as the numbers change.
  static func statusImage(state: String, tip: String?, time: String?, speeds: (up: String, down: String)?) -> NSImage {
    let icon = menuBarIcon(state: state, tip: tip)
    let gap: CGFloat = 3
    let height = NSStatusBar.system.thickness
    let width = icon.size.width + (time != nil ? gap + timeWidth : 0) + (speeds != nil ? gap + speedWidth : 0) + 2
    let img = NSImage(size: NSSize(width: width, height: height), flipped: false) { _ in
      icon.draw(in: NSRect(x: 0, y: (height - icon.size.height) / 2, width: icon.size.width, height: icon.size.height))
      var x = icon.size.width + gap
      if let time {
        let lineH = ceil(timeFont.ascender - timeFont.descender)
        (time as NSString).draw(
          in: NSRect(x: x, y: (height - lineH) / 2, width: timeWidth, height: lineH),
          withAttributes: [.font: timeFont, .foregroundColor: NSColor.labelColor])
        x += timeWidth + gap
      }
      if let speeds {
        let style = NSMutableParagraphStyle()
        style.alignment = .right
        let attrs: [NSAttributedString.Key: Any] = [.font: speedFont, .foregroundColor: NSColor.labelColor, .paragraphStyle: style]
        let lineH = ceil(speedFont.ascender - speedFont.descender)
        let mid = height / 2
        (speeds.up as NSString).draw(in: NSRect(x: x, y: mid - 1, width: speedWidth, height: lineH), withAttributes: attrs)
        (speeds.down as NSString).draw(in: NSRect(x: x, y: mid - lineH + 1, width: speedWidth, height: lineH), withAttributes: attrs)
      }
      return true
    }
    img.isTemplate = false
    return img
  }

  /// The menu bar icon of the Swift app: the branch symbol and a small dot: green when connected, purple when connected as a proxy,
  /// orange while connecting or when something is wrong (the service not running included), gray when idle, red when the kill switch
  /// blocks the internet. The dot has a gap cut around it so it reads on any menu bar.
  static func menuBarIcon(state: String, tip: String?) -> NSImage {
    let dot: NSColor
    switch state {
    case "on": dot = .systemGreen
    case "proxy": dot = .systemPurple
    case "busy", "problem", "down": dot = .systemOrange
    case "blocked": dot = .systemRed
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

  /// Makes [m] show [items], changing the items it has where it can: a menu that is open shows the change at once, and an open submenu
  /// stays open. (A new menu would be seen only the next time it is opened.)
  private func fill(_ m: NSMenu, _ items: [[String: Any]]) {
    m.autoenablesItems = false
    for (i, d) in items.enumerated() {
      let separator = d["separator"] as? Bool == true, header = d["header"] as? Bool == true
      let title = d["title"] as? String ?? "", sub = d["submenu"] as? [[String: Any]]
      var mi: NSMenuItem! = i < m.numberOfItems ? m.item(at: i) : nil
      if mi == nil || mi.isSeparatorItem != separator || mi.isSectionHeader != header || (mi.submenu != nil) != (sub != nil) {
        if mi != nil { m.removeItem(at: i) }
        mi = separator ? .separator() : header ? .sectionHeader(title: title) : NSMenuItem(title: title, action: nil, keyEquivalent: "")
        if sub != nil { mi.submenu = NSMenu() }
        m.insertItem(mi, at: i)
      }
      if separator { continue }
      if mi.title != title { mi.title = title }
      if header { continue }
      let id = d["id"] as? String ?? "", badge = d["badge"] as? String ?? ""
      if id.hasPrefix("stat.") { statItems[id] = mi }
      mi.representedObject = id
      mi.keyEquivalent = d["key"] as? String ?? ""
      mi.isEnabled = d["enabled"] as? Bool ?? true
      mi.state = (d["checked"] as? Bool ?? false) ? .on : .off
      if (mi.badge?.stringValue ?? "") != badge { mi.badge = badge.isEmpty ? nil : NSMenuItemBadge(string: badge) }
      if let sub, let menu = mi.submenu {
        fill(menu, sub)
      } else {
        mi.target = self
        mi.action = #selector(menuClicked(_:))
      }
    }
    while m.numberOfItems > items.count { m.removeItem(at: items.count) }
  }

  @objc private func menuClicked(_ sender: NSMenuItem) {
    if let id = sender.representedObject as? String { channel?.invokeMethod("tray.action", arguments: id) }
  }

  func showWindow() {
    if background || hidden {
      background = false
      hidden = false
      NSApp.setActivationPolicy(.regular)
      NSApp.unhide(nil)
      if let m = hiddenTray { setTray(m) }
      hiddenTray = nil
    }
    NSApp.activate(ignoringOtherApps: true)
    for w in NSApp.windows where w.canBecomeMain || w.contentViewController is FlutterViewController {
      w.makeKeyAndOrderFront(nil)
      return
    }
  }

  // MARK: Native -> Dart

  func openFiles(_ paths: [String]) {
    pendingFiles += paths
    filesChannel?.invokeMethod("ping", arguments: nil)
    showWindow()
  }

  /// Dart brings the window up when the link needs an answer.
  func openLink(_ link: String) {
    pendingLink = link
    linksChannel?.invokeMethod("ping", arguments: nil)
  }

  /// A click on a notification opens the window (it may be closed: the app lives in the menu bar), and the page it is about.
  func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler done: @escaping () -> Void) {
    let link = response.notification.request.content.userInfo["link"] as? String
    DispatchQueue.main.async {
      self.showWindow()
      if let link { self.openLink(link) }
      done()
    }
  }

  func requestQuit() { channel?.invokeMethod("quit.request", arguments: nil) }

  @objc private func willSleep() { channel?.invokeMethod("power", arguments: "sleep") }
  @objc private func didWake() { channel?.invokeMethod("power", arguments: "wake") }

  /// Tells Dart when the Mac is on another network. The system's record of it, and not NWPathMonitor, which says nothing when one
  /// Wi-Fi replaces another.
  private func startNetworkWatch() {
    guard store == nil else { return }
    var ctx = SCDynamicStoreContext(version: 0, info: Unmanaged.passUnretained(self).toOpaque(), retain: nil, release: nil, copyDescription: nil)
    let changed: SCDynamicStoreCallBack = { _, _, info in
      if let info { Unmanaged<NativeBridge>.fromOpaque(info).takeUnretainedValue().networkMayHaveChanged() }
    }
    guard let s = SCDynamicStoreCreate(nil, "splitroute" as CFString, changed, &ctx) else { return }
    SCDynamicStoreSetNotificationKeys(s, ["State:/Network/Global/IPv4"] as CFArray, ["State:/Network/Service/[^/]+/IPv4"] as CFArray)
    SCDynamicStoreSetDispatchQueue(s, .main)
    store = s
    signature = Self.network()["id"]
  }

  /// The record changes several times while a network comes up: looked at once it has been still for a second.
  private func networkMayHaveChanged() {
    networkLook?.cancel()
    let w = DispatchWorkItem { [weak self] in
      guard let self, let id = Self.network()["id"], id != self.signature else { return }
      self.signature = id
      self.channel?.invokeMethod("network", arguments: id)
    }
    networkLook = w
    DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: w)
  }
}

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationWillFinishLaunching(_ notification: Notification) {
    if NativeBridge.shared.background || NativeBridge.shared.hidden { NSApp.setActivationPolicy(.accessory) }
    super.applicationWillFinishLaunching(notification)
  }

  // The app lives in the menu bar: closing the window does not end it (the quit flow does).
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

  override func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
    guard NativeBridge.shared.attached, !NativeBridge.shared.quitAllowed else { return .terminateNow }
    // The Mac logs out, restarts or shuts down: a question here would hold it up. The connection stays as it is.
    if NSAppleEventManager.shared().currentAppleEvent?.attributeDescriptor(forKeyword: AEKeyword(kAEQuitReason)) != nil { return .terminateNow }
    NativeBridge.shared.requestQuit()
    return .terminateLater
  }

  override func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
    NativeBridge.shared.showWindow()
    return true
  }

  /// Links (Info.plist's URL type), and files opened with the app (its document types): a double click or "Open With" in Finder, or a drop on the Dock icon.
  override func application(_ application: NSApplication, open urls: [URL]) {
    let files = urls.filter(\.isFileURL)
    if !files.isEmpty { NativeBridge.shared.openFiles(files.map(\.path)) }
    if let link = urls.last(where: { $0.scheme?.lowercased() == "splitroute" }) { NativeBridge.shared.openLink(link.absoluteString) }
    let rest = urls.filter { !$0.isFileURL && $0.scheme?.lowercased() != "splitroute" }
    if !rest.isEmpty { super.application(application, open: rest) }
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool { true }
}
