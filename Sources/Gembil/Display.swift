import AppKit

/// A connected display that the user can recognize in the settings.
struct Display: Identifiable, Equatable {
    /// Stays the same when the display is disconnected and connected again.
    let id: String
    let name: String

    @MainActor static var connected: [Display] { named(NSScreen.screens.map { Display(id: $0.displayID, name: $0.localizedName) }) }

    /// Displays of the same model get a number.
    static func named(_ displays: [Display]) -> [Display] {
        displays.enumerated().map { index, display in
            let isAlone = displays.filter { $0.name == display.name }.count == 1
            let number = displays[...index].filter { $0.name == display.name }.count
            return isAlone ? display : Display(id: display.id, name: "\(display.name) (\(number))")
        }
    }
}

extension NSScreen {
    /// The number of a display can change, so this is its UUID.
    var displayID: String {
        guard let number = deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID,
              let uuid = CGDisplayCreateUUIDFromDisplayID(number)?.takeRetainedValue() else { return localizedName }
        return CFUUIDCreateString(nil, uuid) as String
    }
}
