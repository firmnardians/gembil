import AppKit
import Carbon
import Sparkle
import SwiftUI
import Testing
@testable import Gembil
@testable import GembilCore

@MainActor private func makeModel() -> AppModel {
    let defaults = UserDefaults(suiteName: "gembil-tests")!
    defaults.removePersistentDomain(forName: "gembil-tests")
    return AppModel(defaults: defaults)
}

@MainActor @Suite(.serialized) struct AppTests {
    init() {
        Mascot.folder = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Resources/Mascot").standardizedFileURL
    }

    @Test func everyMascotHasItsImages() {
        for mascot in [Mascot.full, .open, .asleep] {
            #expect(mascot.image.representations.count == 1)
            #expect(mascot.menuBarImage.representations.count == 2)
        }
        #expect(Mascot.blink.image.representations.count == 1)
    }

    @Test func menuBarImagesAreCentered() throws {
        for mascot in [Mascot.full, .open, .asleep] {
            for case let image as NSBitmapImageRep in mascot.menuBarImage.representations where image.pixelsWide == 44 {
                let rows = (0..<44).filter { y in (0..<44).contains { x in (image.colorAt(x: x, y: y)?.alphaComponent ?? 0) > 0.5 } }
                #expect(abs(Double(try #require(rows.first) + rows.last! + 1) / 2 - 22) <= 0.5)
            }
        }
    }

    @Test func theMascotShowsWhatTheBarDoes() {
        #expect(Mascot(isCompact: false, isRevealed: false) == .asleep)
        #expect(Mascot(isCompact: true, isRevealed: false) == .full)
        #expect(Mascot(isCompact: true, isRevealed: true) == .open)
    }

    @Test func theBackgroundSkipsDisplaysThatAreOff() {
        // Only screens with a menu bar get a window, and a Mac that runs tests may have none.
        let screens = NSScreen.screens.filter { $0.frame.maxY > $0.visibleFrame.maxY }
        let bar = BarColorWindows()
        var color = BarColor()
        color.isOn = true
        color.opacity = 0.1
        func places(without plain: Set<String>) -> Set<CGFloat> {
            bar.update(color, Scenery(), plainDisplays: plain, hasDarkBar: true)
            return Set(bar.windows.map(\.frame.minX))
        }
        #expect(places(without: []) == Set(screens.map(\.frame.minX)))
        for screen in screens {
            #expect(places(without: [screen.displayID]) == Set(screens.filter { $0 != screen }.map(\.frame.minX)))
        }
        #expect(places(without: Set(screens.map(\.displayID))).isEmpty)
        #expect(places(without: ["a display that is not connected"]).count == screens.count)
        color.isOn = false
        #expect(places(without: []).isEmpty)
    }

    @Test func displaysOfTheSameModelGetANumber() {
        let displays = [Display(id: "1", name: "Studio Display"), Display(id: "2", name: "Built-in"), Display(id: "3", name: "Studio Display")]
        #expect(Display.named(displays).map(\.name) == ["Studio Display (1)", "Built-in", "Studio Display (2)"])
    }

    @Test func activityIsNoticedOnlyWhenWanted() {
        let watch = ActivityWatch()
        watch.screen = { Activity.Screen(isWatched: true) }
        watch.isSoundPlaying = { true }
        var configuration = Configuration()
        func isNoticed(compact: Bool, recording: Bool, sound: Bool, after seconds: Double) -> Bool {
            configuration.isCompact = compact
            configuration.showsAllWhileRecording = recording
            configuration.showsAllWhilePlaying = sound
            watch.update(configuration)
            watch.look(at: Date() + seconds)
            return watch.isGoingOn
        }
        #expect(!isNoticed(compact: false, recording: true, sound: true, after: 15))
        #expect(isNoticed(compact: true, recording: true, sound: false, after: 15))
        watch.dismiss()
        watch.look(at: Date() + 16)
        #expect(!watch.isGoingOn)
        #expect(!isNoticed(compact: true, recording: false, sound: false, after: 15))
        #expect(isNoticed(compact: true, recording: false, sound: true, after: 5))
        #expect(!isNoticed(compact: false, recording: false, sound: true, after: 5))
    }

