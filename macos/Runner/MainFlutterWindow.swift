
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

  /// The window's corners are the sidebar panel's radius (22) plus its distance
  /// from the window's edge (10), so the panel and the window are concentric.
  /// The window is transparent and the content is clipped to this radius.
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

    nc.addObserver(
      forName: NSWindow.willEnterFullScreenNotification,
      object: self,
      queue: .main
    ) { _ in
      apply(0)
    }

    nc.addObserver(
      forName: NSWindow.didExitFullScreenNotification,
      object: self,
      queue: .main
    ) { _ in
      apply(Self.cornerRadius)
    }
  }

  /// Dragging the window by the top 28 pt and by the sidebar's head
  /// is handled here, on mouse press, rather than by Flutter.
  ///
  /// A double click follows the macOS title-bar double-click preference.
  override func sendEvent(_ event: NSEvent) {
    if event.type == .leftMouseDown, dragLogOn() {
      let line = """
      press at \(NSStringFromPoint(event.locationInWindow)) \
      (from top \(Int(frame.height - event.locationInWindow.y))) \
      zone=\(isDragZone(event.locationInWindow)) \
      movable=\(isMovable) \
      clicks=\(event.clickCount) \
      regions=\(Self.dragRegions.values.map { NSStringFromRect($0) })
      """

      Logger(
        subsystem: "io.github.aliraghebi.splitroute",
        category: "dragzone"
      ).notice("dragzone \(line, privacy: .public)")
    }

    if event.type == .leftMouseDown,
       Self.dragEnabled,
       !styleMask.contains(.fullScreen),
       isDragZone(event.locationInWindow) {

      if event.clickCount >= 2 {
        titleBarDoubleClick()
      } else {
        performDrag(with: event)
      }

      return
    }

    super.sendEvent(event)
  }

  /// Reads the logging preference afresh on each press.
  private func dragLogOn() -> Bool {
    CFPreferencesAppSynchronize(kCFPreferencesCurrentApplication)

    return CFPreferencesGetAppBooleanValue(
      "dragLog" as CFString,
      kCFPreferencesCurrentApplication,
      nil
    )
  }

  private func titleBarDoubleClick() {
    switch UserDefaults.standard.string(
      forKey: "AppleActionOnDoubleClick"
    ) ?? "Maximize" {
    case "Minimize":
      miniaturize(nil)
    case "None":
      break
    default:
      zoom(nil)
    }
  }

  /// Rectangles (from the window's top-left, in points) that the app
  /// identifies as draggable areas, keyed by area ID.
  static var dragRegions: [Int: NSRect] = [:]

  /// Disabled while a dialog or menu is open.
  static var dragEnabled = true

  private func isDragZone(_ p: NSPoint) -> Bool {
    // Native traffic lights must never be treated as drag areas.
    let buttons: [NSButton?] = [
      standardWindowButton(.closeButton),
      standardWindowButton(.miniaturizeButton),
      standardWindowButton(.zoomButton)
    ]

    if buttons.compactMap({ $0 }).contains(where: { button in
      !button.isHidden &&
      button.convert(button.bounds, to: nil)
        .insetBy(dx: -4, dy: -4)
        .contains(p)
    }) {
      return false
    }

    let top = frame.height - p.y

    if Self.dragRegions.values.contains(
      where: { $0.contains(NSPoint(x: p.x, y: top)) }
    ) {
      return true
    }

    // The top 28 pt of every page is free of controls.
    if top < 28 {
      return true
    }

    guard frame.width >= 640 else {
      return false
    }

    // Icon rail or full sidebar, including the gutter.
    let side: CGFloat = frame.width < 880 ? 106 : 266

    // Down to the logo row's bottom.
    return p.x < side && top < 100
  }

  /// Always movable.
  ///
  /// The window package can turn this off when the title bar is hidden.
  /// However, performDrag then fails to begin moving the window.
  override var isMovable: Bool {
    get { true }
    set {}
  }

  // MARK: - Native Traffic Lights

  /// Uses the original AppKit traffic lights.
  ///
  /// The native controls are repositioned inside the sidebar, rather than
  /// being replaced with custom-drawn controls.
  ///
  /// AppKit remains responsible for their appearance, hover states,
  /// inactive-window appearance, animations, accessibility and behavior.
  ///
  /// AppKit can reposition the controls during window layout, resizing
  /// and fullscreen transitions, so this method is called again after layout.

  func placeTrafficLights() {
    guard
      let close = standardWindowButton(.closeButton),
      let mini = standardWindowButton(.miniaturizeButton),
      let zoom = standardWindowButton(.zoomButton),
      let titlebar = close.superview?.superview,
      let host = close.superview
    else {
      return
    }

    // Keep the title bar tall enough to accommodate the sidebar header.
    let height: CGFloat = 52

    var titlebarFrame = titlebar.frame

    if titlebarFrame.height != height ||
       titlebarFrame.origin.y != frame.height - height {

      titlebarFrame.size.height = height
      titlebarFrame.origin.y = frame.height - height

      titlebar.frame = titlebarFrame
    }

    // Do not hide or replace the original buttons.
    // AppKit handles their native appearance and fullscreen behavior.

    let buttons = [close, mini, zoom]

    // Position the native controls inside the sidebar.
    let spacing: CGFloat = 8
    let startX: CGFloat = 24

    var x = startX

    for button in buttons {
      let buttonSize = button.frame.size

      // Center the native button vertically in the 52 pt header.
      let y = host.bounds.midY - buttonSize.height / 2

      let target = NSPoint(x: x, y: y)

      // Only update when necessary to avoid unnecessary layout work.
      if button.frame.origin != target {
        button.setFrameOrigin(target)
      }

      x += buttonSize.width + spacing
    }
  }

  override func layoutIfNeeded() {
    super.layoutIfNeeded()

    placeTrafficLights()
    invalidateShadow()
  }
}
