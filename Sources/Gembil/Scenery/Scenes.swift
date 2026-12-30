import AppKit
import GembilCore

extension Scenery.Theme {
    var title: String {
        switch self {
        case .winter: "Winter"
        case .ocean: "Ocean"
        case .forest: "Forest"
        case .fight: "Fight Night"
        case .space: "Space"
        case .nightShift: "Night Shift"
        }
    }

    /// What happens in it, for people who cannot see it and as a small hint for the rest.
    var story: String {
        switch self {
        case .winter: "Santa flies too low, and the golden star falls off the Christmas tree."
        case .ocean: "An octopus finds the star first, and a submarine goes after it."
        case .forest: "A fox runs off with the star, and the whole forest follows."
        case .fight: "A ninja steals the star, and a wild chase over the roofs begins."
        case .space: "A flying saucer borrows the star and a cow."
        case .nightShift: "The star lights a city inside a computer, until a bug bites it."
        }
    }

    /// The chapter after this one.
    var next: Self? { Self.allCases.firstIndex(of: self).flatMap { $0 + 1 < Self.allCases.count ? Self.allCases[$0 + 1] : nil } }

    /// The part of the bar that shows the theme best.
    var bestPlace: Double {
        switch self {
        case .winter: 0.375
        case .ocean: 0.475
        case .forest: 0.35
        case .fight: 0.375
        case .space: 0.4
        case .nightShift: 0.302
        }
    }

    /// Returns how many seconds the story takes.
    @MainActor @discardableResult func build(on stage: Stage) -> Double {
        switch self {
        case .winter: stage.winter()
        case .ocean: stage.ocean()
        case .forest: stage.forest()
        case .fight: stage.fight()
        case .space: stage.space()
        case .nightShift: stage.nightShift()
        }
    }
}

private typealias S = Shape

private extension Stage {
    func stars(_ seed: UInt64, every gap: Double, _ opacity: Double, low: Double = 0) -> String {
        scatter(every: gap, seed: seed) { x, random in
            S.circle(x, .random(in: 1...(24 - low), using: &random), .random(in: 0.25...0.7, using: &random), "#FFFFFF", opacity * .random(in: 0.5...1, using: &random))
        }
    }

    func clouds(_ seed: UInt64, every gap: Double, _ opacity: Double) {
        let layer = backdrop(scatter(every: gap, seed: seed) { x, random in
            let y = Double.random(in: 5...12, using: &random)
            return S.oval(x, y, 12, 2.6, "#FFFFFF", opacity) + S.circle(x - 3, y - 1.6, 3.4, "#FFFFFF", opacity) + S.circle(x + 3, y - 2.4, 4.2, "#FFFFFF", opacity)
        })
        follow("position.x", [(0, -14), (60, 14), (120, -14)], on: layer, period: 120, isAdded: true, isSmooth: true)
    }

    // MARK: Winter

