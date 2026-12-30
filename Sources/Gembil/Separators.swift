import AppKit
import GembilCore

/// Puts the separators in the menu bar. The user places them with ⌘-drag, and macOS remembers where.
@MainActor
final class SeparatorItems {
    private var items: [UUID: NSStatusItem] = [:]

    func update(_ separators: [Separator]) {
        for (id, item) in items where !separators.contains(where: { $0.id == id }) {
            NSStatusBar.system.removeStatusItem(item)
            items[id] = nil
        }
        for separator in separators {
            let item = items[separator.id] ?? make(separator.id)
            items[separator.id] = item
            item.button?.title = separator.kind != .label ? "" : separator.text.isEmpty ? "…" : separator.text
            item.button?.image = Self.image(for: separator)
            item.length = separator.kind == .label ? NSStatusItem.variableLength : separator.kind == .space ? separator.width : 10
        }
        log("separators in the menu bar: \(items.count)")
    }

    private func make(_ id: UUID) -> NSStatusItem {
        let item = NSStatusBar.system.statusItem(withLength: 10)
        item.autosaveName = "Separator-\(id.uuidString)"
        item.button?.setAccessibilityLabel("Gembil separator")
        return item
    }

    static func image(for separator: Separator) -> NSImage? {
        let size: NSSize
        switch separator.kind {
        case .line: size = NSSize(width: 1, height: 14)
        case .dot: size = NSSize(width: 4, height: 4)
        case .space, .label: return nil
        }
        let image = NSImage(size: size, flipped: false) { rect in
            NSColor.black.withAlphaComponent(0.6).setFill()
            NSBezierPath(roundedRect: rect, xRadius: size.width / 2, yRadius: size.width / 2).fill()
            return true
        }
        image.isTemplate = true
        return image
    }
}
