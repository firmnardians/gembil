import AppKit
import Combine
import GembilCore
import MenuBarPrivate

/// Hides other apps' icons. Needs no permission: macOS does the hiding, and Gembil only names the apps to keep.
@MainActor
final class IconHider: ObservableObject {
    /// True while the hidden icons are shown for a moment.
    @Published private(set) var isRevealed = false
    /// Set when macOS refused to hide.
    @Published private(set) var isRefused = false

    /// True while all icons show because of a recording or sound.
    @Published private(set) var isPaused = false

    /// Keeps the hidden icons in sight while Gembil asks about one of them.
    var isHeld = false

    private var isCompact = false
    private var chosen: Set<String> = []
    private var revealSeconds = 8.0
    private var assertion: Any?
    private var request = 0
    private var revealTask: Task<Void, Never>?
    private var launches: NSKeyValueObservation?

    let activity = ActivityWatch()
    private var activities: AnyCancellable?

    init() {
        activities = activity.$isGoingOn.dropFirst().sink { [weak self] in self?.pause($0) }
        // The list names running apps, so it is made again when an app starts or quits.
        launches = NSWorkspace.shared.observe(\.runningApplications) { [weak self] _, _ in
            Task { @MainActor in
                guard let self, self.isCompact else { return }
                await self.apply()
            }
        }
    }

    func update(_ configuration: Configuration) {
        revealSeconds = configuration.revealSeconds
        activity.update(configuration)
        let apps = configuration.currentMode.visibleApps
        guard configuration.isCompact != isCompact || apps != chosen else { return }
        isCompact = configuration.isCompact
        chosen = apps
        endReveal()
        Task { await apply() }
    }

    /// False when there is nothing to reveal. macOS never shows apps outside /Applications while Gembil hides, so they do not count.
    var hasHiddenApps: Bool {
        let running = Self.running.filter { $0.path.hasPrefix("/Applications/") }
        return !Visibility.shown(running, chosen: chosen, isRevealed: true).isEmpty
    }

    // MARK: Showing the hidden icons for a moment

    func toggleReveal() {
        guard isCompact else { return }
        // Everything shows already, so a click can only mean that the icons should go.
        if isPaused { return activity.dismiss() }
        if isRevealed {
            endReveal()
        } else {
            let before = openWindows()
            isRevealed = true
            if revealSeconds > 0 { revealTask = Task { await compactWhenIdle(before) } }
        }
        Task { await apply() }
    }

    private func pause(_ isGoingOn: Bool) {
        isPaused = isGoingOn
        log(isGoingOn ? "recording or sound started" : "recording or sound is over")
        endReveal()
        Task { await apply() }
    }

    private func compactWhenIdle(_ before: Set<Int>) async {
        var idleSince = Date()
        while Date().timeIntervalSince(idleSince) < revealSeconds {
            try? await Task.sleep(for: .milliseconds(250))
            if Task.isCancelled { return }
            // Hiding an icon while its menu is open would close the menu, so wait until the user is done.
            if isHeld || isPointerInMenuBar || !openWindows().isSubset(of: before) { idleSince = Date() }
        }
        isRevealed = false
        await apply()
    }

    private func endReveal() {
        revealTask?.cancel()
        revealTask = nil
        isRevealed = false
    }

    private var isPointerInMenuBar: Bool {
        let pointer = NSEvent.mouseLocation
        return NSScreen.screens.contains { NSMouseInRect(pointer, $0.frame, false) && pointer.y >= $0.visibleFrame.maxY }
    }

    /// Menus, popovers and panels that hidden apps show right now. Window numbers and owners need no permission.
    private func openWindows() -> Set<Int> {
        let hidden = Visibility.shown(Self.running, chosen: chosen, isRevealed: true)
        let pids = Set(NSWorkspace.shared.runningApplications.filter { hidden.contains($0.bundleIdentifier ?? "") }.map(\.processIdentifier))
        let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
        return Set(windows.compactMap { window in
            guard let pid = window[kCGWindowOwnerPID as String] as? pid_t, pids.contains(pid),
                  let layer = window[kCGWindowLayer as String] as? Int, layer > 0 else { return nil }
            return window[kCGWindowNumber as String] as? Int
        })
    }

    // MARK: Asking macOS

    /// Running apps that are not part of macOS.
    private static var running: [AppProcess] {
        NSWorkspace.shared.runningApplications.compactMap { app in
            guard let id = app.bundleIdentifier, !id.hasPrefix("com.apple."), id != Bundle.main.bundleIdentifier else { return nil }
            return AppProcess(id: id, path: app.bundleURL?.path ?? "")
        }
    }

    private func apply() async {
        request += 1
        let current = request
        guard isCompact, !isPaused else { return release() }
        let shown = Visibility.shown(Self.running, chosen: chosen, isRevealed: isRevealed)
        let system = NSWorkspace.shared.runningApplications.compactMap(\.bundleIdentifier).filter { $0.hasPrefix("com.apple.") }
        let allowed = shown.union(system).union([Bundle.main.bundleIdentifier ?? ""])
        let (new, error): (Any?, Error?) = await withCheckedContinuation { continuation in
            // System items are numbered; macOS ignores the numbers it does not know.
            MBPActivate((0..<64).map { NSNumber(value: $0) }, Array(allowed)) { continuation.resume(returning: ($0, $1)) }
        }
        guard current == request else {
            if let new { MBPInvalidate(new) }
            return
        }
        isRefused = new == nil
        guard let new else {
            log("macOS refused to hide: \(error.map { String(describing: $0) } ?? "unknown error")")
            endReveal()
            return release()
        }
        let old = assertion
        assertion = new
        if let old { MBPInvalidate(old) }
        log("\(isRevealed ? "revealed" : "compact"), showing \(shown.sorted())")
    }

    private func release() {
        if let assertion { MBPInvalidate(assertion) }
        assertion = nil
        log("showing everything")
    }
}
