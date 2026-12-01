import Cocoa
import FlutterMacOS
import os

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    NativeBridge.shared.attach(flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
    roundCorners(of: flutterViewController)
    placeTrafficLights()
  }

  /// The window's corners are the sidebar panel's radius (22) plus its distance from the window's edge (10), so the panel and the
  /// window are concentric. The system's own radius is smaller, so the window is transparent and the content is clipped to this one.
  /// No rounding in full screen.
  static let cornerRadius: CGFloat = 32

  private func roundCorners(of controller: FlutterViewController) {
    isOpaque = false
    backgroundColor = .clear
    hasShadow = true
    controller.backgroundColor = .clear
    func apply(_ radius: CGFloat) {
      controller.view.wantsLayer = true
      controller.view.layer?.cornerRadius = radius
      controller.view.layer?.masksToBounds = radius > 0
      invalidateShadow()
    }
    apply(Self.cornerRadius)
    let nc = NotificationCenter.default
    nc.addObserver(forName: NSWindow.didBecomeKeyNotification, object: self, queue: .main) { [weak self] _ in self?.trafficLights?.active = true }
    nc.addObserver(forName: NSWindow.didResignKeyNotification, object: self, queue: .main) { [weak self] _ in self?.trafficLights?.active = false }
    nc.addObserver(forName: NSWindow.willEnterFullScreenNotification, object: self, queue: .main) { _ in apply(0) }
    nc.addObserver(forName: NSWindow.didExitFullScreenNotification, object: self, queue: .main) { _ in apply(Self.cornerRadius) }
  }

  /// Dragging the window by the top 28 pt and by the sidebar's head (the traffic lights and the logo row) is done here, on the mouse press,
  /// not by Flutter: Flutter's drag area starts the drag only after the pointer has moved, and that often missed. A double click does what
  /// one on a title bar does.
  override func sendEvent(_ event: NSEvent) {
    if event.type == .leftMouseDown, dragLogOn() {
      // For finding a missed zone: defaults write io.github.aliraghebi.splitroute.app dragLog -bool true, then `log stream --predicate 'eventMessage contains "dragzone"'`.
      // `.public`: NSLog's text is shown as <private> in the unified log, which hid these lines the first time.
      let line = "press at \(NSStringFromPoint(event.locationInWindow)) (from top \(Int(frame.height - event.locationInWindow.y))) zone=\(isDragZone(event.locationInWindow)) movable=\(isMovable) clicks=\(event.clickCount) regions=\(Self.dragRegions.values.map { NSStringFromRect($0) })"
      Logger(subsystem: "io.github.aliraghebi.splitroute", category: "dragzone").notice("dragzone \(line, privacy: .public)")
    }
    if event.type == .leftMouseDown, Self.dragEnabled, !styleMask.contains(.fullScreen), isDragZone(event.locationInWindow) {
      // A second press is a double click: what the person chose for a title bar's double click (System Settings > Desktop & Dock),
      // which is zoom unless it says otherwise. A single press starts the drag.
      if event.clickCount >= 2 { titleBarDoubleClick() } else { performDrag(with: event) }
      return
    }
    super.sendEvent(event)
  }

  /// The log switch is read afresh on each press: a `defaults write` made while the app runs is not always seen by `UserDefaults.standard`.
  private func dragLogOn() -> Bool {
    CFPreferencesAppSynchronize(kCFPreferencesCurrentApplication)
    return CFPreferencesGetAppBooleanValue("dragLog" as CFString, kCFPreferencesCurrentApplication, nil)
  }

  private func titleBarDoubleClick() {
    switch UserDefaults.standard.string(forKey: "AppleActionOnDoubleClick") ?? "Maximize" {
    case "Minimize": miniaturize(nil)
    case "None": break
    default: zoom(nil)
    }
  }

  /// Rectangles (from the window's top left, in points) the app says are drag areas: a page's title side, keyed by the area's id.
  static var dragRegions: [Int: NSRect] = [:]

  /// Off while a dialog or a menu is open: a press must reach it (to dismiss it), not start a drag.
  static var dragEnabled = true

  private func isDragZone(_ p: NSPoint) -> Bool {
    // The traffic lights are never a drag zone, whatever is under them.
    if let lights = trafficLights, !lights.isHidden, lights.convert(lights.bounds, to: nil).insetBy(dx: -4, dy: -4).contains(p) { return false }
    let top = frame.height - p.y
    if Self.dragRegions.values.contains(where: { $0.contains(NSPoint(x: p.x, y: top)) }) { return true }
    // The top 28 pt of every page is free of controls (the buttons of a page's header start below it).
    if top < 28 { return true }
    guard frame.width >= 640 else { return false } // a phone-sized window has the bottom bar and no sidebar head
    let side: CGFloat = frame.width < 880 ? 106 : 266 // the icon rail or the full sidebar, with the gutter
    return p.x < side && top < 100 // down to the logo row's bottom; the first page entry starts below
  }

  /// Always movable. The window package turns this off when the title bar is hidden, to keep the system from moving the window for a
  /// drag that starts in the title bar band over the content; but then `performDrag` starts no move either: the log showed AppKit's
  /// "Window move completed without beginning" after each press in a zone. The band holds no control (the traffic lights are AppKit's
  /// own), so the system moving the window from it is fine.
  override var isMovable: Bool {
    get { true }
    set {}
  }

  /// The traffic lights sit inside the floating sidebar panel (inset 10 pt from the window's edges), not on its rim: the title bar's
  /// view is made taller and the buttons are placed in it. AppKit puts them back on a resize, a full screen change and the like, so
  /// this runs again after each layout.
  /// Our own traffic lights, a little bigger than the system's and always round, like Telegram's. The system's are hidden (and put back
  /// in full screen, where the system draws its own bar).
  private var trafficLights: TrafficLightsView?

  func placeTrafficLights() {
    guard let close = standardWindowButton(.closeButton),
          let mini = standardWindowButton(.miniaturizeButton),
          let zoom = standardWindowButton(.zoomButton),
          let titlebar = close.superview?.superview else { return }
    let height: CGFloat = 52
    var f = titlebar.frame
    if f.height != height || f.origin.y != frame.height - height {
      f.size.height = height
      f.origin.y = frame.height - height
      titlebar.frame = f
    }
    // This runs inside AppKit's display cycle (layoutIfNeeded), where marking a view as needing display raises an exception that
    // aborts the app. So nothing is assigned unless it changed: a setter such as isHidden or a didSet that redraws does so even when
    // the value is the same.
    let full = styleMask.contains(.fullScreen)
    for b in [close, mini, zoom] where b.isHidden == full { b.isHidden = !full }
    if trafficLights == nil, let host = close.superview {
      let v = TrafficLightsView(window: self)
      host.addSubview(v)
      trafficLights = v
    }
    guard let lights = trafficLights else { return }
    if lights.isHidden != full { lights.isHidden = full }
    let size = lights.intrinsicContentSize
    let target = NSRect(x: 24, y: (height - size.height) / 2, width: size.width, height: size.height)
    if lights.frame != target { lights.frame = target }
    if lights.active != isKeyWindow { lights.active = isKeyWindow }
  }

  override func layoutIfNeeded() {
    super.layoutIfNeeded()
    placeTrafficLights()
    invalidateShadow()
  }
}

