import Foundation

public struct AppProcess: Equatable {
    public let id: String
    public let path: String
    public init(id: String, path: String) {
        self.id = id
        self.path = path
    }
}

/// Decides which running apps keep their icon.
public enum Visibility {
    /// An app counts as visible together with the helpers inside its bundle, because a helper may own the icon.
    public static func visible(_ running: [AppProcess], chosen: Set<String>) -> Set<String> {
        let folders = running.filter { chosen.contains($0.id) }.map { $0.path + "/" }
        return Set(running.filter { app in chosen.contains(app.id) || folders.contains { app.path.hasPrefix($0) } }.map(\.id))
    }

    /// While revealed the two groups trade places: showing both at once is what did not fit in the first place.
    public static func shown(_ running: [AppProcess], chosen: Set<String>, isRevealed: Bool) -> Set<String> {
        let visible = visible(running, chosen: chosen)
        return isRevealed ? Set(running.map(\.id)).subtracting(visible) : visible
    }
}
