import AppKit

/// One creature or thing in a story. Its moves are written down second by second, and the window server plays them.
@MainActor
final class Player {
    struct Look: Hashable { let name: String, index: Int, facesRight: Bool }

    fileprivate let sprites: [String: [Sprite]]
    fileprivate let box: (width: Double, height: Double)
    let size: Double
    /// Turns around its middle instead of its feet.
    fileprivate let turnsAroundMiddle: Bool
    private(set) var clock = 0.0
    private(set) var x, y: Double
    var facesRight: Bool { didSet { faces.append((clock, facesRight)) } }
    private var angle = 0.0, scale = 1.0
    fileprivate private(set) var looks: [(Double, Look)] = []
    fileprivate var across, up, shown, angles, scales: [(Double, Double)]
    private var faces: [(Double, Bool)]

    init(_ sprites: [String: [Sprite]], x: Double, y: Double, size: Double = 1, facesRight: Bool = true, isShown: Bool = true, turnsAroundMiddle: Bool = false) {
        self.sprites = sprites
        box = (sprites.values.joined().map(\.width).max() ?? 1, sprites.values.joined().map(\.height).max() ?? 1)
        (self.x, self.y, self.size, self.facesRight, self.turnsAroundMiddle) = (x, y, size, facesRight, turnsAroundMiddle)
        (across, up, shown, angles, scales) = ([(0, x)], [(0, y)], [(0, isShown ? 1 : 0)], [(0, 0)], [(0, 1)])
        faces = [(0, facesRight)]
    }

    /// Every look in a box of the same size, with the feet at the bottom middle.
    fileprivate func sprite(_ look: Look) -> Sprite {
        let one = sprites[look.name]![look.index], side = look.facesRight ? 1.0 : -1
        return Sprite(box.width, box.height, "<g transform=\"translate(\(box.width / 2) \(box.height - one.height)) scale(\(side) 1) translate(\(-one.width / 2) 0)\">\(one.shapes)</g>")
    }

    private func wear(_ name: String, until end: Double, rate: Double) {
        guard let count = sprites[name]?.count else { return assertionFailure("There is no look called \(name).") }
        var time = clock, index = 0
        while time < end - 0.001 {
            looks.append((time, Look(name: name, index: index % count, facesRight: facesRight)))
            if count == 1 { break }
            time += 1 / rate
            index += 1
        }
    }

    private func mark() {
        across.append((clock, x))
        up.append((clock, y))
    }

    func hold(_ look: String, _ seconds: Double, rate: Double = 6) {
        wear(look, until: clock + seconds, rate: rate)
        clock += seconds
        mark()
    }

    func wait(until time: Double, _ look: String, rate: Double = 6) {
        if time > clock { hold(look, time - clock, rate: rate) }
    }

    func go(to place: Double, _ height: Double? = nil, speed: Double, _ look: String, rate: Double = 12, turns: Bool = true) {
        if turns, place != x { facesRight = place > x }
        let distance = hypot(place - x, (height ?? y) - y)
        wear(look, until: clock + distance / speed, rate: rate)
        (clock, x, y) = (clock + distance / speed, place, height ?? y)
        mark()
    }

    /// Flies in a curve. `spins` counts whole turns to the right.
    func leap(to place: Double, _ height: Double, rise: Double, seconds: Double, _ look: String, rate: Double = 8, spins: Double = 0, turns: Bool = true) {
        if turns, place != x { facesRight = place > x }
        wear(look, until: clock + seconds, rate: rate)
        for step in 1...8 {
            let part = Double(step) / 8
            up.append((clock + seconds * part, y + (height - y) * part + 4 * rise * part * (1 - part)))
        }
        if spins != 0 { turn(to: angle - spins * 360, seconds: seconds) }
        (clock, x, y) = (clock + seconds, place, height)
        across.append((clock, x))
    }

