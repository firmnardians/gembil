import AppKit
import GembilCore

/// Colours the menu bar with one window per display, right behind the bar. It never takes clicks.
@MainActor
final class BarColorWindows {
    private var windows: [NSPanel] = []
    private var color = BarColor()

    init() {
        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.rebuild() }
        }
    }

    func update(_ new: BarColor) {
        guard new != color else { return }
        color = new
        rebuild()
    }

    private func rebuild() {
        windows.forEach { $0.orderOut(nil) }
        windows = []
        guard color.isOn else { return }
        windows = NSScreen.screens.compactMap { screen in
            let height = screen.frame.maxY - screen.visibleFrame.maxY
            guard height > 0 else { return nil } // the menu bar hides itself on this display
            let frame = NSRect(x: screen.frame.minX, y: screen.frame.maxY - height, width: screen.frame.width, height: height)
            let panel = BarPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            panel.level = NSWindow.Level(Int(CGWindowLevelForKey(.mainMenuWindow)) - 1)
            panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
            panel.ignoresMouseEvents = true
            panel.hidesOnDeactivate = false
            panel.isOpaque = false
            panel.hasShadow = false
            panel.backgroundColor = .clear
            panel.contentView = ColorView(color)
            panel.orderFrontRegardless()
            return panel
        }
    }

    /// AppKit would otherwise move the window below the menu bar.
    private final class BarPanel: NSPanel {
        override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }
    }

    private final class ColorView: NSView {
        init(_ color: BarColor) {
            super.init(frame: .zero)
            let layer = CAGradientLayer()
            layer.startPoint = CGPoint(x: 0, y: 0.5)
            layer.endPoint = CGPoint(x: 1, y: 0.5)
            layer.colors = [color.start, color.isGradient ? color.end : color.start].map { $0.nsColor.cgColor }
            layer.opacity = Float(color.opacity)
            self.layer = layer
            wantsLayer = true
        }
        required init?(coder: NSCoder) { nil }
    }
}

extension BarColor.RGB {
    var nsColor: NSColor { NSColor(srgbRed: red, green: green, blue: blue, alpha: 1) }

    init(_ color: NSColor) {
        let color = color.usingColorSpace(.sRGB) ?? .black
        self.init(color.redComponent, color.greenComponent, color.blueComponent)
    }
}