    @Test func updatesNeedAnAppWithAKey() {
        let updates = Updates()
        updates.start()
        #expect(!updates.isAvailable)
        #expect(!updates.cancelBeforeQuitting())
    }

    @Test func anUpdateWaitsForTheUser() {
        let updates = Updates()
        var answers: [SPUUserUpdateChoice] = []
        updates.showReady { answers.append($0) }
        #expect(updates.phase.isReady && answers.isEmpty)
        updates.install()
        #expect(answers == [.install] && updates.phase == .installing)
        updates.showReady { answers.append($0) }
        // Quitting must not install it.
        #expect(updates.cancelBeforeQuitting() && answers == [.install, .skip])
    }

    @Test func changesAreSaved() {
        let model = makeModel()
        model.configuration.color.isOn = true
        #expect(AppModel(defaults: UserDefaults(suiteName: "gembil-tests")!).configuration == model.configuration)
    }

    /// Every drawing must be readable as SVG, and a still scene must not cost anything.
    @Test(arguments: Scenery.Theme.allCases, [true, false]) func themesAreComplete(theme: Scenery.Theme, isMoving: Bool) {
        func all(_ layer: CALayer) -> [CALayer] { [layer] + (layer.sublayers ?? []).flatMap(all) }
        for (width, isDark) in [(1470.0, true), (5120, false)] {
            let stage = Stage(size: CGSize(width: width, height: 33), isDark: isDark, isMoving: isMoving, backingScale: 1, notch: width / 2 - 92...width / 2 + 92)
            let seconds = theme.build(on: stage)
            #expect((15...90).contains(seconds))
            let layers = all(stage.root)
            #expect(layers.filter { $0.contents != nil }.count > 8)
            #expect(layers.allSatisfy { $0.sublayers != nil || $0 is CAGradientLayer || $0.contents != nil })
            #expect((stage.movements > 0) == isMoving)
            // Menu bar text stays readable on every color, wherever it is.
            let colors = layers.compactMap { ($0 as? CAGradientLayer)?.colors as? [CGColor] }.joined().compactMap(\.components).map { ($0[0], $0[1], $0[2]) }
                + layers.compactMap { $0.contents.map { $0 as! CGImage } }.flatMap(solidColors)
            let levels = colors.map { Tone.brightness($0.0, $0.1, $0.2) }
            #expect(isDark ? levels.max()! <= Tone.brightest : levels.min()! >= Tone.darkest)
            // Nothing that stands still hides behind the camera.
            if !isMoving {
                let hidden = stage.root.sublayers!.filter { $0.frame.width < 60 && abs($0.position.x - stage.width / 2) < 88 }
                #expect(hidden.isEmpty)
            }
        }
    }

    @Test func theMovieEndsWithTheLastTheme() {
        let chapters = Array(sequence(first: Scenery.Theme.winter) { $0.next })
        #expect(chapters == Scenery.Theme.allCases && chapters.last == .nightShift)
    }

    private func solidColors(_ image: CGImage) -> [(Double, Double, Double)] {
        guard let bytes = image.dataProvider?.data as Data? else { return [] }
        return (0..<image.height).flatMap { y in
            (0..<image.width).compactMap { x in
                let at = y * image.bytesPerRow + x * 4
                // Rounding makes the color of nearly clear pixels meaningless.
                guard bytes[at + 3] > 200 else { return nil }
                let alpha = Double(bytes[at + 3])
                return (Double(bytes[at]) / alpha, Double(bytes[at + 1]) / alpha, Double(bytes[at + 2]) / alpha)
            }
        }
    }

