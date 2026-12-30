import AppKit
import GembilCore
import SwiftUI

struct NewApp: Equatable, Identifiable {
    let id, name, path: String
}

/// Notices apps that were installed later, because a compact menu bar would hide their icons without a word.
@MainActor
final class NewApps: ObservableObject {
    /// Running apps that the user has not decided about, while their icons are hidden.
    @Published private(set) var waiting: [NewApp] = []

    /// Where the apps come from. Tests set their own.
    var running = NewApps.runningApps
    var installed = NewApps.installedApps

    private let defaults: UserDefaults
    private var seen: Set<String> = [] { didSet { if seen != oldValue { defaults.set(seen.sorted(), forKey: "seenApps") } } }
    private var isHiding = false
    private var chosen: Set<String> = []
    private var launches: NSKeyValueObservation?

    init(defaults: UserDefaults) { self.defaults = defaults }

    /// Whatever is installed when Gembil first gets here is not new.
    func start() {
        if let saved = defaults.stringArray(forKey: "seenApps") {
            seen = Set(saved)
        } else {
            seen = installed().union(running().map(\.id))
        }
        launches = NSWorkspace.shared.observe(\.runningApplications) { [weak self] _, _ in
            Task { @MainActor in
                // An app may only say after a moment that it has no Dock icon and no windows.
                try? await Task.sleep(for: .seconds(2))
                self?.refresh()
            }
        }
    }

    /// `isHiding` is false when every icon is visible, also when macOS refuses to hide them.
    func update(_ configuration: Configuration, isHiding: Bool) {
        self.isHiding = isHiding
        chosen = configuration.modes.reduce(into: []) { $0.formUnion($1.visibleApps) }
        refresh()
    }

    func accept(_ app: NewApp) {
        seen.insert(app.id)
        refresh()
    }

    func refresh() {
        let running = running()
        // An icon that the user can see or has chosen needs no notice, now or later.
        seen.formUnion(running.map(\.id).filter { !isHiding || chosen.contains($0) })
        let new = running.filter { !seen.contains($0.id) }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        guard new != waiting else { return }
        waiting = new
        log("new apps with a hidden icon: \(new.map(\.id))")
    }

    // MARK: Apps on this Mac

    /// Apps in the Applications folder. macOS hides icons from anywhere else, whatever the user chooses.
    private static func runningApps() -> [NewApp] {
        NSWorkspace.shared.runningApplications.compactMap { app in
            guard let id = app.bundleIdentifier, !id.hasPrefix("com.apple."), id != Bundle.main.bundleIdentifier, app.activationPolicy != .prohibited,
                  let path = app.bundleURL?.path, path.hasPrefix("/Applications/"), path.hasSuffix(".app"), !path.dropLast(4).contains(".app/") else { return nil }
            return NewApp(id: id, name: app.localizedName ?? id, path: path)
        }
    }

    private static func installedApps() -> Set<String> {
        func apps(in folder: URL, depth: Int) -> [URL] {
            let content = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)) ?? []
            return content.flatMap { $0.pathExtension == "app" ? [$0] : depth > 0 && $0.hasDirectoryPath ? apps(in: $0, depth: depth - 1) : [] }
        }
        return Set(apps(in: URL(filePath: "/Applications"), depth: 2).compactMap { Bundle(url: $0)?.bundleIdentifier })
    }
}

/// Asks about one new app after the other.
struct NewAppQuestion: View {
    @ObservedObject var model: AppModel
    @ObservedObject var newApps: NewApps
    let done: () -> Void

    var body: some View {
        if let app = newApps.waiting.first {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 12) {
                    Image(nsImage: NSWorkspace.shared.icon(forFile: app.path)).resizable().frame(width: 40, height: 40).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(app.name) is new").font(.headline).lineLimit(2)
                        Text(text).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                HStack {
                    Spacer()
                    Button("Keep Hidden") { answer(app, isVisible: false) }
                    Button("Keep Visible") { answer(app, isVisible: true) }.keyboardShortcut(.defaultAction)
                }
            }
            .padding(16)
            .frame(width: 320)
            .id(app.id) // or the buttons would still answer for the app before
        }
    }

    private var text: String {
        let modes = model.configuration.modes.count > 1 ? " Keep Visible applies to the mode \(model.configuration.currentMode.name)." : ""
        return "If it has a menu bar icon, Gembil hides it while the menu bar is compact." + modes
    }

    private func answer(_ app: NewApp, isVisible: Bool) {
        if isVisible { model.configuration.update(model.configuration.currentModeID) { $0.visibleApps.insert(app.id) } }
        newApps.accept(app)
        if newApps.waiting.isEmpty { done() }
    }
}

/// Shows the question below the hamster.
@MainActor
final class NewAppPopover: NSObject, NSPopoverDelegate {
    private let model: AppModel
    private var popover: NSPopover?
    private var clicksElsewhere: Any?

    init(model: AppModel) { self.model = model }

    func show(below button: NSView) {
        guard popover == nil, !model.newApps.waiting.isEmpty else { return }
        let host = NSHostingController(rootView: NewAppQuestion(model: model, newApps: model.newApps) { [weak self] in self?.close() })
        host.sizingOptions = .preferredContentSize
        let new = NSPopover()
        new.contentViewController = host
        new.behavior = .transient
        new.delegate = self
        popover = new
        // The icon in question stays in sight until the user has answered.
        model.hider.isHeld = true
        new.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        // Gembil is not the active app, so clicks in other apps would not close it. Watching clicks needs no permission.
        clicksElsewhere = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in self?.close() }
    }

    func close() { popover?.close() }

    func popoverDidClose(_ notification: Notification) {
        if let clicksElsewhere { NSEvent.removeMonitor(clicksElsewhere) }
        clicksElsewhere = nil
        popover = nil
        model.hider.isHeld = false
    }
}