    /// Rolls like a ball of this radius.
    func roll(to place: Double, _ height: Double? = nil, speed: Double, radius: Double, _ look: String) {
        turn(to: angle - (place - x) / radius * 180 / .pi, seconds: abs(place - x) / speed)
        go(to: place, height, speed: speed, look, turns: false)
    }

    /// Turns to an angle in degrees while the other moves go on.
    func turn(to degrees: Double, seconds: Double) {
        angles += [(clock, angle), (clock + seconds, degrees)]
        angle = degrees
    }

    var lastAngle: Double { angle }

    func grow(to new: Double, seconds: Double) {
        scales += [(clock, scale), (clock + seconds, new)]
        scale = new
    }

    func show(_ isShown: Bool, seconds: Double = 0.01) {
        shown += [(clock, shown.last!.1), (clock + seconds, isShown ? 1 : 0)]
    }

    /// Goes somewhere else without being seen.
    func appear(at place: Double, _ height: Double, time: Double? = nil) {
        let time = max(time ?? clock, clock)
        across += [(time, x), (time + 0.002, place)]
        up += [(time, y), (time + 0.002, height)]
        (clock, x, y) = (time + 0.002, place, height)
        show(true)
    }

    private static func value(_ steps: [(Double, Double)], at time: Double) -> Double {
        guard let next = steps.firstIndex(where: { $0.0 > time }) else { return steps.last!.1 }
        guard next > 0 else { return steps[0].1 }
        let (a, b) = (steps[next - 1], steps[next])
        return a.1 + (b.1 - a.1) * (time - a.0) / (b.0 - a.0)
    }

    /// When it first gets to a place, for others who wait there.
    func across(_ place: Double) -> Double {
        let begin = across[0].1
        guard let next = across.firstIndex(where: { (begin < place) == ($0.1 >= place) }), next > 0 else { return clock }
        let (a, b) = (across[next - 1], across[next])
        return b.1 == a.1 ? b.0 : a.0 + (b.0 - a.0) * (place - a.1) / (b.1 - a.1)
    }

    /// Goes wherever the other one goes, whose moves must be written already. `dx` counts ahead of it.
    func ride(on other: Player, until end: Double, dx: Double, dy: Double, _ look: String, rate: Double = 6, turns: Bool = true) {
        let begin = clock
        func side(_ time: Double) -> Bool { other.faces.last { $0.0 <= time }?.1 ?? other.faces[0].1 }
        let changes = other.faces.map(\.0).filter { $0 > begin && $0 < end }
        let times = Set(other.across.map(\.0) + other.up.map(\.0) + changes + changes.map { $0 - 0.002 }).filter { $0 > begin && $0 < end }.sorted() + [end]
        for time in [begin] + times {
            across.append((time, Self.value(other.across, at: time) + (side(time) ? dx : -dx)))
            up.append((time, Self.value(other.up, at: time) + dy))
        }
        for (from, to) in zip([begin] + changes, changes + [end]) {
            clock = from
            if turns, facesRight != side(from) { facesRight = side(from) }
            wear(look, until: to, rate: rate)
        }
        (clock, x, y) = (end, across.last!.1, up.last!.1)
    }

    fileprivate static func whole(_ steps: [(Double, Double)], _ period: Double) -> [(Double, Double)] {
        // Some moves are written while others already go on.
        steps.enumerated().sorted { ($0.element.0, $0.offset) < ($1.element.0, $1.offset) }.map(\.element).filter { $0.0 < period } + [(period, steps.last!.1)]
    }
}

/// The moments of one chapter that need no player: flashes, clouds, splashes and words.
@MainActor
final class Script {
    let stage: Stage
    private var pops: [(sprite: Sprite, time: Double, x: Double, y: Double, size: Double, seconds: Double)] = []
    private var signs: [(text: String, from: Double, to: Double, x: Double, y: Double, height: Double)] = []

    init(_ stage: Stage) { self.stage = stage }

