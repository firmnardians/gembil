import Foundation
import Testing
@testable import GembilCore

private let running = [
    AppProcess(id: "a", path: "/Applications/A.app"),
    AppProcess(id: "a.helper", path: "/Applications/A.app/Contents/Helper.app"),
    AppProcess(id: "ab", path: "/Applications/A.app2"),
    AppProcess(id: "b", path: "/Applications/B.app"),
]

@Test func helpersFollowTheirApp() {
    #expect(Visibility.shown(running, chosen: ["a"], isRevealed: false) == ["a", "a.helper"])
}

@Test func revealingSwapsTheGroups() {
    #expect(Visibility.shown(running, chosen: ["a"], isRevealed: true) == ["ab", "b"])
    #expect(Visibility.shown(running, chosen: [], isRevealed: false).isEmpty)
    #expect(Visibility.shown(running, chosen: ["a", "ab", "b"], isRevealed: true).isEmpty)
}

@Test func configurationSurvivesSaving() throws {
    var configuration = Configuration()
    configuration.isCompact = true
    let id = configuration.addMode()
    configuration.currentModeID = id
    configuration.update(id) {
        $0.visibleApps = ["a"]
        $0.shortcut = Shortcut(keyCode: 46, modifiers: 6144, label: "⌃⌥M")
    }
    configuration.separators = [Separator(kind: .label, text: "Work")]
    configuration.color.isOn = true
    configuration.scenery.theme = .ocean
    let copy = try JSONDecoder().decode(Configuration.self, from: JSONEncoder().encode(configuration))
    #expect(copy == configuration)
}

@Test func unreadablePartsFallBackAlone() throws {
    let json = #"{"isCompact":true,"revealSeconds":"soon","separators":[{"kind":"star"}],"color":{"isOn":true,"isGradient":false,"start":{"red":1,"green":0,"blue":0},"end":{"red":0,"green":0,"blue":0},"opacity":1},"scenery":{"theme":"jungle"},"currentModeID":"00000000-0000-0000-0000-000000000000"}"#
    let configuration = try JSONDecoder().decode(Configuration.self, from: Data(json.utf8))
    #expect(configuration.isCompact)
    #expect(configuration.revealSeconds == 8)
    #expect(configuration.separators.isEmpty)
    // A theme this version does not know falls back to the color.
    #expect(configuration.color.isOn && configuration.scenery == Scenery())
    #expect(configuration.currentMode.name == "Main")
}

@Test func themesKeepTheirSettingsAfterAnUpdate() throws {
    // Saved by a version without the movie.
    let old = try JSONDecoder().decode(Scenery.self, from: Data(#"{"theme":"fight","isMoving":false,"opacity":0.7}"#.utf8))
    #expect(old.theme == .fight && !old.isMoving && old.opacity == 0.7 && old.isMovie)
}

@Test func thereIsAlwaysACurrentMode() {
    var configuration = Configuration()
    let first = configuration.currentModeID
    configuration.removeMode(first)
    #expect(configuration.modes.count == 1)
    let second = configuration.addMode()
    configuration.currentModeID = second
    configuration.removeMode(second)
    #expect(configuration.currentModeID == first)
}

@Test func aShortcutHasOneOwner() {
    var configuration = Configuration()
    let shortcut = Shortcut(keyCode: 46, modifiers: 6144, label: "⌃⌥M")
    configuration.toggleShortcut = shortcut
    #expect(configuration.owner(of: shortcut, except: .toggle) == nil)
    #expect(configuration.owner(of: shortcut, except: .mode(configuration.currentModeID)) == "Show hidden icons")
    configuration.toggleShortcut = nil
    configuration.update(configuration.currentModeID) { $0.shortcut = shortcut }
    #expect(configuration.owner(of: shortcut, except: .toggle) == "Main")
    #expect(configuration.owner(of: shortcut, except: .mode(configuration.currentModeID)) == nil)
}
