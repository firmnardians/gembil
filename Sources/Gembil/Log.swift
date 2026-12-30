import Foundation

/// Writes to ~/Library/Logs/Gembil.log. Only app identifiers.
func log(_ message: String) {
    let line = "\(Date().formatted(.iso8601.time(includingFractionalSeconds: true))) \(message)\n"
    let url = FileManager.default.homeDirectoryForCurrentUser.appending(path: "Library/Logs/Gembil.log")
    if let handle = try? FileHandle(forWritingTo: url) {
        defer { try? handle.close() }
        _ = try? handle.seekToEnd()
        try? handle.write(contentsOf: Data(line.utf8))
    } else {
        try? Data(line.utf8).write(to: url)
    }
}