    func winter() -> Double {
        sky([0x0A1238, 0x1C3578, 0x4E6FB8], [0x8FC4EE, 0xCBE6FA, 0xF2F9FF])
        if isDark {
            twinkle(backdrop(stars(3, every: 17, 0.9, low: 6)), from: 0.45, seconds: 5)
            twinkle(backdrop(stars(4, every: 23, 0.9, low: 6)), from: 0.35, seconds: 3.4, elapsed: 1)
            for (index, color) in ["#4DFFB8", "#59C8FF", "#B78CFF"].enumerated() {
                let shift = Double(index) * 2.1
                var line = "M0 \(9 + sin(shift) * 3)"
                for x in stride(from: 0.0, through: width + 8, by: 8) { line += "L\(x) \(8 + sin(x / 47 + shift) * 4.4)" }
                for x in stride(from: width + 8, through: 0, by: -8) { line += "L\(x) \(17 + sin(x / 47 + shift + 0.5) * 5)" }
                let aurora = backdrop(S.path(line + "Z", color, 0.17))
                twinkle(aurora, from: 0.35, seconds: 9 + shift, elapsed: shift)
                follow("position.x", [(0, -20), (13, 20), (26, -20)], on: aurora, period: 26, elapsed: shift * 3, isAdded: true, isSmooth: true)
            }
            put([Sprite(20, 20, S.circle(10, 10, 9.6, "#FFF6D8", 0.16) + S.circle(10, 10, 6.6, "#FFF6D8") + S.circle(8, 8.6, 1.3, "#E9DDB4") + S.circle(12, 11.6, 1.7, "#E9DDB4") + S.circle(11.4, 6.8, 0.8, "#E9DDB4"))], x: width * 0.31, y: 11)
        } else {
            clouds(8, every: 120, 0.8)
        }
        drift(snow(11, every: 9, 0.35...0.7, 0.75), seconds: 9, sideways: 4)
        backdrop(hills(isDark ? "#6E8FCB" : "#D3E6F7", height: 9, rise: 3, wave: 41, shift: 1))
        let pines = isDark ? ("#1E5C55", "#164640", "#DCEBFF") : ("#4C9A7C", "#3C8268", "#FFFFFF")
        backdrop(scatter(every: 21, seed: 21) { x, random in
            Sprites.pine(pines.0, pines.1, snow: pines.2).placed(x, .random(in: 27...29, using: &random), size: .random(in: 0.55...0.95, using: &random))
        } + hills(isDark ? "#B4CBEE" : "#EDF6FF", height: 4.4, rise: 1.1, wave: 29))

        let hole = width * 0.86
        put([Sprites.pond], x: hole - 14, y: 1)
        var places: (tree: Double, snowman: Double) = (0, 0)
        for (index, place) in [0.375, 0.585].enumerated() {
            let x = width * place, side = index == 0 ? 1.0 : -1
            let walls = index == 0 ? ("#C98A5E", "#9A4038") : ("#8FA8C9", "#54618C")
            for step in 0..<3 where isMoving {
                let puff = put([Sprites.smoke], x: x + 5.4, y: 19, size: 0.8)
                follow("position.y", [(0, 0), (4.8, 10)], on: puff, period: 4.8, elapsed: Double(step) * 1.6, isAdded: true)
                follow("position.x", [(0, 0), (4.8, 5)], on: puff, period: 4.8, elapsed: Double(step) * 1.6, isAdded: true)
                follow("opacity", [(0, 0), (0.6, 0.8), (4.8, 0)], on: puff, period: 4.8, elapsed: Double(step) * 1.6)
            }
            put([Sprites.cottage(wall: walls.0, roof: walls.1)], x: x, y: 3)
            let isFirst = index == 0
            put([Sprites.christmasTree(isOther: false, hasStar: !isFirst), Sprites.christmasTree(isOther: true, hasStar: !isFirst)], x: x + 22 * side, y: 2.6, loop: 1.6)
            if isFirst {
                places.tree = x + 22
                put([Sprites.snowman], x: x - 18, y: 2.4)
            } else { places.snowman = x + 18 }
        }
        let period = winterStory(tree: places.tree, snowman: places.snowman, hole: hole)
        drift(snow(12, every: 14, 0.6...1.1, 0.95), seconds: 6, sideways: 7)
        return period
    }

    func snow(_ seed: UInt64, every gap: Double, _ size: ClosedRange<Double>, _ opacity: Double) -> String {
        var random = SteadyRandom(seed), shapes = "", x = 0.0
        while x < width + 40 {
            shapes += S.circle(x, .random(in: 0...32, using: &random), .random(in: size, using: &random), isDark ? "#FFFFFF" : "#FFFFFF", opacity)
            x += gap * .random(in: 0.5...1.5, using: &random)
        }
        return shapes
    }

    // MARK: Ocean

