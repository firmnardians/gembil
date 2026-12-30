import AppKit

/// Builds a scene from layers. Core Animation moves them in macOS's own window server, so Gembil itself has nothing to do.
/// Places are in units from the bottom left. The stage is always 32 units high.
@MainActor
final class Stage {
    static let height = 32.0
    let root = CALayer()
    let width: Double
    /// Dark scenes go behind white menu bar text and light scenes behind black text.
    let isDark: Bool
    let isMoving: Bool
    private let scale: Double
    private let tone: Tone
    /// The part behind the camera of some MacBooks, where nobody can see anything.
    private let notch: ClosedRange<Double>?
    /// When every movement starts.
    let start = CACurrentMediaTime()
    private(set) var movements = 0

    init(size: CGSize, isDark: Bool, isMoving: Bool, backingScale: Double, notch: ClosedRange<Double>? = nil) {
        let unit = size.height / Self.height
        width = size.width / unit
        self.isDark = isDark
        self.isMoving = isMoving
        scale = unit * backingScale
        tone = Tone(isDark: isDark)
        self.notch = notch.map { $0.lowerBound / unit...$0.upperBound / unit }
        root.anchorPoint = .zero
        root.bounds = CGRect(x: 0, y: 0, width: width, height: Self.height)
        root.transform = CATransform3DMakeScale(unit, unit, 1)
        root.masksToBounds = true
    }

    // MARK: Things

    /// The picture as it may appear behind menu bar text.
    func image(_ sprite: Sprite, size: Double) -> CGImage? { sprite.image(scale: scale * size).flatMap(tone.image) }

    /// The nearest place beside the notch.
    func visible(_ x: Double, width: Double) -> Double {
        let half = width / 2 + 2
        guard let notch, width < self.width / 4, x + half > notch.lowerBound, x - half < notch.upperBound else { return x }
        return x < (notch.lowerBound + notch.upperBound) / 2 ? notch.lowerBound - half : notch.upperBound + half
    }

    func sky(_ dark: [Int], _ light: [Int]) {
        let layer = CAGradientLayer()
        layer.frame = root.bounds
        layer.startPoint = CGPoint(x: 0.5, y: 1)
        layer.endPoint = CGPoint(x: 0.5, y: 0)
        layer.colors = (isDark ? dark : light).map {
            let color = tone.color(Double($0 >> 16 & 255) / 255, Double($0 >> 8 & 255) / 255, Double($0 & 255) / 255)
            return CGColor(srgbRed: color.0, green: color.1, blue: color.2, alpha: 1)
        }
        root.addSublayer(layer)
    }

    /// One picture as wide as the stage. Its shapes count from the top left.
    @discardableResult
    func backdrop(_ shapes: String) -> CALayer { put([Sprite(width, Self.height, shapes)], x: width / 2, y: 0) }

    /// Stands on `y`, with its middle at `x`. More than one picture plays as a loop of `loop` seconds.
    @discardableResult
    func put(_ sprites: [Sprite], x: Double, y: Double, size: Double = 1, isMirrored: Bool = false, loop: Double = 1, in parent: CALayer? = nil) -> CALayer {
        let sprite = sprites[0]
        let holder = CALayer()
        holder.anchorPoint = CGPoint(x: 0.5, y: 0)
        holder.bounds = CGRect(x: 0, y: 0, width: sprite.width * size, height: sprite.height * size)
        holder.position = CGPoint(x: parent == nil ? visible(x, width: holder.bounds.width) : x, y: y)
        let picture = CALayer()
        picture.frame = holder.bounds
        if isMirrored { picture.transform = CATransform3DMakeScale(-1, 1, 1) }
        let images = (isMoving ? sprites : [sprite]).compactMap { image($0, size: size) }
        picture.contents = images.first
        if images.count > 1 { play(images, on: picture, times: (0...images.count).map { Double($0) / Double(images.count) }, period: loop) }
        holder.addSublayer(picture)
        (parent ?? root).addSublayer(holder)
        return holder
    }

