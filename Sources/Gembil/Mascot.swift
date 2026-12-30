import AppKit
import GembilCore
import SwiftUI

/// The hamster shows what the menu bar does: full cheeks keep the icons, an open mouth shows them.
enum Mascot: String {
    case full, open, asleep, blink

    init(isCompact: Bool, isRevealed: Bool) {
        self = !isCompact ? .asleep : isRevealed ? .open : .full
    }

    /// Tests run outside the app and set their own folder.
    static var folder = Bundle.main.resourceURL?.appending(path: "Mascot")

    var image: NSImage { Self.load(["mascot-\(rawValue).png"], size: 96) }

    var menuBarImage: NSImage { Self.load(["menubar-\(rawValue).png", "menubar-\(rawValue)@2x.png"], size: 22) }

    /// With a dot while a new version waits to be installed.
    var menuBarImageWithDot: NSImage {
        let mascot = menuBarImage
        return NSImage(size: mascot.size, flipped: false) { bounds in
            mascot.draw(in: bounds)
            NSColor.white.setFill()
            NSBezierPath(ovalIn: NSRect(x: 14, y: 14, width: 8, height: 8)).fill()
            NSColor.systemRed.setFill()
            NSBezierPath(ovalIn: NSRect(x: 15, y: 15, width: 6, height: 6)).fill()
            return true
        }
    }

    private static func load(_ files: [String], size: CGFloat) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size))
        for file in files {
            guard let url = folder?.appending(path: file), let data = try? Data(contentsOf: url), let rep = NSBitmapImageRep(data: data) else { continue }
            rep.size = image.size
            image.addRepresentation(rep)
        }
        return image
    }
}

/// The mascot in the settings. It blinks now and then while awake.
struct MascotView: View {
    let mascot: Mascot
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.2)) { context in
            let isBlinking = mascot == .full && !reduceMotion && context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 4) < 0.2
            Image(nsImage: (isBlinking ? .blink : mascot).image)
        }
        .accessibilityHidden(true)
    }
}
