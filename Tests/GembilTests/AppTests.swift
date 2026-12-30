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
