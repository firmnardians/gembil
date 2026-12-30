import AppKit
import Carbon
import GembilCore

/// Registers shortcuts that work in every app. This macOS feature needs no permission.
@MainActor
final class ShortcutCenter {
    static let shared = ShortcutCenter()
    var onPress: (ShortcutTarget) -> Void = { _ in }
    private var registered: [UInt32: (reference: EventHotKeyRef, target: ShortcutTarget)] = [:]
    private var nextID: UInt32 = 1
    private var isListening = false

    /// Replaces all shortcuts. Returns those that macOS did not accept.
    func register(_ shortcuts: [ShortcutTarget: Shortcut]) -> Set<ShortcutTarget> {
        listen()
        registered.values.forEach { UnregisterEventHotKey($0.reference) }
        registered = [:]
        var refused: Set<ShortcutTarget> = []
        for (target, shortcut) in shortcuts {
            var reference: EventHotKeyRef?
            let id = EventHotKeyID(signature: 0x474D424C, id: nextID) // "GMBL"
            let status = RegisterEventHotKey(shortcut.keyCode, shortcut.modifiers, id, GetApplicationEventTarget(), 0, &reference)
            if status == noErr, let reference { registered[nextID] = (reference, target) } else { refused.insert(target) }
            nextID += 1
        }
        log("shortcuts registered=\(registered.count), refused=\(refused.count)")
        return refused
    }

    private func listen() {
        guard !isListening else { return }
        isListening = true
        var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
            var id = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil,
                              MemoryLayout<EventHotKeyID>.size, nil, &id)
            MainActor.assumeIsolated {
                if let target = ShortcutCenter.shared.registered[id.id]?.target { ShortcutCenter.shared.onPress(target) }
            }
            return noErr
        }, 1, &type, nil, nil)
    }
}

extension Shortcut {
    /// Nil without ⌘, ⌃ or ⌥, because such a shortcut would block normal typing. Function keys may stand alone.
    init?(_ event: NSEvent) {
        let flags = event.modifierFlags
        let special = Self.specialKeys[Int(event.keyCode)]
        let isFunctionKey = special?.hasPrefix("F") == true
        guard isFunctionKey || !flags.isDisjoint(with: [.command, .control, .option]) else { return nil }
        guard let key = special ?? event.charactersIgnoringModifiers?.uppercased(), !key.isEmpty else { return nil }
        var modifiers = 0
        var label = ""
        for (flag, code, symbol) in [(NSEvent.ModifierFlags.control, controlKey, "⌃"), (.option, optionKey, "⌥"),
                                     (.shift, shiftKey, "⇧"), (.command, cmdKey, "⌘")] where flags.contains(flag) {
            modifiers |= code
            label += symbol
        }
        self.init(keyCode: UInt32(event.keyCode), modifiers: UInt32(modifiers), label: label + key)
    }

    private static let specialKeys: [Int: String] = [
        kVK_Space: "Spasi", kVK_Return: "↩", kVK_Tab: "⇥", kVK_Delete: "⌫", kVK_ForwardDelete: "⌦",
        kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_UpArrow: "↑", kVK_DownArrow: "↓",
        kVK_Home: "↖", kVK_End: "↘", kVK_PageUp: "⇞", kVK_PageDown: "⇟",
        kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4", kVK_F5: "F5", kVK_F6: "F6",
        kVK_F7: "F7", kVK_F8: "F8", kVK_F9: "F9", kVK_F10: "F10", kVK_F11: "F11", kVK_F12: "F12",
    ]
}