    func ocean() -> Double {
        sky([0x0B5C96, 0x083F7A, 0x05234F], [0xA9ECF5, 0x7DD6EE, 0x5CBFE6])
        let rays = backdrop(scatter(every: 46, seed: 31) { x, random in
            let w = Double.random(in: 5...14, using: &random)
            return S.path("M\(x) 0H\(x + w)L\(x + w - 16) 32H\(x - 26)Z", "#FFFFFF", .random(in: 0.05...0.13, using: &random))
        })
        twinkle(rays, from: 0.4, seconds: 7)
        follow("position.x", [(0, -9), (8, 9), (16, -9)], on: rays, period: 16, isAdded: true, isSmooth: true)

        backdrop(hills(isDark ? "#0A3A68" : "#8CCFE0", height: 5.6, rise: 2.4, wave: 37, shift: 2))
        backdrop(hills(isDark ? "#C39A63" : "#F2DCAA", height: 2.2, rise: 0.7, wave: 23))

        var random = SteadyRandom(33), x = 8.0, index = 0
        while x < width {
            // The reef leaves some room near the menus and the icons.
            let isMiddle = x > width * 0.29 && x < width * 0.73
            // Moving the plants beside the notch would pile them up there.
            if visible(x, width: 14) != x { // nothing here
            } else if index % 3 == 0 {
                for step in 0..<(isMiddle ? 2 : 1) {
                    let kelp = put([Sprites.kelp(isDark ? ["#2E9E6B", "#23805A"][step] : ["#3FB57E", "#2F9A69"][step])], x: x + Double(step) * 5, y: 0.6, size: .random(in: 0.5...0.92, using: &random), isMirrored: step == 1)
                    sway(kelp, by: 6, seconds: .random(in: 3.6...5.4, using: &random), elapsed: x)
                }
            } else {
                put([Sprites.coral(index)], x: x, y: 0.6, size: .random(in: 0.65...0.95, using: &random))
            }
            x += Double.random(in: 11...17, using: &random) * (isMiddle ? 1 : 2.2)
            index += 1
        }
        put([Sprites.treasure], x: width * 0.405, y: 1)
        for (place, low, size, seconds) in [(0.345, 12.0, 0.8, 7.0), (0.575, 10, 0.95, 9), (0.69, 13, 0.6, 6)] {
            bob(put(Sprites.jellyfish, x: width * place, y: low, size: size, loop: 2), by: 5, seconds: seconds, elapsed: place * 10)
        }
        let paths: [([Sprite], Double, Double, Double, Double, Bool)] = [
            (Sprites.clownfish, 0.37, 15, 0.8, 13, false), (Sprites.clownfish, 0.385, 11, 0.6, 13, false), (Sprites.blueFish, 0.66, 18, 0.75, 17, true),
            (Sprites.pinkFish, 0.31, 7, 0.65, 10, false), (Sprites.blueFish, 0.43, 6, 0.6, 15, true), (Sprites.school, 0.5, 13, 0.85, 19, true), (Sprites.turtle, 0.555, 5, 0.95, 8, false)]
        for (sprites, place, y, size, speed, isLeftward) in paths {
            let fish = put(sprites, x: width * place, y: y, size: size, isMirrored: isLeftward, loop: sprites[0].width > 20 && sprites[0].width < 22 ? 2.2 : 0.7)
            cross(fish, seconds: width / speed, elapsed: width / speed * (isLeftward ? 1 - place : place), isLeftward: isLeftward)
            bob(fish, by: 2.4, seconds: 3 + place * 4, elapsed: place * 9)
        }
        for (step, place) in [0.33, 0.42, 0.52, 0.6, 0.7].enumerated() {
            let column = put([Sprites.bubbles], x: width * place, y: 6, size: 0.75)
            if isMoving {
                follow("position.y", [(0, -12), (6, 34)], on: column, period: 6 + Double(step), elapsed: Double(step) * 1.7)
                bob(column, by: 0.5, seconds: 2)
            }
        }
        return oceanStory()
    }

    // MARK: Forest

