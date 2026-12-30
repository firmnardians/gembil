import AppKit
import Combine
import MenuBarPrivate

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = AppModel()
    private lazy var settings = SettingsWindow(model: model)
    private var statusItem: NSStatusItem?
    private var changes: AnyCancellable?
    private var barAppearance: NSKeyValueObservation?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.autosaveName = "Gembil"
        item.button?.target = self
        item.button?.action = #selector(clicked)
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        statusItem = item
        changes = model.$configuration.map(\.isCompact).combineLatest(model.hider.$isRevealed, model.hider.$isRefused)
            .map { isCompact, isRevealed, isRefused in Mascot(isCompact: isCompact && !isRefused, isRevealed: isRevealed) }
            .removeDuplicates()
            .combineLatest(model.updates.$phase.map(\.isReady).removeDuplicates())
            .sink { [weak item] mascot, hasUpdate in
                item?.button?.image = hasUpdate ? mascot.menuBarImageWithDot : mascot.menuBarImage
                let state = mascot == .open ? "Gembil, hidden icons are showing" : mascot == .full ? "Gembil, the menu bar is compact" : "Gembil, all icons are showing"
                item?.button?.setAccessibilityLabel(hasUpdate ? state + ", a new version is ready to install" : state)
            }
        // macOS gives the button a dark appearance when the menu bar text is white.
        barAppearance = item.button?.observe(\.effectiveAppearance, options: [.initial, .new]) { [weak self] button, _ in
            MainActor.assumeIsolated {
                let isDark = button.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                guard let model = self?.model, model.hasDarkBar != isDark else { return }
                log("menu bar text is now \(isDark ? "white" : "black")")
                model.hasDarkBar = isDark
            }
        }
        log("started, private API available=\(MBPIsAvailable()), path=\(Bundle.main.bundlePath)")
        model.start()
        model.updates.start()
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard model.updates.cancelBeforeQuitting() else { return .terminateNow }
        // A timer in every run loop mode, because AppKit waits for the reply in a mode of its own.
        let timer = Timer(timeInterval: 0.5, repeats: false) { _ in
            MainActor.assumeIsolated { NSApp.reply(toApplicationShouldTerminate: true) }
        }
        RunLoop.main.add(timer, forMode: .common)
        RunLoop.main.add(timer, forMode: .modalPanel)
        return .terminateLater
    }

    /// Opening Gembil again from Finder or Spotlight shows the settings, in case its icon does not fit.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        settings.show()
        return false
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            showMenu()
        } else if !model.toggle() {
            settings.show()
        }
    }

    private func showMenu() {
        let menu = NSMenu()
        if case .ready(let version) = model.updates.phase {
            menu.addItem(withTitle: "Install Gembil \(version)", action: #selector(installUpdate), keyEquivalent: "")
            menu.addItem(.separator())
        }
        let compact = menu.addItem(withTitle: "Compact Menu Bar", action: #selector(switchCompact), keyEquivalent: "")
        compact.state = model.configuration.isCompact ? .on : .off
        menu.addItem(.sectionHeader(title: "Modes"))
        for mode in model.configuration.modes {
            let item = menu.addItem(withTitle: mode.name, action: #selector(chooseMode), keyEquivalent: "")
            item.representedObject = mode.id
            item.state = model.configuration.isCompact && mode.id == model.configuration.currentModeID ? .on : .off
            if let shortcut = mode.shortcut { item.badge = NSMenuItemBadge(string: shortcut.label) }
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: "Settings…", action: #selector(showSettings), keyEquivalent: "")
        if model.updates.isAvailable { menu.addItem(withTitle: "Check for Updates…", action: #selector(checkForUpdates), keyEquivalent: "") }
        menu.addItem(withTitle: "Quit Gembil", action: #selector(quit), keyEquivalent: "")
        menu.items.forEach { $0.target = self }
        // Set only for this click, because a menu that stays would also take the left click.
        statusItem?.menu = menu
        statusItem?.button?.performClick(nil)
        statusItem?.menu = nil
    }

    @objc private func switchCompact() { model.configuration.isCompact.toggle() }
    @objc private func showSettings() { settings.show() }
    @objc private func installUpdate() { model.updates.install() }
    @objc private func checkForUpdates() {
        settings.show(page: "About")
        model.updates.check()
    }
    @objc private func quit() { NSApp.terminate(nil) }
    @objc private func chooseMode(_ item: NSMenuItem) {
        if let id = item.representedObject as? UUID { model.choose(id) }
    }
}
