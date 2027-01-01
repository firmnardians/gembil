import AppKit
import Combine
import GembilCore

struct AppChoice: Identifiable {
    let id: String
    let name: String
    let icon: NSImage
    /// Apps without a Dock icon usually live in the menu bar.
    let isMenuBarStyle: Bool
    /// macOS 27 hides these whenever anything is hidden, even when they are allowed.
    let isOutsideApplications: Bool
}

/// Holds the configuration and passes each change to the part that carries it out.
@MainActor
final class AppModel: ObservableObject {
    @Published var configuration: Configuration {
        didSet { if configuration != oldValue { save(); carryOut() } }
    }
    @Published var displays = Display.connected
    @Published private(set) var refusedShortcuts: Set<ShortcutTarget> = []
    /// Whether macOS shows white text in the menu bar. Scenes have a dark and a light version.
    @Published var hasDarkBar = true { didSet { if hasDarkBar != oldValue { carryOut() } } }
    /// Shortcuts are off while a new one is recorded, or the old one would run instead.
    var isRecording = false { didSet { if isRecording != oldValue { registerShortcuts() } } }

    /// True until a new user has seen the welcome window. People who already have settings never see it by themselves.
    var needsWelcome: Bool {
        get { defaults.bool(forKey: "needsWelcome") }
        set { defaults.set(newValue, forKey: "needsWelcome") }
    }
    var showWelcome: () -> Void = {}

    let hider = IconHider()
    let loginItem = LoginItem()
    let updates = Updates()
    let newApps: NewApps
    private let separators = SeparatorItems()
    private let barColor = BarColorWindows()
    private let defaults: UserDefaults
    private var shortcuts: [ShortcutTarget: Shortcut] = [:]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        newApps = NewApps(defaults: defaults)
        let saved = defaults.data(forKey: "configuration")
        configuration = saved.flatMap { try? JSONDecoder().decode(Configuration.self, from: $0) } ?? Configuration()
        if saved == nil { needsWelcome = true }
    }

    /// Kept out of `init`, so tests can use a model without changing the menu bar.
    func start() {
        ShortcutCenter.shared.onPress = { [weak self] target in
            switch target {
            case .toggle: self?.toggle()
            case .mode(let id): self?.choose(id)
            }
        }
        isStarted = true
        save()
        newApps.start()
        displayChanges = NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)
            .sink { [weak self] _ in self?.displays = Display.connected }
        refusals = hider.$isRefused.dropFirst().sink { [weak self] in self?.lookForNewApps(isRefused: $0) }
        carryOut()
    }
    private var isStarted = false
    private var refusals: AnyCancellable?
    private var displayChanges: AnyCancellable?

    private func save() {
        if let data = try? JSONEncoder().encode(configuration) { defaults.set(data, forKey: "configuration") }
    }

    private func carryOut() {
        guard isStarted else { return }
        hider.update(configuration)
        separators.update(configuration.separators)
        barColor.update(configuration.color, configuration.scenery, plainDisplays: configuration.plainDisplays, hasDarkBar: hasDarkBar)
        registerShortcuts()
        lookForNewApps(isRefused: hider.isRefused)
    }

    private func lookForNewApps(isRefused: Bool) {
        newApps.update(configuration, isHiding: configuration.isCompact && !isRefused)
    }

    private func registerShortcuts() {
        guard isStarted else { return }
        var wanted: [ShortcutTarget: Shortcut] = [:]
        if !isRecording {
            wanted[.toggle] = configuration.toggleShortcut
            for mode in configuration.modes { wanted[.mode(mode.id)] = mode.shortcut }
        }
        guard wanted != shortcuts else { return }
        shortcuts = wanted
        let refused = ShortcutCenter.shared.register(wanted)
        if !isRecording { refusedShortcuts = refused }
    }

    // MARK: Actions

    /// Shows or hides the hidden icons. False when there is nothing to show, so the caller can open the settings.
    @discardableResult
    func toggle() -> Bool {
        guard configuration.isCompact, hider.hasHiddenApps else { return false }
        hider.toggleReveal()
        return true
    }

    /// Choosing a mode also makes the menu bar compact, or the choice would change nothing.
    func choose(_ id: UUID) {
        configuration.currentModeID = id
        configuration.isCompact = true
    }

    func shortcut(for target: ShortcutTarget) -> Shortcut? {
        switch target {
        case .toggle: configuration.toggleShortcut
        case .mode(let id): configuration.modes.first { $0.id == id }?.shortcut
        }
    }

    func setShortcut(_ shortcut: Shortcut?, for target: ShortcutTarget) {
        switch target {
        case .toggle: configuration.toggleShortcut = shortcut
        case .mode(let id): configuration.update(id) { $0.shortcut = shortcut }
        }
    }

    /// Listed instead of the running apps, so the README pictures show nobody's own apps.
    var sampleApps: [AppChoice]?

    /// Running apps, plus chosen apps that do not run now. Which of them have an icon is not known without a permission.
    func appChoices(for mode: Mode) -> [AppChoice] {
        if let sampleApps { return sampleApps }
        var choices: [String: AppChoice] = [:]
        for app in NSWorkspace.shared.runningApplications {
            guard let id = app.bundleIdentifier, !id.hasPrefix("com.apple."), id != Bundle.main.bundleIdentifier,
                  app.activationPolicy != .prohibited, let url = app.bundleURL, url.pathExtension == "app",
                  !url.deletingLastPathComponent().path.contains(".app/") else { continue }
            choices[id] = choice(id, url, app.localizedName, isMenuBarStyle: app.activationPolicy == .accessory)
        }
        for id in mode.visibleApps where choices[id] == nil {
            guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) else { continue }
            choices[id] = choice(id, url, nil, isMenuBarStyle: false)
        }
        return choices.values.sorted {
            if $0.isMenuBarStyle != $1.isMenuBarStyle { return $0.isMenuBarStyle }
            return $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    private func choice(_ id: String, _ url: URL, _ name: String?, isMenuBarStyle: Bool) -> AppChoice {
        AppChoice(id: id, name: name ?? url.deletingPathExtension().lastPathComponent, icon: NSWorkspace.shared.icon(forFile: url.path),
                  isMenuBarStyle: isMenuBarStyle, isOutsideApplications: !url.path.hasPrefix("/Applications/"))
    }
}