    @Test func fightersHaveEveryPose() {
        for fighter in [Fighter.hero, .ninja] { for pose in Fighter.Pose.allCases { #expect(fighter.sprite(pose).image(scale: 2) != nil) } }
    }

    @Test func choosingAModeMakesTheBarCompact() {
        let model = makeModel()
        let id = model.configuration.addMode()
        model.choose(id)
        #expect(model.configuration.isCompact && model.configuration.currentModeID == id)
    }

    @Test func shortcutsNeedAModifier() throws {
        func key(_ code: Int, _ characters: String, _ flags: NSEvent.ModifierFlags) throws -> Shortcut? {
            let event = try #require(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: flags, timestamp: 0, windowNumber: 0,
                                                     context: nil, characters: characters, charactersIgnoringModifiers: characters,
                                                     isARepeat: false, keyCode: UInt16(code)))
            return Shortcut(event)
        }
        #expect(try key(kVK_ANSI_M, "m", []) == nil)
        #expect(try key(kVK_ANSI_M, "m", .shift) == nil)
        #expect(try key(kVK_ANSI_M, "m", [.control, .option])?.label == "⌃⌥M")
        #expect(try key(kVK_ANSI_M, "m", [.control, .option])?.modifiers == UInt32(controlKey | optionKey))
        #expect(try key(kVK_Space, " ", .command)?.label == "⌘Space")
        #expect(try key(kVK_F5, "", [])?.label == "F5")
    }