    func spark(_ time: Double, _ x: Double, _ y: Double) { pops.append((Sprites.spark, time, x, y - 5, 0.72, 0.35)) }
    func puff(_ time: Double, _ x: Double, _ y: Double, _ color: (String, String) = ("#E9DDF5", "#FFFFFF"), size: Double = 0.9) { pops.append((Sprites.cloud(color.0, color.1), time, x, y, size, 1)) }
    func splash(_ time: Double, _ x: Double, _ y: Double) { pops.append((Sprites.splash, time, x, y, 1, 0.8)) }
    func burst(_ time: Double, _ x: Double, _ y: Double, _ color: String, size: Double = 1) { pops.append((Sprites.burst(color), time, x, y, size, 1.4)) }
    func sign(_ text: String, _ from: Double, _ seconds: Double, _ x: Double, _ y: Double, height: Double = 9) { signs.append((text, from, from + seconds, x, min(y, 27), height)) }

    /// Draws them above everything else.
    func finish(period: Double) {
        guard stage.isMoving else { return }
        for pop in pops {
            let layer = stage.put([pop.sprite], x: pop.x, y: pop.y, size: pop.size), end = min(pop.time + pop.seconds, period - 0.01)
            stage.follow("opacity", [(0, 0), (pop.time, 0), (pop.time + 0.05, 1), (pop.time + pop.seconds * 0.5, 0.9), (end, 0), (period, 0)], on: layer, period: period)
            stage.follow("transform.scale", [(0, 0.4), (pop.time, 0.4), (pop.time + pop.seconds * 0.3, 1), (end, 1.2), (period, 1.2)], on: layer, period: period)
        }
        for sign in signs {
            let width = Double(sign.text.count) * sign.height * 0.72
            let layer = stage.label(sign.text, color: Stage.signColor, x: stage.visible(sign.x, width: width), y: sign.y, height: sign.height)
            let end = min(sign.to, period - 0.01)
            stage.follow("opacity", [(0, 0), (sign.from, 0), (sign.from + 0.08, 1), (end - 0.15, 1), (end, 0), (period, 0)], on: layer, period: period)
        }
    }
}

extension Stage {
    static let signColor = NSColor(srgbRed: 1, green: 0.85, blue: 0.3, alpha: 1)

    /// Plays everything that a player wrote down. A still scene shows it in one place, or not at all.
    @discardableResult
    func perform(_ player: Player, period: Double, still: (look: String, x: Double, y: Double)? = nil) -> CALayer? {
        guard isMoving else {
            return still.map { put([player.sprite(.init(name: $0.look, index: 0, facesRight: player.facesRight))], x: $0.x, y: $0.y, size: player.size) }
        }
        guard let first = player.looks.first?.1 else { return nil }
        let layer = put([player.sprite(first)], x: player.across[0].1, y: player.up[0].1, size: player.size)
        guard let picture = layer.sublayers?.first else { return nil }
        let middle = player.turnsAroundMiddle ? layer.bounds.height / 2 : 0
        if player.turnsAroundMiddle { layer.anchorPoint = CGPoint(x: 0.5, y: 0.5) }

        let looks = player.looks.filter { $0.0 < period }
        var images: [Player.Look: CGImage] = [:]
        for look in Set(looks.map(\.1)) { images[look] = image(player.sprite(look), size: player.size) }
        if images.count > 1 {
            // The first look starts with the story, whenever it was written.
            play(looks.compactMap { images[$0.1] }, on: picture, times: [0] + looks.dropFirst().map { $0.0 / period } + [1], period: period)
        }
        follow("position.x", Player.whole(player.across, period), on: layer, period: period)
        follow("position.y", Player.whole(player.up, period).map { ($0.0, $0.1 + middle) }, on: layer, period: period)
        for (key, steps, factor) in [("opacity", player.shown, 1.0), ("transform.rotation.z", player.angles, .pi / 180), ("transform.scale", player.scales, 1)] where steps.count > 1 || steps[0].1 == 0 && key == "opacity" {
            follow(key, Player.whole(steps, period).map { ($0.0, $0.1 * factor) }, on: layer, period: period)
        }
        return layer
    }
}