    func forest() -> Double {
        sky([0x0C3B33, 0x14573F, 0x2A7A4A], [0xCDEFD0, 0xDDF6CF, 0xF3FBD8])
        if isDark {
            twinkle(backdrop(stars(41, every: 30, 0.7, low: 12)), from: 0.4, seconds: 4)
            put([Sprite(16, 16, S.circle(8, 8, 7.6, "#FFF6D8", 0.14) + S.circle(8, 8, 5, "#FFF3C4") + S.circle(6.4, 7, 0.9, "#E3D59C") + S.circle(9.8, 9, 1.2, "#E3D59C"))], x: width * 0.34, y: 14)
        }
        func trees(_ colors: (String, String, String), every gap: Double, seed: UInt64, size: ClosedRange<Double>, ground: Double) -> String {
            scatter(every: gap, seed: seed) { x, random in
                let isPine = Double.random(in: 0...1, using: &random) < 0.38, size = Double.random(in: size, using: &random)
                return isPine ? Sprites.pine(colors.0, colors.1, snow: colors.1).placed(x, ground, size: size * 1.35) : Sprites.broadTree(colors.0, colors.1, colors.2).placed(x, ground, size: size)
            }
        }
        backdrop(trees(isDark ? ("#1B6647", "#237552", "#174F3A") : ("#A9DBA0", "#BCE6B0", "#9CC592"), every: 13, seed: 42, size: 0.7...1, ground: 28) + hills(isDark ? "#1F6E48" : "#A3D992", height: 6, rise: 1.4, wave: 31))
        let rays = backdrop(scatter(every: 60, seed: 43) { x, random in
            S.path("M\(x) 0H\(x + 9)L\(x - 12) 32H\(x - 30)Z", isDark ? "#D8FFB0" : "#FFFFFF", .random(in: 0.07...0.16, using: &random))
        })
        twinkle(rays, from: 0.35, seconds: 8)
        backdrop(trees(isDark ? ("#2C8A4E", "#48A860", "#5B3A29") : ("#6CC06A", "#93D67F", "#9A7350"), every: 34, seed: 47, size: 0.78...1.02, ground: 29.4) + hills(isDark ? "#2F9150" : "#7FCB6C", height: 3.4, rise: 0.7, wave: 27, shift: 3))

        put([Sprites.broadTree(isDark ? "#2C8A4E" : "#6CC06A", isDark ? "#48A860" : "#93D67F", isDark ? "#5B3A29" : "#9A7350")], x: width * 0.603, y: 2.4, size: 1.12)
        put([Sprites.owl(isBlinking: false), Sprites.owl(isBlinking: false), Sprites.owl(isBlinking: false), Sprites.owl(isBlinking: true)], x: width * 0.6, y: 10, size: 0.95, loop: 5)
        put([Sprites.squirrel], x: width * 0.69, y: 2.6)
        put([Sprites.mushrooms], x: width * 0.4, y: 1.8, size: 0.9)
        let gate = width * 0.93
        put([Sprites.gate(isDark ? "#B3262E" : "#E0564A", isDark ? "#7A1620" : "#B93C36")], x: gate, y: 2.2)
        put([Sprites.mushrooms], x: width * 0.645, y: 1.8, size: 0.75, isMirrored: true)

        let flocks: [([Sprite], Double, Double, Double, Bool)] = [
            (Sprites.bird("#5BB8FF", "#2F86D9"), 0.67, 17, 27, true), (Sprites.bird("#FFD84D", "#F0A81E"), 0.7, 20.5, 27, true)]
        for (sprites, place, y, speed, isLeftward) in flocks {
            let bird = put(sprites, x: width * place, y: y, size: 0.8, isMirrored: isLeftward, loop: 0.5)
            cross(bird, seconds: width / speed, pause: 5, elapsed: width / speed * (isLeftward ? 1 - place : place), isLeftward: isLeftward)
            bob(bird, by: 2, seconds: 2.4, elapsed: place * 20)
        }
        let period = forestStory(gate: gate)
        backdrop(scatter(every: 38, seed: 45) { x, random in
            Sprites.bush(isDark ? "#1F7A43" : "#59B356", isDark ? "#3FA05A" : "#8FD67A").placed(x, 34.4, size: .random(in: 0.6...0.9, using: &random))
        })
        for index in 0..<Int(width / 90) {
            let x = 30 + Double(index) * 90, wander = 6 + Double(index % 3) * 3
            let small = isDark ? [Sprite(6, 6, S.circle(3, 3, 2.8, "#F4FF7A", 0.25) + S.circle(3, 3, 0.9, "#FBFFC4"))] : Sprites.butterfly(["#FF8FB8", "#FFB02E", "#7C8BFF"][index % 3])
            let layer = put(small, x: x, y: 8 + Double(index * 7 % 11), size: 0.9, loop: 0.6)
            follow("position.x", [(0, 0), (wander / 2, 14), (wander, 0)], on: layer, period: wander, isAdded: true, isSmooth: true)
            bob(layer, by: 5, seconds: wander * 0.6)
            if isDark { twinkle(layer, from: 0.1, seconds: 2.4 + Double(index % 4), elapsed: Double(index)) }
        }
        return period
    }