    @Test func settingsWindowFitsItsPages() async throws {
        let settings = SettingsWindow(model: makeModel())
        settings.show()
        let window = try #require(settings.window)
        let tabs = try #require(window.contentViewController as? NSTabViewController)
        for index in tabs.tabViewItems.indices {
            tabs.selectedTabViewItemIndex = index
            try await Task.sleep(for: .milliseconds(400))
            #expect(window.contentLayoutRect.size == SettingsWindow.size)
            if let folder = ProcessInfo.processInfo.environment["SNAPSHOT_DIR"], let view = window.contentView?.superview,
               let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds) {
                view.cacheDisplay(in: view.bounds, to: bitmap)
                try bitmap.representation(using: .png, properties: [:])?.write(to: URL(filePath: folder).appending(path: "window-\(index).png"))
            }
        }
        window.close()
    }

    @Test func onlyNewUsersAreWelcomed() {
        let defaults = UserDefaults(suiteName: "gembil-tests")!
        let new = makeModel()
        #expect(new.needsWelcome)
        new.configuration.isCompact = true
        // Quitting halfway shows it again, closing it does not.
        #expect(AppModel(defaults: defaults).needsWelcome)
        let welcome = WelcomeWindow(model: new)
        welcome.show()
        #expect(welcome.window?.contentLayoutRect.size == WelcomeWindow.size)
        welcome.window?.close()
        #expect(welcome.window == nil && !AppModel(defaults: defaults).needsWelcome)
        // Somebody who updates from an older version has settings, but nothing about a welcome.
        defaults.removeObject(forKey: "needsWelcome")
        #expect(!AppModel(defaults: defaults).needsWelcome)
    }

    @Test func onlyLaterAppsAreNew() {
        let model = makeModel(), defaults = UserDefaults(suiteName: "gembil-tests")!
        func app(_ id: String) -> NewApp { NewApp(id: id, name: id, path: "/Applications/\(id).app") }
        var running = [app("Old")]
        func make() -> NewApps {
            let new = NewApps(defaults: defaults)
            new.running = { running }
            new.installed = { ["Installed"] }
            new.start()
            return new
        }
        var apps = make(), configuration = model.configuration
        running = [app("Old"), app("Installed"), app("Zoom"), app("Arc")]
        apps.update(configuration, isHiding: true)
        #expect(apps.waiting.map(\.id) == ["Arc", "Zoom"])
        // An open question survives a restart, an answer too.
        apps.accept(app("Arc"))
        apps = make()
        apps.update(configuration, isHiding: true)
        #expect(apps.waiting.map(\.id) == ["Zoom"])
        // Choosing it in any mode is an answer, also when it is taken back later.
        configuration.update(configuration.addMode()) { $0.visibleApps = ["Zoom"] }
        apps.update(configuration, isHiding: true)
        apps.update(model.configuration, isHiding: true)
        #expect(apps.waiting.isEmpty)
        // An app that shows up while every icon is visible is not hidden without a word.
        running.append(app("Seen"))
        apps.update(configuration, isHiding: false)
        apps.update(configuration, isHiding: true)
        #expect(apps.waiting.isEmpty)
    }

    @Test func theQuestionHoldsTheIconsInSight() async throws {
        let model = makeModel()
        model.newApps.running = { [NewApp(id: "a", name: "A", path: "/a"), NewApp(id: "b", name: "B", path: "/b")] }
        model.newApps.update(model.configuration, isHiding: true)
        let window = NSWindow(contentRect: NSRect(x: 200, y: 400, width: 200, height: 60), styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.orderFrontRegardless()
        let view = try #require(window.contentView), question = NewAppPopover(model: model)
        // Clicking elsewhere closes it, and the question stays open.
        question.show(below: view)
        #expect(model.hider.isHeld)
        question.close()
        try await Task.sleep(for: .milliseconds(600))
        #expect(!model.hider.isHeld && model.newApps.waiting.count == 2)
        // Return keeps one app visible after the other, and the last answer closes it.
        question.show(below: view)
        try await Task.sleep(for: .milliseconds(600))
        for left in [1, 0] {
            let popover = try #require(NSApp.windows.first { $0 !== window && $0.isVisible && String(describing: type(of: $0)).contains("Popover") })
            let key = try #require(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: popover.windowNumber, context: nil,
                                                    characters: "\r", charactersIgnoringModifiers: "\r", isARepeat: false, keyCode: UInt16(kVK_Return)))
            #expect(popover.performKeyEquivalent(with: key))
            try await Task.sleep(for: .milliseconds(600))
            #expect(model.newApps.waiting.count == left)
        }
        #expect(model.configuration.currentMode.visibleApps == ["a", "b"] && !model.hider.isHeld)
        window.close()
    }

    /// Return presses the main button: Continue, Hide the Others, Done.
    @Test func theWelcomeLeadsToACompactBar() async throws {
        let model = makeModel()
        let welcome = WelcomeWindow(model: model)
        welcome.show()
        for isCompact in [false, true, true] {
            try await Task.sleep(for: .milliseconds(400))
            let window = try #require(welcome.window)
            let key = try #require(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: window.windowNumber, context: nil,
                                                    characters: "\r", charactersIgnoringModifiers: "\r", isARepeat: false, keyCode: UInt16(kVK_Return)))
            #expect(window.performKeyEquivalent(with: key))
            try await Task.sleep(for: .milliseconds(200))
            #expect(model.configuration.isCompact == isCompact)
        }
        #expect(welcome.window == nil && !model.needsWelcome)
    }

    /// Draws the question about a new app and the dots to SNAPSHOT_DIR, to look at.
    @Test(.enabled(if: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"] != nil)) func newAppSnapshots() async throws {
        let folder = URL(filePath: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"]!)
        let model = makeModel()
        model.newApps.running = { [NewApp(id: "x", name: "Music", path: "/System/Applications/Music.app")] }
        model.newApps.update(model.configuration, isHiding: true)
        for (name, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
            if name == "dark" { model.configuration.addMode() }
            let view = NSHostingView(rootView: VStack(spacing: 0) {
                HStack { ForEach([NSColor.systemBlue, .systemRed], id: \.self) { Image(nsImage: Mascot.full.menuBarImage(dot: $0)) } }
                NewAppQuestion(model: model, newApps: model.newApps, done: {})
            }.background(Color(nsColor: .windowBackgroundColor)))
            let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: -3000, y: 0), size: view.fittingSize), styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.appearance = NSAppearance(named: appearance)
            window.contentView = view
            window.orderFrontRegardless()
            try await Task.sleep(for: .milliseconds(500))
            let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
            view.cacheDisplay(in: view.bounds, to: bitmap)
            try bitmap.representation(using: .png, properties: [:])?.write(to: folder.appending(path: "newapp-\(name).png"))
            window.close()
        }
    }

    /// Draws the welcome window to SNAPSHOT_DIR, to look at.
    @Test(.enabled(if: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"] != nil)) func welcomeSnapshots() async throws {
        let folder = URL(filePath: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"]!)
        let model = makeModel()
        for (name, step, isInApplications, appearance) in [("hello", WelcomePage.Step.hello, true, NSAppearance.Name.aqua), ("outside", .hello, false, .darkAqua), ("icons", .icons, true, .aqua),
                                                           ("icons-dark", .icons, true, .darkAqua), ("extras", .extras, true, .aqua), ("extras-dark", .extras, true, .darkAqua)] {
            if step == .extras {
                model.configuration.isCompact = true
                model.configuration.color.isOn = true
                model.configuration.scenery.theme = .ocean
            }
            let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: -3000, y: 0), size: WelcomeWindow.size), styleMask: [.titled], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.appearance = NSAppearance(named: appearance)
            let view = NSHostingView(rootView: WelcomePage(model: model, hider: model.hider, loginItem: model.loginItem, isInApplications: isInApplications, step: step, close: {})
                .background(Color(nsColor: .windowBackgroundColor)))
            window.contentView = view
            window.orderFrontRegardless()
            try await Task.sleep(for: .milliseconds(700))
            let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
            view.cacheDisplay(in: view.bounds, to: bitmap)
            try bitmap.representation(using: .png, properties: [:])?.write(to: folder.appending(path: "welcome-\(name).png"))
            window.close()
        }
    }

    /// Draws every page to SNAPSHOT_DIR, to look at. Does nothing without it.
    @Test(.enabled(if: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"] != nil)) func snapshots() async throws {
        let folder = URL(filePath: ProcessInfo.processInfo.environment["SNAPSHOT_DIR"]!)
        let model = makeModel()
        model.configuration.update(model.configuration.currentModeID) { $0.visibleApps = ["app.bonbil.mac"] }
        let second = model.configuration.addMode()
        model.configuration.update(second) { $0.name = "Presenting"; $0.shortcut = Shortcut(keyCode: 35, modifiers: 6144, label: "⌃⌥P") }
        model.configuration.toggleShortcut = Shortcut(keyCode: 46, modifiers: 6144, label: "⌃⌥M")
        model.configuration.separators = Separator.Kind.allCases.map { Separator(kind: $0, text: "Work") }
        model.configuration.color.isOn = true
        model.configuration.color.isGradient = true
        if ProcessInfo.processInfo.environment["SNAPSHOT_THEME"] != nil { model.configuration.scenery.theme = .ocean }
        let about = [("About-ready", Updates(phase: .ready(version: "0.5.0"), isAvailable: true)), ("About-failed", Updates(phase: .failed(whileInstalling: false), isAvailable: true))]
        for page in SettingsWindow.pages(model) + about.map({ ($0.0, "", AnyView(AboutPage(updates: $0.1))) }) {
            for appearance in [NSAppearance.Name.aqua, .darkAqua] {
                let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: -3000, y: 0), size: SettingsWindow.size), styleMask: [.titled], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.appearance = NSAppearance(named: appearance)
                let view = NSHostingView(rootView: page.view)
                window.contentView = view
                window.orderFrontRegardless()
                try await Task.sleep(for: .milliseconds(400))
                let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
                view.cacheDisplay(in: view.bounds, to: bitmap)
                let name = "\(page.title)-\(appearance == .aqua ? "light" : "dark").png"
                try bitmap.representation(using: .png, properties: [:])?.write(to: folder.appending(path: name))
                window.close()
            }
        }
    }
}
