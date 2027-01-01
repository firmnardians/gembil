import AppKit
import SwiftUI
import Testing
@testable import Gembil
@testable import GembilCore

/// Draws the parts of the README pictures to README_DIR. Run through design/screenshots.sh.
@MainActor @Suite(.enabled(if: ProcessInfo.processInfo.environment["README_DIR"] != nil)) struct ReadmePictures {
    /// Looks like the window in front, so switches keep their color.
    private final class ActiveWindow: NSWindow {
        override var isKeyWindow: Bool { true }
        override var isMainWindow: Bool { true }
        @objc var hasKeyAppearance: Bool { true }
        @objc var hasMainAppearance: Bool { true }
    }

    private let folder = URL(filePath: ProcessInfo.processInfo.environment["README_DIR"] ?? "/")

    private func save(_ view: NSView, _ name: String) throws {
        let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: bitmap)
        try bitmap.representation(using: .png, properties: [:])?.write(to: folder.appending(path: "\(name).png"))
    }

    @Test func windows() async throws {
        Mascot.folder = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Resources/Mascot").standardizedFileURL
        let defaults = UserDefaults(suiteName: "gembil-readme")!
        defaults.removePersistentDomain(forName: "gembil-readme")
        let model = AppModel(defaults: defaults)
        model.sampleApps = [("Music", "music.note", NSColor.systemPink), ("Notes", "note.text", .systemYellow), ("Chat", "bubble.left.fill", .systemGreen),
                            ("Weather", "cloud.sun.fill", .systemBlue), ("Backup", "externaldrive.fill", .systemGray), ("Passwords", "key.fill", .systemOrange)]
            .map { name, symbol, color in
                let icon = NSImage(size: NSSize(width: 40, height: 40), flipped: false) { rect in
                    color.setFill()
                    NSBezierPath(roundedRect: rect, xRadius: 10, yRadius: 10).fill()
                    let style = NSImage.SymbolConfiguration(pointSize: 20, weight: .semibold).applying(.init(paletteColors: [.white]))
                    if let image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?.withSymbolConfiguration(style) {
                        image.draw(at: NSPoint(x: rect.midX - image.size.width / 2, y: rect.midY - image.size.height / 2), from: .zero, operation: .sourceOver, fraction: 1)
                    }
                    return true
                }
                return AppChoice(id: name, name: name, icon: icon, isMenuBarStyle: true, isOutsideApplications: false)
            }
        model.displays = []
        var configuration = Configuration(modes: [Mode(name: "Everyday", visibleApps: ["Music", "Chat"])])
        configuration.isCompact = true
        configuration.toggleShortcut = Shortcut(keyCode: 46, modifiers: 6144, label: "⌃⌥M")
        configuration.modes[0].shortcut = Shortcut(keyCode: 18, modifiers: 6144, label: "⌃⌥1")
        for (name, key) in [("Work", "⌃⌥2"), ("Presenting", "⌃⌥3")] {
            let id = configuration.addMode()
            configuration.update(id) { $0.name = name; $0.shortcut = Shortcut(keyCode: 19, modifiers: 6144, label: key) }
        }
        configuration.separators = [Separator(kind: .label, text: "Work"), Separator(kind: .line), Separator(kind: .space, width: 24), Separator(kind: .dot)]
        configuration.color.isOn = true
        configuration.scenery.theme = .winter
        model.configuration = configuration

        for (index, name, appearance) in [(0, "compact", NSAppearance.Name.aqua), (1, "modes", .aqua), (2, "separators", .aqua), (3, "background", .darkAqua)] {
            let tabs = SettingsWindow.tabs(model)
            let window = ActiveWindow(contentViewController: tabs)
            window.styleMask = [.titled, .closable, .miniaturizable]
            window.toolbarStyle = .preference
            window.isReleasedWhenClosed = false
            window.appearance = NSAppearance(named: appearance)
            window.setContentSize(SettingsWindow.size)
            tabs.selectedTabViewItemIndex = index
            window.setFrameOrigin(NSPoint(x: -3000, y: 0))
            window.orderFrontRegardless()
            try await Task.sleep(for: .milliseconds(600))
            window.makeFirstResponder(nil)
            try await Task.sleep(for: .milliseconds(300))
            try save(try #require(window.contentView?.superview), name)
            window.close()
        }
        defaults.removePersistentDomain(forName: "gembil-readme")
    }

    /// The moment when Santa meets the Christmas tree, for the drawn menu bar.
    @Test func scene() throws {
        let picture = try SceneryCamera(.winter, size: CGSize(width: 1200, height: 34)).picture(at: 6.4)
        try NSBitmapImageRep(cgImage: picture).representation(using: .png, properties: [:])?.write(to: folder.appending(path: "scene.png"))
    }

    /// White symbols for the drawn menu bars.
    @Test func symbols() throws {
        for symbol in ["music.note", "bubble.left.fill", "cloud.sun.fill", "externaldrive.fill", "key.fill", "envelope.fill", "bell.fill", "calendar", "paperplane.fill",
                       "bolt.fill", "camera.fill", "doc.on.clipboard", "thermometer.medium", "timer", "wifi", "battery.75percent", "switch.2"] {
            let style = NSImage.SymbolConfiguration(pointSize: 45, weight: .medium).applying(.init(paletteColors: [.white]))
            let image = try #require(NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?.withSymbolConfiguration(style))
            let size = NSSize(width: ceil(image.size.width), height: 64)
            let bitmap = try #require(NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width), pixelsHigh: 64, bitsPerSample: 8, samplesPerPixel: 4,
                                                       hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0))
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
            image.draw(at: NSPoint(x: 0, y: (64 - image.size.height) / 2), from: .zero, operation: .sourceOver, fraction: 1)
            NSGraphicsContext.restoreGraphicsState()
            try bitmap.representation(using: .png, properties: [:])?.write(to: folder.appending(path: "symbol-\(symbol).png"))
        }
    }
}
