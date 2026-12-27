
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
        CommandBridge.shared.attach(flutterViewController.engine)
        // The engine starts when its window shows, which it does not here.
        if NativeBridge.shared.background || NativeBridge.shared.hidden { flutterViewController.engine.run(withEntrypoint: nil) }

        super.awakeFromNib()

        roundCorners(of: flutterViewController)
        placeTrafficLights()
    }

    // MARK: - Window Appearance

    /// Sidebar radius (22) + distance from window edge (10).
    /// No rounding in fullscreen.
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

    // MARK: - Native Traffic Lights

    /// AppKit-native traffic light positioning.
    ///
    /// Only changes button positions.
    /// Their dimensions, appearance, animations, accessibility
    /// and behavior remain entirely controlled by AppKit.

    private let trafficLightLeadingInset: CGFloat = 22
    private let trafficLightTopInset: CGFloat = 22
    private let trafficLightSpacing: CGFloat = 10

    func placeTrafficLights() {
        guard
            let close = standardWindowButton(.closeButton),
            let mini = standardWindowButton(.miniaturizeButton),
            let zoom = standardWindowButton(.zoomButton),
            let host = close.superview
        else {
            return
        }

        let buttons = [close, mini, zoom]

        // Hit testing is clipped to the superview's bounds. The stock titlebar
        // container is only ~28pt tall, so buttons moved below it lose clicks
        // on the part outside. Grow the container to cover them.
        if let container = host.superview, let frameView = container.superview {
            let height = trafficLightTopInset + close.frame.height + 8
            let frame = NSRect(
                x: container.frame.minX,
                y: frameView.bounds.maxY - height,
                width: container.frame.width,
                height: height
            )
            if container.frame != frame { container.frame = frame }
            if host.frame != container.bounds { host.frame = container.bounds }
        }

        var x = trafficLightLeadingInset

        for button in buttons {
            let size = button.frame.size

            let target = NSPoint(
                x: x,
                y: host.bounds.maxY - trafficLightTopInset - size.height
            )

            // Preserve original AppKit dimensions and appearance.
            if button.frame.origin != target {
                button.setFrameOrigin(target)
            }

            x += size.width + trafficLightSpacing
        }
    }

    override func layoutIfNeeded() {
        super.layoutIfNeeded()

        placeTrafficLights()
        invalidateShadow()
    }
}