    // MARK: Fight Night

    func fight() -> Double {
        sky([0x1B1038, 0x5A1E57, 0xC2453F], [0xFFE3C2, 0xFFD0BE, 0xFFB9A6])
        if isDark { twinkle(backdrop(stars(51, every: 26, 0.8, low: 8)), from: 0.4, seconds: 4) }
        put([Sprite(24, 24, S.circle(12, 12, 11.6, isDark ? "#FFD9A0" : "#FF6B57", 0.2) + S.circle(12, 12, 8.6, isDark ? "#FFE2AE" : "#FF7A62"))], x: width * 0.5, y: 6)
        let far = isDark ? "#4A1B4D" : "#F2A08F"
        backdrop(scatter(every: 74, seed: 52) { x, random in
            Sprites.pagoda(far, isDark ? "#FFB04D" : "#FFE9C9").placed(x, 29, size: .random(in: 0.7...0.95, using: &random))
        } + hills(far, height: 6, rise: 1.6, wave: 33))
        var cords = "", lamps: [Double] = [], x = 0.0
        while x < width {
            cords += S.line("M\(x) 0Q\(x + 24) 5 \(x + 48) 0", isDark ? "#2A1238" : "#A8574A", 0.5)
            lamps.append(x + 24)
            x += 48
        }
        backdrop(cords)
        let temple = width * 0.36, crates = width * 0.605, roof = width * 0.71...width * 0.86, ground = 3.6
        for (index, x) in lamps.enumerated() where abs(x - temple) > 26 && !(roof.lowerBound - 6...roof.upperBound + 6).contains(x) && visible(x, width: 9) == x {
            let lamp = put([Sprites.lantern], x: x, y: 18.6, size: 0.86)
            sway(lamp, by: 3, seconds: 3.4 + Double(index % 3) * 0.5, elapsed: Double(index))
            twinkle(lamp, from: 0.78, seconds: 1.7 + Double(index % 4) * 0.4)
        }
        put([Sprites.gate(isDark ? "#B3262E" : "#E0564A", isDark ? "#7A1620" : "#B93C36")], x: temple, y: 3.4, size: 1.05)

        // The house with the long roof. Its top is 9 units above the street.
        let (left, right) = (roof.lowerBound, roof.upperBound), wood = isDark ? "#5A2A4A" : "#C98A78", tiles = isDark ? "#2E2A5C" : "#8C7FB8"
        var house = S.box(left + 4, 21, right - left - 8, 7.6, wood)
        for x in stride(from: left + 12, to: right - 12, by: 17) { house += S.box(x, 22.6, 8, 3.6, isDark ? "#FFB04D" : "#FFF0CC", corner: 0.4) + S.line("M\(x + 4) 22.6V26.2M\(x) 24.4H\(x + 8)", wood, 0.6) }
        house += S.path("M\(left - 3) 22.4Q\(left + 3) 21.6 \(left + 5) 19.2H\(right - 5)Q\(right - 3) 21.6 \(right + 3) 22.4Z", tiles)
        for x in stride(from: left + 8, to: right - 6, by: 5) { house += S.line("M\(x) 19.6V22", isDark ? "#4A4488" : "#A99CD0", 0.5) }
        house += S.box(left + 4, 18.4, right - left - 8, 1.2, isDark ? "#4A4488" : "#A99CD0", corner: 0.6)
        backdrop(house + S.box(0, 26.6, width, 6, isDark ? "#3A1740" : "#D98B74") + S.box(0, 26.6, width, 0.7, isDark ? "#8A3A5C" : "#FFD9C2"))
        put([Sprites.pedestal], x: temple, y: ground)
        let box = put([Sprites.crates], x: crates, y: ground)
        return chase(ground: ground, roof: roof, roofHeight: 13.2, crates: box.position.x)
    }