    func label(_ text: String, color: NSColor, x: Double, y: Double, height: Double) -> CALayer {
        let font = NSFont.systemFont(ofSize: height * scale, weight: .black)
        let string = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color, .strokeColor: NSColor.black, .strokeWidth: -5])
        let size = string.size()
        let image = NSImage(size: size, flipped: false) { string.draw(in: $0); return true }
        let layer = CALayer()
        layer.bounds = CGRect(x: 0, y: 0, width: size.width / scale, height: size.height / scale)
        layer.position = CGPoint(x: x, y: y)
        layer.contents = image.cgImage(forProposedRect: nil, context: nil, hints: nil).flatMap(tone.image)
        root.addSublayer(layer)
        return layer
    }

    /// A row of drawings with uneven gaps.
    func scatter(every gap: Double, seed: UInt64, from: Double = 0, _ draw: (Double, inout SteadyRandom) -> String) -> String {
        var random = SteadyRandom(seed), x = from + Double.random(in: 0...gap, using: &random), shapes = ""
        while x < width {
            shapes += draw(x, &random)
            x += gap * Double.random(in: 0.6...1.4, using: &random)
        }
        return shapes
    }

    /// Soft hills or ground along the bottom, as SVG.
    func hills(_ color: String, height: Double, rise: Double, wave: Double, shift: Double = 0) -> String {
        var line = "M0 32"
        for x in stride(from: 0.0, through: width + 6, by: 6) {
            line += "L\(x) \(32 - height - (sin(x / wave + shift) + sin(x / wave * 2.3 + shift * 2) * 0.35) * rise)"
        }
        return Shape.path(line + "L\(width + 6) 32Z", color)
    }

    // MARK: Movement

    private func add(_ animation: CAAnimation, to layer: CALayer, period: Double, elapsed: Double = 0) {
        guard isMoving else { return }
        movements += 1
        animation.duration = period
        animation.repeatCount = .infinity
        animation.beginTime = start - elapsed
        animation.isRemovedOnCompletion = false
        animation.fillMode = .both
        // Measured: 30 pictures a second cost macOS about half as much work again as 15 do.
        animation.preferredFrameRateRange = CAFrameRateRange(minimum: 10, maximum: 20, preferred: 20)
        layer.add(animation, forKey: nil)
    }

    func play(_ images: [CGImage], on layer: CALayer, times: [Double], period: Double, elapsed: Double = 0) {
        let animation = CAKeyframeAnimation(keyPath: "contents")
        animation.values = images
        animation.keyTimes = times.map { NSNumber(value: $0) }
        animation.calculationMode = .discrete
        add(animation, to: layer, period: period, elapsed: elapsed)
    }

    /// Follows values at given seconds. `isAdded` counts from where the layer already is.
    func follow(_ key: String, _ steps: [(Double, Double)], on layer: CALayer, period: Double, elapsed: Double = 0, isAdded: Bool = false, isSmooth: Bool = false) {
        let animation = CAKeyframeAnimation(keyPath: key)
        animation.values = steps.map(\.1)
        animation.keyTimes = steps.map { NSNumber(value: $0.0 / period) }
        animation.isAdditive = isAdded
        if isSmooth { animation.timingFunctions = steps.dropLast().map { _ in CAMediaTimingFunction(name: .easeInEaseOut) } }
        add(animation, to: layer, period: period, elapsed: elapsed)
    }

    /// Crosses the whole bar, then waits outside it. A still scene shows the layer where it was put.
    func cross(_ layer: CALayer, seconds: Double, pause: Double = 0, elapsed: Double = 0, isLeftward: Bool = false) {
        let edge = layer.bounds.width / 2 + 2
        let near = -edge, far = width + edge
        follow("position.x", [(0, isLeftward ? far : near), (seconds, isLeftward ? near : far), (seconds + pause + 0.001, isLeftward ? near : far)], on: layer, period: seconds + pause + 0.001, elapsed: elapsed)
    }

    func bob(_ layer: CALayer, by amount: Double, seconds: Double, elapsed: Double = 0) {
        follow("position.y", [(0, 0), (seconds / 2, amount), (seconds, 0)], on: layer, period: seconds, elapsed: elapsed, isAdded: true, isSmooth: true)
    }

    /// Leans from side to side around its foot.
    func sway(_ layer: CALayer, by degrees: Double, seconds: Double, elapsed: Double = 0) {
        let angle = degrees * .pi / 180
        follow("transform.rotation.z", [(0, -angle), (seconds / 2, angle), (seconds, -angle)], on: layer, period: seconds, elapsed: elapsed, isSmooth: true)
    }

    func twinkle(_ layer: CALayer, from low: Double, seconds: Double, elapsed: Double = 0) {
        follow("opacity", [(0, 1), (seconds / 2, low), (seconds, 1)], on: layer, period: seconds, elapsed: elapsed, isSmooth: true)
    }

    /// Falls or rises without end: a picture twice as high as the bar that moves by one bar height.
    func drift(_ shapes: String, seconds: Double, isRising: Bool = false, sideways: Double = 0) {
        let layer = put([Sprite(width + 40, 64, shapes + "<g transform=\"translate(0 32)\">\(shapes)</g>")], x: width / 2, y: isRising ? -32 : 0)
        follow("position.y", isRising ? [(0, -32), (seconds, 0)] : [(0, 0), (seconds, -32)], on: layer, period: seconds)
        if sideways != 0 { follow("position.x", [(0, -sideways), (seconds, sideways), (seconds * 2, -sideways)], on: layer, period: seconds * 2, isAdded: true, isSmooth: true) }
    }
}
