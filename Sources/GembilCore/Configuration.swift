import Foundation

/// Everything the user can set, saved as one value.
public struct Configuration: Codable, Equatable {
    /// False shows every icon.
    public var isCompact = false
    public var modes: [Mode]
    public var currentModeID: UUID
    /// Shows or hides the hidden icons.
    public var toggleShortcut: Shortcut?
    /// How long the hidden icons stay. Zero keeps them until the next click.
    public var revealSeconds = 8.0
    /// macOS hides its own recording and music controls while any icon is hidden, so all icons show during these.
    public var showsAllWhileRecording = true
    public var showsAllWhilePlaying = true
    public var separators: [Separator] = []
    public var color = BarColor()
    public var scenery = Scenery()
    /// Displays without a color or scene. New displays get one.
    public var plainDisplays: Set<String> = []

    public init(modes: [Mode] = [Mode(name: "Main")]) {
        self.modes = modes
        currentModeID = modes[0].id
    }

    /// A missing or unreadable part falls back to its default, so an update never loses the rest.
    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        func read<T: Decodable>(_ key: CodingKeys, _ fallback: T) -> T { (try? values.decodeIfPresent(T.self, forKey: key)) ?? fallback }
        let saved: [Mode] = read(.modes, [])
        self.init(modes: saved.isEmpty ? [Mode(name: "Main")] : saved)
        isCompact = read(.isCompact, isCompact)
        let current = read(.currentModeID, currentModeID)
        if modes.contains(where: { $0.id == current }) { currentModeID = current }
        toggleShortcut = try? values.decodeIfPresent(Shortcut.self, forKey: .toggleShortcut)
        revealSeconds = read(.revealSeconds, revealSeconds)
        showsAllWhileRecording = read(.showsAllWhileRecording, showsAllWhileRecording)
        showsAllWhilePlaying = read(.showsAllWhilePlaying, showsAllWhilePlaying)
        separators = read(.separators, separators)
        color = read(.color, color)
        scenery = read(.scenery, scenery)
        plainDisplays = read(.plainDisplays, plainDisplays)
    }

    public var currentMode: Mode { modes.first { $0.id == currentModeID } ?? modes[0] }

    public mutating func update(_ id: UUID, _ change: (inout Mode) -> Void) {
        guard let index = modes.firstIndex(where: { $0.id == id }) else { return }
        change(&modes[index])
    }

    /// Adds a mode that starts as a copy of the current one.
    @discardableResult
    public mutating func addMode() -> UUID {
        let mode = Mode(name: "Mode \(modes.count + 1)", visibleApps: currentMode.visibleApps)
        modes.append(mode)
        return mode.id
    }

    /// The last mode stays, because there is always a current one.
    public mutating func removeMode(_ id: UUID) {
        guard modes.count > 1 else { return }
        modes.removeAll { $0.id == id }
        if currentModeID == id { currentModeID = modes[0].id }
    }

    /// What already uses this shortcut, apart from `target`.
    public func owner(of shortcut: Shortcut, except target: ShortcutTarget) -> String? {
        if target != .toggle, let toggleShortcut, toggleShortcut.isSameKeys(as: shortcut) { return "Show hidden icons" }
        return modes.first { target != .mode($0.id) && $0.shortcut?.isSameKeys(as: shortcut) == true }?.name
    }
}

/// A named choice of icons that stay visible.
public struct Mode: Codable, Equatable, Identifiable {
    public var id = UUID()
    public var name: String
    public var visibleApps: Set<String> = []
    public var shortcut: Shortcut?

    public init(name: String, visibleApps: Set<String> = []) {
        self.name = name
        self.visibleApps = visibleApps
    }
}

public enum ShortcutTarget: Hashable {
    case toggle
    case mode(UUID)
}

/// A key with the modifier numbers that macOS's shortcut registration uses.
public struct Shortcut: Codable, Equatable {
    public let keyCode: UInt32
    public let modifiers: UInt32
    /// How it reads on the keyboard when it was recorded, such as "⌃⌥M".
    public let label: String

    public init(keyCode: UInt32, modifiers: UInt32, label: String) {
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.label = label
    }

    public func isSameKeys(as other: Shortcut) -> Bool { keyCode == other.keyCode && modifiers == other.modifiers }
}

/// An item of Gembil itself, used to group other icons.
public struct Separator: Codable, Equatable, Identifiable {
    public enum Kind: String, Codable, CaseIterable { case line, dot, space, label }
    public var id = UUID()
    public var kind: Kind
    public var text: String
    public var width: Double

    public init(kind: Kind, text: String = "", width: Double = 16) {
        self.kind = kind
        self.text = text
        self.width = width
    }
}

/// The color behind the menu bar icons.
public struct BarColor: Codable, Equatable {
    public struct RGB: Codable, Equatable {
        public var red, green, blue: Double
        public init(_ red: Double, _ green: Double, _ blue: Double) {
            self.red = red
            self.green = green
            self.blue = blue
        }
    }
    public var isOn = false
    public var isGradient = false
    public var start = RGB(0.31, 0.27, 0.90)
    public var end = RGB(0.02, 0.71, 0.83)
    public var opacity = 0.6
    public init() {}
}

/// A drawn scene behind the menu bar icons, used instead of a color.
public struct Scenery: Codable, Equatable {
    /// In the order of the story.
    public enum Theme: String, Codable, CaseIterable, Sendable { case winter, ocean, forest, fight, space, nightShift }
    /// Nil uses the color.
    public var theme: Theme?
    public var isMoving = true
    /// Goes on with the next theme when the story of one is over, up to the last one.
    public var isMovie = true
    public var opacity = 1.0
    public init() {}

    /// Values that are missing or unknown fall back alone, so an older or newer version keeps the rest.
    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        theme = try? values.decodeIfPresent(Theme.self, forKey: .theme)
        isMoving = (try? values.decode(Bool.self, forKey: .isMoving)) ?? isMoving
        isMovie = (try? values.decode(Bool.self, forKey: .isMovie)) ?? isMovie
        opacity = (try? values.decode(Double.self, forKey: .opacity)) ?? opacity
    }
}
