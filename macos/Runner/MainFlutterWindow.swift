import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)
    NativeBridge.shared.attach(flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
    placeTrafficLights()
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
    let gap: CGFloat = 20
    for (i, b) in [close, mini, zoom].enumerated() {
      b.setFrameOrigin(NSPoint(x: 26 + CGFloat(i) * gap, y: (height - b.frame.height) / 2))
    }
  }

  override func layoutIfNeeded() {
    super.layoutIfNeeded()
    placeTrafficLights()
  }
}
