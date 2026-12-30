import AppKit
import Testing
@testable import Gembil
@testable import GembilCore

/// Draws themes to SCENERY_DIR, to look at and for the website. Does nothing without it.
@MainActor @Suite(.enabled(if: ProcessInfo.processInfo.environment["SCENERY_DIR"] != nil)) struct SceneryPictures {
    private let environment = ProcessInfo.processInfo.environment

    /// Several moments below each other, with a black notch. SCENERY_TIMES, SCENERY_THEME, SCENERY_LIGHT and SCENERY_SCALE choose what to draw.
    @Test(.enabled(if: ProcessInfo.processInfo.environment["SCENERY_MOVIE"] == nil), arguments: Scenery.Theme.allCases, [true, false])
    func moments(theme: Scenery.Theme, isDark: Bool) throws {
        guard environment["SCENERY_THEME"].map({ $0 == theme.rawValue && isDark == (environment["SCENERY_LIGHT"] == nil) }) ?? true else { return }
        let times = (environment["SCENERY_TIMES"] ?? "0,3,6,9,12").split(separator: ",").compactMap { Double($0) }
        let scale = Int(environment["SCENERY_SCALE"] ?? "2")!, gap = 6
        let camera = try SceneryCamera(theme, isDark: isDark, scale: scale, notch: 643...827)
        print("\(theme.rawValue) takes \(camera.seconds.rounded()) seconds")
        let sheet = try #require(CGContext(data: nil, width: camera.width, height: (camera.height + gap) * times.count, bitsPerComponent: 8, bytesPerRow: 0,
                                           space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        sheet.setFillColor(.black)
        for (index, time) in times.enumerated() {
            let bottom = (camera.height + gap) * (times.count - 1 - index)
            sheet.draw(try camera.picture(at: time), in: CGRect(x: 0, y: bottom, width: camera.width, height: camera.height))
            sheet.fill(CGRect(x: 645.5 * Double(scale), y: Double(bottom), width: 179 * Double(scale), height: Double(camera.height)))
        }
        try save(try #require(sheet.makeImage()), "\(theme.rawValue)-\(isDark ? "dark" : "light")")
    }

    /// A whole chapter as a video. Needs ffmpeg, whose path is in SCENERY_MOVIE.
    @Test(.enabled(if: ProcessInfo.processInfo.environment["SCENERY_MOVIE"] != nil), arguments: Scenery.Theme.allCases)
    func movie(theme: Scenery.Theme) throws {
        let camera = try SceneryCamera(theme), rate = 20
        let encoder = Process(), input = Pipe()
        encoder.executableURL = URL(filePath: environment["SCENERY_MOVIE"]!)
        encoder.arguments = ["-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "bgra", "-s", "\(camera.width)x\(camera.height)", "-r", "\(rate)", "-i", "-",
                             "-vf", "vflip,scale=out_color_matrix=bt709:out_range=tv", "-c:v", "libx264", "-preset", "slow", "-crf", "25", "-pix_fmt", "yuv420p",
                             "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "iec61966-2-1", "-movflags", "+faststart",
                             URL(filePath: environment["SCENERY_DIR"]!).appending(path: "\(theme.rawValue).mp4").path]
        encoder.standardInput = input
        try encoder.run()
        for frame in 0..<Int(camera.seconds * Double(rate)) { try input.fileHandleForWriting.write(contentsOf: camera.pixels(at: Double(frame) / Double(rate))) }
        try input.fileHandleForWriting.close()
        encoder.waitUntilExit()
        #expect(encoder.terminationStatus == 0)
    }

    private func save(_ image: CGImage, _ name: String) throws {
        try NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])?.write(to: URL(filePath: environment["SCENERY_DIR"]!).appending(path: "\(name).png"))
    }
}
