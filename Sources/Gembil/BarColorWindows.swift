import AppKit
import GembilCore

/// Puts a color or a scene behind the menu bar, with one window per display that the user did not turn off. It never takes clicks.
@MainActor
final class BarColorWindows {
    private(set) var windows: [NSPanel] = []
    private var color = BarColor()
    private var scenery = Scenery()
    private var plainDisplays: Set<String> = []
    private var hasDarkBar = true
    private var isMoving = false
    /// How far the movie is, so that it goes on from there when the windows have to be made again.
    private var chapter: Scenery.Theme?

    init() {
        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.rebuild() }
        }
        // Both can change while Gembil runs.
        for (center, name) in [(NSWorkspace.shared.notificationCenter, NSWorkspace.accessibilityDisplayOptionsDidChangeNotification), (.default, .NSProcessInfoPowerStateDidChange)] {
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, self.isMoving != self.mayMove else { return }
                    self.rebuild()
                }
            }
        }
    }

    /// Scenes stand still when the user turned movement off or macOS saves power.
    private var mayMove: Bool { scenery.isMoving && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion && !ProcessInfo.processInfo.isLowPowerModeEnabled }

    func update(_ color: BarColor, _ scenery: Scenery, plainDisplays: Set<String>, hasDarkBar: Bool) {
        guard color != self.color || scenery != self.scenery || plainDisplays != self.plainDisplays || hasDarkBar != self.hasDarkBar else { return }
        var faded = self.scenery
        faded.opacity = scenery.opacity
        let isOnlyFaded = color == self.color && scenery == faded && plainDisplays == self.plainDisplays && hasDarkBar == self.hasDarkBar
        if scenery.theme != self.scenery.theme || scenery.isMovie != self.scenery.isMovie || color.isOn != self.color.isOn { chapter = nil }
        (self.color, self.scenery, self.plainDisplays, self.hasDarkBar) = (color, scenery, plainDisplays, hasDarkBar)
        if isOnlyFaded, scenery.theme != nil {
            // Building the scene again would restart its story.
            windows.forEach { $0.alphaValue = scenery.opacity }
        } else {
            rebuild()
        }
    }

    private func rebuild() {
        windows.forEach { $0.orderOut(nil) }
        windows = []
        guard color.isOn else { return }
        isMoving = mayMove
        windows = NSScreen.screens.filter { !plainDisplays.contains($0.displayID) }.compactMap { screen in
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
            if let theme = scenery.theme {
                panel.contentView = SceneryView(chapter ?? theme, isDark: hasDarkBar, isMoving: isMoving, isMovie: scenery.isMovie) { [weak self] in self?.chapter = $0 }
                panel.alphaValue = scenery.opacity
            } else {
                panel.contentView = ColorView(color)
            }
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