    // MARK: Space

    func space() -> Double {
        sky([0x070720, 0x1A1450, 0x3B1F6E], [0xDCD6FF, 0xE9DAFB, 0xFFE3F0])
        backdrop(scatter(every: 90, seed: 61) { x, random in
            let color = ["#FF5DA2", "#5D8BFF", "#9A5DFF"].randomElement(using: &random)!
            return (1...4).map { S.oval(x, 14, 22 * Double($0), 5 * Double($0), color, isDark ? 0.05 : 0.06) }.joined()
        })
        for (index, seconds) in [5.0, 3.2, 7].enumerated() {
            let shapes = scatter(every: 12, seed: 62 + UInt64(index)) { x, random in
                S.circle(x, .random(in: 1...26, using: &random), .random(in: 0.25...0.75, using: &random), isDark ? ["#FFFFFF", "#BFD9FF", "#FFE9B8"][index] : "#8C7BD6", .random(in: 0.4...1, using: &random))
            }
            twinkle(backdrop(shapes), from: 0.35, seconds: seconds, elapsed: Double(index))
        }
        bob(put([Sprites.ringPlanet], x: width * 0.2, y: 8, size: 0.95), by: 0.8, seconds: 9)
        put([Sprites.planet("#5DC8E8", "#8FE3F5")], x: width * 0.555, y: 15, size: 0.8)
        put([Sprites.planet("#FF8FB0", "#FFB8CC")], x: width * 0.835, y: 17, size: 0.6)
        for (index, height) in [21.0, 26, 17].enumerated() where isMoving {
            let comet = put([Sprites.comet], x: -60, y: height, size: 0.8), period = 11 + Double(index) * 6
            comet.transform = CATransform3DMakeRotation(-0.1, 0, 0, 1)
            follow("position.x", [(0, width * 0.2 * Double(index)), (2.2, width * 0.2 * Double(index) + width * 0.45), (period, width * 0.2 * Double(index) + width * 0.45)], on: comet, period: period, elapsed: Double(index) * 3)
            follow("position.y", [(0, height + 6), (2.2, height - 14), (period, height - 14)], on: comet, period: period, elapsed: Double(index) * 3)
            follow("opacity", [(0, 0), (0.3, 1), (1.7, 1), (2.2, 0), (period, 0)], on: comet, period: period, elapsed: Double(index) * 3)
        }
        let satellite = put([Sprites.satellite], x: width * 0.6, y: 19, size: 0.65)
        cross(satellite, seconds: width / 7, elapsed: width / 7 * 0.7, isLeftward: true)
        sway(satellite, by: 12, seconds: 10)
        backdrop(hills(isDark ? "#6F6A9E" : "#B9AEE0", height: 4.6, rise: 1.4, wave: 35) + hills(isDark ? "#A6A2CC" : "#D9D0F2", height: 3, rise: 0.7, wave: 25, shift: 2)
            + scatter(every: 26, seed: 66) { x, random in S.oval(x, .random(in: 30...31, using: &random), .random(in: 1.6...3.8, using: &random), 0.7, isDark ? "#85809F" : "#BCB1DD") })

        let earth = width * 0.93
        put([Sprites.earth], x: earth, y: 0)
        for (index, place) in [0.6, 0.645, 0.7].enumerated() {
            let rock = put([Sprites.asteroid], x: width * place, y: [18.0, 3, 21][index], size: [0.7, 0.8, 0.5][index])
            bob(rock, by: 1.6, seconds: 5 + Double(index) * 1.3)
            sway(rock, by: 14, seconds: 9 + Double(index) * 2)
        }
        return spaceStory(earth: earth)
    }
}
