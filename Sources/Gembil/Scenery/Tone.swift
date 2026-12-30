import CoreGraphics
import Foundation

/// Keeps every color of a scene far enough from the menu bar text, which may be anywhere and move at any time.
/// Mixing two such colors gives another one, so moving and see-through parts are safe too.
struct Tone {
    /// The brightest a dark scene gets: white text on it keeps a contrast of 4.5 to 1, the usual limit for small text.
    static let brightest = 0.183
    /// The darkest a light scene gets: black text on it keeps 7 to 1.
    static let darkest = 0.3

    private let isDark: Bool
    /// How much each brightness from 0 to 255 changes.
    private let amounts: [Double]
    private static let linear = (0...255).map { byte -> Double in
        let value = Double(byte) / 255
        return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
    }

    init(isDark: Bool) {
        self.isDark = isDark
        amounts = (0...255).map { step in
            let brightness = max(Double(step), 0.5) / 255
            if isDark {
                // Dark colors stay, and the brighter ones move closer together below the limit.
                let limit = Self.brightest * 0.94
                return pow(limit * (1 - exp(-brightness / limit * 0.85)) / brightness, 1 / 2.3)
            }
            let gray = pow(brightness, 1 / 2.2), lifted = pow(Self.darkest * 1.04 + (1 - Self.darkest * 1.04) * brightness, 1 / 2.2)
            return gray >= 1 ? 0 : max(0, (lifted - gray) / (1 - gray))
        }
    }

    static func brightness(_ red: Double, _ green: Double, _ blue: Double) -> Double {
        func line(_ value: Double) -> Double { linear[Int((min(max(value, 0), 1) * 255).rounded())] }
        return 0.2126 * line(red) + 0.7152 * line(green) + 0.0722 * line(blue)
    }

    func color(_ red: Double, _ green: Double, _ blue: Double) -> (Double, Double, Double) {
        var amount = amounts[Int((Self.brightness(red, green, blue) * 255).rounded())]
        if isDark { return (red * amount, green * amount, blue * amount) }
        while true {
            let new = (red + (1 - red) * amount, green + (1 - green) * amount, blue + (1 - blue) * amount)
            // Strong colors need a little more white than gray does.
            if amount >= 1 || Self.brightness(new.0, new.1, new.2) >= Self.darkest * 1.03 { return new }
            amount = min(1, amount + 0.02)
        }
    }

    func image(_ image: CGImage) -> CGImage? {
        guard let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        guard let pixels = context.data?.assumingMemoryBound(to: UInt8.self) else { return nil }
        for row in 0..<image.height {
            for pixel in stride(from: row * context.bytesPerRow, to: row * context.bytesPerRow + image.width * 4, by: 4) where pixels[pixel + 3] > 0 {
                let alpha = Double(pixels[pixel + 3])
                let new = color(Double(pixels[pixel]) / alpha, Double(pixels[pixel + 1]) / alpha, Double(pixels[pixel + 2]) / alpha)
                pixels[pixel] = UInt8(min(new.0 * alpha, alpha))
                pixels[pixel + 1] = UInt8(min(new.1 * alpha, alpha))
                pixels[pixel + 2] = UInt8(min(new.2 * alpha, alpha))
            }
        }
        return context.makeImage()
    }
}