/// The three round buttons: red closes, yellow minimizes, green goes full screen (with Option, zooms). Their symbols show while the
/// pointer is over the group, and they turn gray when the window is not the key window, as the system's do.
final class TrafficLightsView: NSView {
  private let diameter: CGFloat = 15
  private let gap: CGFloat = 9
  private weak var win: NSWindow?
  private var hovering = false { didSet { if hovering != oldValue { needsDisplay = true } } }
  var active = true { didSet { if active != oldValue { needsDisplay = true } } }
  private var pressed: Int? { didSet { if pressed != oldValue { needsDisplay = true } } }

  init(window: NSWindow) {
    win = window
    super.init(frame: .zero)
    addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect], owner: self, userInfo: nil))
  }

  required init?(coder: NSCoder) { fatalError() }

  override var intrinsicContentSize: NSSize { NSSize(width: diameter * 3 + gap * 2, height: diameter) }
  override var mouseDownCanMoveWindow: Bool { false }
  override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

  private func rect(_ i: Int) -> NSRect { NSRect(x: CGFloat(i) * (diameter + gap), y: 0, width: diameter, height: diameter) }

  private func index(at p: NSPoint) -> Int? { (0..<3).first { rect($0).insetBy(dx: -gap / 2, dy: -4).contains(p) } }

  private static func lighten(_ c: NSColor, _ f: CGFloat) -> NSColor { c.blended(withFraction: f, of: .white) ?? c }
  private static func darken(_ c: NSColor, _ f: CGFloat) -> NSColor { c.blended(withFraction: f, of: .black) ?? c }

  override func draw(_ dirtyRect: NSRect) {
    let colors: [NSColor] = [NSColor(srgbRed: 1.0, green: 0.37, blue: 0.34, alpha: 1), NSColor(srgbRed: 1.0, green: 0.74, blue: 0.18, alpha: 1), NSColor(srgbRed: 0.16, green: 0.78, blue: 0.25, alpha: 1)]
    for i in 0..<3 { drawLight(rect(i).insetBy(dx: 0.5, dy: 0.5), base: colors[i], kind: i) }
  }

  /// A glossy, glass-like button: a body that is lighter at the top, a bright cap over its upper half, a light rim inside and a dark
  /// hairline outside, and a soft lift under it. Gray and flat when the window is not in front.
  private func drawLight(_ r: NSRect, base: NSColor, kind: Int) {
    let circle = NSBezierPath(ovalIn: r)
    if !active {
      NSColor(white: 0.5, alpha: 0.30).setFill()
      circle.fill()
      NSColor.black.withAlphaComponent(0.10).setStroke()
      circle.lineWidth = 0.5
      circle.stroke()
      return
    }
    let b = pressed == kind ? Self.darken(base, 0.18) : base
    NSGraphicsContext.saveGraphicsState()
    let lift = NSShadow()
    lift.shadowColor = NSColor.black.withAlphaComponent(0.28)
    lift.shadowBlurRadius = 1.6
    lift.shadowOffset = NSSize(width: 0, height: -0.6)
    lift.set()
    b.setFill()
    circle.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGraphicsContext.saveGraphicsState()
    circle.addClip()
    NSGradient(colors: [Self.lighten(b, 0.30), b, Self.darken(b, 0.14)], atLocations: [0, 0.55, 1], colorSpace: .sRGB)?.draw(in: r, angle: -90)
    let cap = NSRect(x: r.minX + r.width * 0.12, y: r.midY + r.height * 0.02, width: r.width * 0.76, height: r.height * 0.46)
    NSGradient(colors: [NSColor.white.withAlphaComponent(0.62), NSColor.white.withAlphaComponent(0.04)])?.draw(in: NSBezierPath(ovalIn: cap), angle: -90)
    let low = NSRect(x: r.minX + r.width * 0.2, y: r.minY, width: r.width * 0.6, height: r.height * 0.3)
    NSGradient(colors: [NSColor.white.withAlphaComponent(0.0), NSColor.white.withAlphaComponent(0.22)])?.draw(in: NSBezierPath(ovalIn: low), angle: -90)
    NSGraphicsContext.restoreGraphicsState()
    let inner = NSBezierPath(ovalIn: r.insetBy(dx: 0.6, dy: 0.6))
    inner.lineWidth = 0.6
    NSColor.white.withAlphaComponent(0.35).setStroke()
    inner.stroke()
    NSColor.black.withAlphaComponent(0.22).setStroke()
    circle.lineWidth = 0.5
    circle.stroke()
    guard hovering else { return }
    Self.darken(base, 0.62).withAlphaComponent(0.85).setStroke()
    let c = NSPoint(x: r.midX, y: r.midY), k = r.width * 0.2
    let g = NSBezierPath()
    g.lineWidth = 1.35
    g.lineCapStyle = .round
    switch kind {
    case 0:
      g.move(to: NSPoint(x: c.x - k, y: c.y - k)); g.line(to: NSPoint(x: c.x + k, y: c.y + k))
      g.move(to: NSPoint(x: c.x - k, y: c.y + k)); g.line(to: NSPoint(x: c.x + k, y: c.y - k))
    case 1:
      g.move(to: NSPoint(x: c.x - k, y: c.y)); g.line(to: NSPoint(x: c.x + k, y: c.y))
    default:
      g.move(to: NSPoint(x: c.x - k, y: c.y)); g.line(to: NSPoint(x: c.x + k, y: c.y))
      g.move(to: NSPoint(x: c.x, y: c.y - k)); g.line(to: NSPoint(x: c.x, y: c.y + k))
    }
    g.stroke()
  }

  override func mouseEntered(with event: NSEvent) { hovering = true }
  override func mouseExited(with event: NSEvent) { hovering = false }

  override func mouseDown(with event: NSEvent) {
    pressed = index(at: convert(event.locationInWindow, from: nil))
  }

  override func mouseUp(with event: NSEvent) {
    defer { pressed = nil }
    guard let down = pressed, index(at: convert(event.locationInWindow, from: nil)) == down, let w = win else { return }
    switch down {
    case 0: w.performClose(nil)
    case 1: w.miniaturize(nil)
    default: if event.modifierFlags.contains(.option) { w.zoom(nil) } else { w.toggleFullScreen(nil) }
    }
  }
}
