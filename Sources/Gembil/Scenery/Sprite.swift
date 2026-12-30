import AppKit

/// A small drawing made of SVG shapes. It stands on the bottom of its box and looks to the right.
/// One unit is 1/32 of the menu bar's height.
struct Sprite {
    let width, height: Double
    let shapes: String

    init(_ width: Double, _ height: Double, _ shapes: String) {
        self.width = width
        self.height = height
        self.shapes = shapes
    }

    func image(scale: Double) -> CGImage? {
        let pixels = (width: Int((width * scale).rounded(.up)), height: Int((height * scale).rounded(.up)))
        let text = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"\(width)\" height=\"\(height)\" viewBox=\"0 0 \(width) \(height)\">\(shapes)</svg>"
        guard let drawing = NSImage(data: Data(text.utf8)), pixels.width > 0, pixels.height > 0,
              let context = CGContext(data: nil, width: pixels.width, height: pixels.height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        drawing.draw(in: NSRect(x: 0, y: 0, width: width * scale, height: height * scale))
        return context.makeImage()
    }

    /// The same drawing as part of a larger one, with the middle of its bottom edge at `x`, `y`.
    func placed(_ x: Double, _ y: Double, size: Double = 1, isMirrored: Bool = false) -> String {
        "<g transform=\"translate(\(x) \(y)) scale(\(isMirrored ? -size : size) \(size)) translate(\(-width / 2) \(-height))\">\(shapes)</g>"
    }
}

/// Shorthand for the shapes that nearly every drawing uses.
enum Shape {
    static func circle(_ x: Double, _ y: Double, _ radius: Double, _ color: String, _ opacity: Double = 1) -> String {
        "<circle cx=\"\(x)\" cy=\"\(y)\" r=\"\(radius)\" fill=\"\(color)\" fill-opacity=\"\(opacity)\"/>"
    }
    static func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ color: String, _ opacity: Double = 1) -> String {
        "<ellipse cx=\"\(x)\" cy=\"\(y)\" rx=\"\(rx)\" ry=\"\(ry)\" fill=\"\(color)\" fill-opacity=\"\(opacity)\"/>"
    }
    static func box(_ x: Double, _ y: Double, _ width: Double, _ height: Double, _ color: String, corner: Double = 0, _ opacity: Double = 1) -> String {
        "<rect x=\"\(x)\" y=\"\(y)\" width=\"\(width)\" height=\"\(height)\" rx=\"\(corner)\" fill=\"\(color)\" fill-opacity=\"\(opacity)\"/>"
    }
    static func path(_ d: String, _ color: String, _ opacity: Double = 1) -> String {
        "<path d=\"\(d)\" fill=\"\(color)\" fill-opacity=\"\(opacity)\"/>"
    }
    static func line(_ d: String, _ color: String, _ width: Double, _ opacity: Double = 1) -> String {
        "<path d=\"\(d)\" fill=\"none\" stroke=\"\(color)\" stroke-width=\"\(width)\" stroke-opacity=\"\(opacity)\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>"
    }
    /// Four walking legs. `phase` goes from 0 to 1 for one full step.
    static func legs(front: Double, back: Double, top: Double, length: Double, phase: Double, swing: Double, color: String, far: String, width: Double) -> String {
        [(front, 0.5, far), (back, 0.0, far), (front, 0.0, color), (back, 0.5, color)].map { x, shift, color in
            let angle = sin((phase + shift) * 2 * .pi) * swing
            let lift = max(0, cos((phase + shift) * 2 * .pi)) * length * 0.18
            let knee = (x + sin(angle) * length * 0.5 + lift * 0.4, top + length * 0.5)
            return line("M\(x) \(top)L\(knee.0) \(knee.1)L\(x + sin(angle) * length) \(top + length - lift)", color, width)
        }.joined()
    }
}

/// The same random numbers every time, so a scene never changes its layout.
struct SteadyRandom: RandomNumberGenerator {
    private var state: UInt64
    init(_ seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}
