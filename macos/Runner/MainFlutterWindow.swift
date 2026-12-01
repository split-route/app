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
    for kind in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
      if let b = standardWindowButton(kind), b.convert(b.bounds, to: nil).insetBy(dx: -4, dy: -4).contains(p) { return false }
    }
    let top = frame.height - p.y
    if Self.dragRegions.values.contains(where: { $0.contains(NSPoint(x: p.x, y: top)) }) { return true }
    // The top 28 pt of every page is free of controls (the buttons of a page's header start below it).
    if top < 28 { return true }
    guard frame.width >= 640 else { return false } // a phone-sized window has the bottom bar and no sidebar head
    let side: CGFloat = frame.width < 880 ? 86 : 266 // the icon rail or the full sidebar, with the gutter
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
    let gap: CGFloat = 26
    for (i, b) in [close, mini, zoom].enumerated() {
      b.setFrameOrigin(NSPoint(x: 24 + CGFloat(i) * gap, y: (height - b.frame.height) / 2))
    }
  }

  override func layoutIfNeeded() {
    super.layoutIfNeeded()
    placeTrafficLights()
    invalidateShadow()
  }
}
