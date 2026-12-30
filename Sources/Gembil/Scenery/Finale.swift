import AppKit

private typealias S = Shape

extension Stage {
    // MARK: 5. Space: a flying saucer collects shiny things

    func spaceStory(earth: Double) -> Double {
        let script = Script(self), ground = 2.4, meadow = width * 0.31, meet = width * 0.76

        let cow = Player(["cow": [Sprites.cow], "space": [Sprites.spaceCow]], x: meadow, y: ground)
        let star = Player(Sprites.starLooks, x: -20, y: 4, size: 0.74, turnsAroundMiddle: true)
        star.hold("star", 0.4)
        star.leap(to: meadow - 40, 16, rise: 6, seconds: 3.2, "star", spins: 2)
        let ufo = Player(["fly": [Sprites.ufo]], x: width + 40, y: 24, size: 0.95)
        ufo.hold("fly", 1)
        ufo.go(to: meadow, 17.6, speed: (width - meadow) / 3.6, "fly", turns: false)
        let arrives = ufo.clock
        cow.hold("cow", arrives + 0.4)
        script.sign("MOO?", cow.clock, 1, meadow + 14, 14, height: 7)
        cow.turn(to: 14, seconds: 2)
        cow.go(to: meadow, 10, speed: 4, "cow")
        cow.grow(to: 0.1, seconds: 0.8)
        cow.go(to: meadow, 17, speed: 9, "cow")
        cow.show(false)
        star.wait(until: arrives + 0.9, "star")
        script.sign("!", star.clock, 0.8, meadow - 40, 27)
        star.turn(to: -720, seconds: 0.5)
        star.leap(to: meadow, 10, rise: -3, seconds: 1.2, "star")
        star.grow(to: 0.1, seconds: 0.6)
        star.go(to: meadow, 18, speed: 13, "star")
        star.show(false)
        let full = max(cow.clock, star.clock)
        ufo.wait(until: full + 0.3, "fly")

        // Gembil comes in a rocket, a little too late.
        let rocket = Player(["fly": Sprites.rocket], x: -30, y: 6)
        rocket.hold("fly", full - 2.2, rate: 24)
        rocket.go(to: meadow - 90, 9, speed: (meadow - 60) / 2.6, "fly", rate: 24)
        script.sign("HEY!", rocket.clock - 0.2, 0.9, meadow - 84, 27, height: 7)
        rocket.hold("fly", 0.3, rate: 24)

        // Up and down between the rocks.
        let heights = [6.0, 17, 5, 16, 9]
        for (index, height) in heights.enumerated() {
            let part = Double(index + 1) / Double(heights.count)
            ufo.leap(to: meadow + (meet - meadow) * part, height, rise: 1, seconds: (meet - meadow) / Double(heights.count) / (pace * 1.05), "fly")
            rocket.turn(to: index % 2 == 0 ? -9 : 9, seconds: 0.4)
            rocket.leap(to: meadow - 90 + (meet - meadow + 26) * part, height + 1, rise: 1, seconds: (meet - meadow + 26) / Double(heights.count) / (pace * 1.05), "fly", rate: 24)
        }
        rocket.turn(to: 0, seconds: 0.3)
        // The saucer runs into a rock, turns around, and its beam catches the rocket.
        script.spark(ufo.clock, meet + 14, 16)
        ufo.turn(to: 14, seconds: 0.2)
        ufo.leap(to: meet - 6, 15, rise: 2, seconds: 0.5, "fly")
        ufo.turn(to: 0, seconds: 0.4)
        ufo.wait(until: rocket.clock, "fly")
        rocket.go(to: meet - 40, 10, speed: pace * 0.6, "fly", rate: 24)
        rocket.go(to: meet - 26, 12, speed: pace * 1.4, "fly", rate: 24)
        let crash = rocket.clock
        ufo.wait(until: crash, "fly")
        script.spark(crash, meet - 12, 20)
        script.sign("BONK", crash, 0.9, meet - 40, 27, height: 7)
        rocket.leap(to: meet - 62, 8, rise: 2, seconds: 0.8, "fly", rate: 24, turns: false)
        ufo.turn(to: -720, seconds: 1.6)
        ufo.leap(to: meet + 6, 17, rise: 3, seconds: 1.6, "fly")
        script.sign("@#!?", ufo.clock, 1, meet + 4, 11, height: 7)
        ufo.hold("fly", 0.9)
        ufo.go(to: width * 0.6, 46, speed: pace * 1.6, "fly")

        // The hatch is open: the cow rides home on the rocket, and the star falls to Earth.
        cow.turn(to: 0, seconds: 0.01)
        cow.appear(at: meet - 8, 13, time: crash + 0.35)
        cow.grow(to: 1, seconds: 0.4)
        cow.leap(to: meet - 62, 17.4, rise: 9, seconds: 1.2, "space", spins: 1, turns: false)
        cow.facesRight = true
        script.sign("MOO!", cow.clock, 1, meet - 90, 24, height: 7)
        star.appear(at: meet + 4, 14, time: crash + 0.6)
        star.grow(to: 1, seconds: 0.4)
        star.leap(to: meet + 34, 17, rise: 4, seconds: 1, "star", spins: 1)
        star.turn(to: -1070 - 26, seconds: 0.2)
        star.hold("star", 0.5)
        let falls = star.clock
        star.turn(to: -1080 - 16, seconds: 0.1)
        star.go(to: earth - 10, 5, speed: hypot(earth - 44 - meet, 12) / 1.6, "comet")
        script.burst(star.clock - 0.1, earth - 6, -4, "#FFE46B", size: 0.8)
        star.show(false)

        rocket.wait(until: falls + 0.4, "fly", rate: 24)
        let boards = cow.clock
        rocket.go(to: meet, 13, speed: pace, "fly", rate: 24)
        let dive = rocket.clock
        rocket.turn(to: -16, seconds: 0.4)
        rocket.grow(to: 0.2, seconds: (earth - 14 - meet) / (pace * 0.8))
        rocket.go(to: earth - 14, 9, speed: pace * 0.8, "fly", rate: 24)
        rocket.show(false, seconds: 0.2)
        cow.wait(until: boards, "space")
        cow.ride(on: rocket, until: dive, dx: 0, dy: 9.4, "space")
        cow.grow(to: 0.2, seconds: (earth - 14 - meet) / (pace * 0.8))
        cow.go(to: earth - 14, 11, speed: hypot(earth - 14 - meet, 11.4) / (rocket.clock - dive), "space")
        cow.show(false, seconds: 0.2)
        let period = rocket.clock + 2.8

        let beam = put([Sprites.beam], x: isMoving ? meadow : width * 0.42, y: ground)
        follow("opacity", [(0, 0), (arrives, 0), (arrives + 0.3, 1), (full, 1), (full + 0.3, 0), (period, 0)], on: beam, period: period)
        perform(cow, period: period, still: ("cow", width * 0.42, 6))
        perform(star, period: period, still: ("star", width * 0.42 - 22, 13))
        perform(ufo, period: period, still: ("fly", width * 0.42, 17.6))
        perform(rocket, period: period, still: ("fly", width * 0.35, 6))
        script.finish(period: period)
        return period
    }

    // MARK: 6. Night Shift: the city inside a computer

    func nightShift() -> Double {
        sky([0x070B24, 0x10204F, 0x1E3A6E], [0xD6E6FF, 0xE2E4FF, 0xF1E9FF])
        // Very faint code falls from the sky.
        var random = SteadyRandom(71), rain = "", column = 4.0
        while column < width + 40 {
            for _ in 0..<2 {
                let y = Double.random(in: 1...28, using: &random), color = isDark ? "#5AF2A4" : "#5D7FD6"
                rain += Bool.random(using: &random) ? S.line("M\(column) \(y)V\(y + 2.4)", color, 0.5, 0.4) : "<ellipse cx=\"\(column)\" cy=\"\(y + 1.2)\" rx=\"0.8\" ry=\"1.2\" fill=\"none\" stroke=\"\(color)\" stroke-width=\"0.5\" stroke-opacity=\"0.4\"/>"
            }
            column += .random(in: 5...10, using: &random)
        }
        drift(rain, seconds: 11)

        let desk = width * 0.25, core = width * 0.365, gates = [width * 0.6, width * 0.7, width * 0.8], away = width * 0.9
        // Chips are the houses of this city. Their windows are drawn on their own, to switch them off.
        let wall = isDark ? "#1B2C63" : "#AFC2F0", edge = isDark ? "#2C4690" : "#8FA6E2", pins = isDark ? "#8A7440" : "#D9B45A"
        var houses = "", lamps = ["", "", ""], x = 6.0
        while x < width {
            let wide = Double.random(in: 11...22, using: &random), high = Double.random(in: 8...20, using: &random), top = 27 - high
            houses += S.box(x, top, wide, high, wall, corner: 0.8) + S.box(x, top, wide, 1, edge, corner: 0.5)
            for y in stride(from: top + 3, to: 25, by: 3) { houses += S.box(x - 1.5, y, 1.5, 0.8, pins) + S.box(x + wide, y, 1.5, 0.8, pins) }
            for row in stride(from: top + 2.6, to: 25, by: 3) {
                for place in stride(from: x + 2, to: x + wide - 2.4, by: 3) where Double.random(in: 0...1, using: &random) < 0.6 {
                    lamps[min(2, Int(x / width * 3))] += S.box(place, row, 1.7, 1.5, "WINDOW\(Int.random(in: 0...2, using: &random))", corner: 0.3)
                }
            }
            x += wide + .random(in: 4...11, using: &random)
        }
        backdrop(houses)
        func windows(_ section: Int, _ colors: [String]) -> CALayer {
            backdrop(colors.enumerated().reduce(lamps[section]) { $0.replacingOccurrences(of: "WINDOW\($1.offset)", with: $1.element) })
        }
        let bright = (0..<3).map { windows($0, isDark ? ["#5AD1FF", "#FFD84D", "#5AF2A4"] : ["#3E8BFF", "#FFB02E", "#2EBD7A"]) }
        let alarm = (0..<3).map { isMoving ? windows($0, ["#FF4D5E", "#FF4D5E", "#D92B45"]) : nil }

        // Copper lanes. One leaves the main road and comes back, like a branch in Git.
        let split = width * 0.645, join = width * 0.765, lane = isDark ? "#2F8F7F" : "#7CCBB8"
        var board = S.box(0, 26.6, width, 6, isDark ? "#0F3B40" : "#BFE6DC") + S.line("M0 28.2H\(width)M0 30.6H\(width)", lane, 0.7)
        for x in stride(from: 20.0, to: width, by: 57) { board += S.circle(x, 28.2, 1, pins) + S.circle(x + 24, 30.6, 1, pins) + S.line("M\(x + 30) 28.2L\(x + 33) 30.6", lane, 0.7) }
        backdrop(board + S.line("M\(split) 28.2L\(split + 9) 21H\(join - 9)L\(join) 28.2", isDark ? "#B565F2" : "#C99AF0", 1) + [split, split + 24, join - 24, join].map { S.circle($0, $0 == split || $0 == join ? 28.2 : 21, 1.5, "#D77BFF") }.joined())

        put([Sprites.core], x: core, y: 4)
        put(Sprites.desk, x: desk, y: 3.6, loop: 1.8)
        let steam = put([Sprites.smoke], x: desk - 33, y: 9, size: 0.45)
        follow("position.y", [(0, 0), (2.6, 7)], on: steam, period: 2.6, isAdded: true)
        follow("opacity", [(0, 0), (0.5, 0.8), (2.6, 0)], on: steam, period: 2.6)
        put([Sprites.coffee], x: desk - 33, y: 4)
        return shiftStory(desk: desk, core: core, gates: gates, away: away, branch: (split, join), lights: bright, alarm: alarm)
    }

    private func shiftStory(desk: Double, core: Double, gates: [Double], away: Double, branch: (Double, Double), lights: [CALayer], alarm: [CALayer?]) -> Double {
        let script = Script(self), ground = 3.6, seat = desk - 21, top = 12.6

        // The star lands in the socket and the city wakes up.
        let star = Player(Sprites.starLooks, x: core - 230, y: 44, size: 0.78, turnsAroundMiddle: true)
        star.hold("comet", 0.6)
        star.turn(to: -9, seconds: 0.01)
        star.go(to: core, top, speed: 232 / 1.5, "comet")
        star.turn(to: 0, seconds: 0.1)
        let power = star.clock
        script.burst(power, core, top - 10, "#5AF2FF")
        let gembil = Player(Sprites.gembil(.hoodie), x: desk - 120, y: 46, size: 0.86)
        gembil.hold("fall", 1.4)
        gembil.leap(to: seat, ground, rise: 6, seconds: 1.4, "fall", spins: 1)
        script.puff(gembil.clock - 0.05, seat, ground - 1, ("#8FA4E8", "#DCE4FF"), size: 0.7)
        gembil.hold("cheer", 0.9, rate: 4)
        script.sign("HELLO, WORLD!", power + 1.6, 2.4, desk + 6, 27, height: 6.5)
        gembil.hold("type", 5, rate: 8)

        // A bug smells the power.
        let bug = Player(["run": Sprites.bug, "stand": [Sprites.bug[0]]], x: width + 14, y: ground, size: 1.05, facesRight: false)
        bug.wait(until: 4.6, "run")
        bug.go(to: gates[2] + 24, speed: pace * 1.1, "run", rate: 16)
        bug.hold("stand", 0.5)
        bug.go(to: core + 22, speed: pace * 1.35, "run", rate: 18)
        bug.hold("stand", 0.5)
        script.sign("YUM", bug.clock - 0.5, 0.8, core + 26, 22, height: 7)
        bug.leap(to: core + 8, top + 1, rise: 5, seconds: 0.5, "run")
        let bite = bug.clock
        script.spark(bite, core + 2, top + 5)
        script.spark(bite + 0.5, core + 3, top + 7)
        bug.hold("run", 3.1, rate: 14)
        star.wait(until: bite, "star")

        // Error 500. Coffee first, then the net.
        gembil.wait(until: bite + 0.5, "type", rate: 8)
        gembil.hold("shock", 1)
        script.sign("500", bite + 0.4, 2.6, desk + 6, 27)
        for place in [gates[0], gates[2]] { script.sign("ERROR", bite + 0.8, 2.6, place, 27, height: 6.5) }
        gembil.hold("sip", 1.2)
        gembil.go(to: core - 24, speed: pace * 1.1, "net")
        bug.wait(until: gembil.clock + 0.1, "run", rate: 14)
        gembil.hold("swing", 0.35)
        bug.leap(to: core + 40, ground, rise: 9, seconds: 0.5, "run", spins: 1)

        // One bug becomes two.
        let first = gates[0] - 20
        bug.go(to: first, speed: pace * 1.15, "run", rate: 18)
        gembil.go(to: first - 34, speed: pace * 1.12, "net")
        bug.wait(until: gembil.clock, "stand")
        gembil.hold("swing", 0.4)
        let twice = gembil.clock - 0.2
        bug.wait(until: twice, "stand")
        script.puff(twice, first, ground - 1, ("#FF8A98", "#FFD5DA"), size: 0.9)
        script.sign("x2", twice + 0.2, 1.2, first, 27)
        let twin = Player(["run": Sprites.bug, "stand": [Sprites.bug[0]]], x: first, y: ground, size: 0.9, isShown: false)
        twin.appear(at: first, ground, time: twice + 0.15)
        twin.leap(to: first - 62, ground, rise: 21, seconds: 0.8, "run", spins: -1)
        twin.hold("run", 0.9, rate: 12)
        bug.leap(to: first + 40, ground, rise: 10, seconds: 0.6, "run", spins: 1)
        bug.hold("run", 0.9, rate: 12)
        gembil.hold("shock", 1)
        bug.go(to: gates[1] + 52, speed: pace * 1.05, "run", rate: 18)
        gembil.go(to: gates[1] + 20, speed: pace * 1.12, "net")
        bug.wait(until: gembil.clock + 0.2, "stand")
        gembil.hold("swing", 0.4)
        bug.show(false)
        script.spark(gembil.clock - 0.2, gates[1] + 46, 10)
        script.sign("1/2", gembil.clock, 1, gates[1] + 30, 27, height: 7)
        gembil.hold("caught", 0.7)

        // The other one went back to the star.
        twin.go(to: core + 22, speed: pace, "run", rate: 18)
        twin.leap(to: core + 8, top + 1, rise: 5, seconds: 0.5, "run")
        gembil.go(to: core + 34, speed: pace * 1.35, "net", rate: 15)
        twin.wait(until: gembil.clock + 0.35, "run", rate: 14)
        gembil.leap(to: core + 24, ground, rise: 9, seconds: 0.5, "swing")
        twin.show(false)
        script.spark(gembil.clock - 0.1, core + 8, top + 5)
        let clean = gembil.clock
        gembil.hold("caught", 0.8)
        script.sign("2/2", clean, 1, core + 26, 27, height: 7)

        // Back to work, and out it goes.
        gembil.go(to: seat, speed: pace * 1.2, "run")
        gembil.facesRight = true
        gembil.hold("rage", 1.8, rate: 12)
        let deploy = gembil.clock
        script.sign("DEPLOY!", deploy - 0.2, 1.3, desk + 6, 27, height: 7)
        gembil.hold("shock", 0.4)
        let release = Player(["go": [Sprites.release]], x: desk + 20, y: ground, size: 1, isShown: false)
        release.appear(at: desk + 20, ground, time: deploy)
        release.go(to: branch.0, speed: pace * 1.8, "go")
        release.go(to: branch.0 + 9, ground + 7, speed: pace * 1.4, "go")
        release.go(to: branch.1 - 9, speed: pace * 1.8, "go")
        release.go(to: branch.1, ground, speed: pace * 1.4, "go")
        release.go(to: away, speed: pace * 1.8, "go")
        release.show(false)
        let live = release.clock
        script.burst(live, away, 1, "#5AF2A4")
        script.burst(live + 0.4, away - 26, 4, "#5AD1FF", size: 0.8)
        script.burst(live + 0.8, away + 24, 3, "#FFD84D", size: 0.8)
        gembil.wait(until: live, "blink", rate: 2)
        script.sign("IT WORKS!", live + 0.2, 2.2, desk + 6, 27, height: 7.5)
        gembil.hold("cheer", 2.6, rate: 5)

        // Nobody ordered this door.
        let door = core - 58, opens = gembil.clock
        let portal = Player(["spin": Sprites.portal], x: door, y: 2, isShown: false, turnsAroundMiddle: true)
        portal.grow(to: 0.05, seconds: 0.01)
        portal.appear(at: door, 2, time: opens)
        portal.grow(to: 1.05, seconds: 1)
        portal.hold("spin", 4.4, rate: 9)
        star.wait(until: bite + 0.01, "sad")
        star.wait(until: clean, "sad")
        star.wait(until: opens + 0.9, "star")
        script.sign("!", opens + 0.9, 0.7, core + 4, 27)
        star.turn(to: 1080, seconds: 1.8)
        star.leap(to: core + (door - core) * 0.35, top + 3, rise: 3, seconds: 0.9, "star")
        star.grow(to: 0.05, seconds: 0.9)
        star.leap(to: door, 10, rise: 2, seconds: 0.9, "star")
        star.show(false)
        gembil.hold("shock", 1.5)
        script.sign("NOT AGAIN!", opens + 1.5, 1.4, desk - 4, 27, height: 6.5)
        gembil.go(to: door + (door < core ? -24 : -30), speed: pace * 0.9, "run")
        gembil.wait(until: star.clock + 0.2, "shock")
        gembil.grow(to: 0.05, seconds: 0.9)
        gembil.leap(to: door, 12, rise: 8, seconds: 0.9, "fall", spins: 1)
        gembil.show(false)
        portal.wait(until: gembil.clock + 0.3, "spin", rate: 9)
        portal.grow(to: 0.02, seconds: 0.5)
        portal.hold("spin", 0.5, rate: 9)
        portal.show(false)
        script.puff(portal.clock - 0.1, door, 2, ("#D77BFF", "#F6D9FF"), size: 0.7)
        let gone = star.clock, card = portal.clock + 0.4, period = card + 6.5
        for place in [width * 0.3, width * 0.7] { script.sign("TO BE CONTINUED…", card, 5.4, place, 15, height: 11) }

        // MARK: What the city does meanwhile

        for section in 0..<3 {
            // The light goes out from the star outwards.
            let delay = [0.25, 0, 0.5][section] + 0.1
            follow("opacity", [(0, 0.12), (power + delay, 0.12), (power + delay + 0.5, 1), (bite + delay, 1), (bite + delay + 0.1, 0.1), (bite + delay + 0.2, 0.7), (bite + delay + 0.35, 0.08), (clean + delay, 0.08), (clean + delay + 0.6, 0.6), (live, 0.6), (live + 0.3, 1), (gone, 1), (gone + 0.8, 0.25), (period, 0.25)], on: lights[section], period: period)
            if let red = alarm[section] {
                var pulse = [(0.0, 0.0), (bite + delay + 0.35, 0)], time = bite + delay + 0.7
                while time < clean { pulse += [(time, 1), (min(time + 0.55, clean), 0.35)]; time += 1.1 }
                follow("opacity", pulse + [(clean + 0.4, 0), (period, 0)], on: red, period: period)
            }
        }
        for (index, x) in gates.enumerated() {
            let gate = put([Sprites.check(isMoving ? nil : true)], x: x, y: 2.6)
            guard isMoving, let picture = gate.sublayers?.first, let off = image(Sprites.check(nil), size: 1), let good = image(Sprites.check(true), size: 1), let bad = image(Sprites.check(false), size: 1) else { continue }
            let first = power + 3 + Double(index) * 0.9, passed = deploy + (x - desk - 20) / (pace * 1.8)
            play([off, good, bad, off, good], on: picture, times: [0, first / period, (bite + 0.4 + Double(index) * 0.2) / period, clean / period, passed / period, 1], period: period)
        }
        // Small packets are always on the road, except while the power is out.
        for index in 0..<7 where isMoving {
            let isUpper = index % 2 == 0, seconds = 9 + Double(index * 5 % 7)
            let packet = put([Sprites.packet(["#5AD1FF", "#5AF2A4", "#FFD84D"][index % 3])], x: -10, y: isUpper ? 3 : 0.6)
            cross(packet, seconds: seconds, elapsed: Double(index) * 3.1, isLeftward: !isUpper)
            follow("opacity", [(0, 0), (power + 0.5, 0), (power + 1, 1), (bite, 1), (bite + 0.3, 0), (clean, 0), (clean + 0.6, 1), (gone, 1), (gone + 0.5, 0), (period, 0)], on: packet, period: period)
        }
        perform(portal, period: period)
        perform(release, period: period)
        perform(star, period: period, still: ("star", core, top))
        perform(twin, period: period)
        perform(bug, period: period, still: ("run", core + 34, ground))
        perform(gembil, period: period, still: ("type", seat, ground))
        script.finish(period: period)
        return period
    }
}

extension Sprites {
    static func packet(_ color: String) -> Sprite { Sprite(9, 3, S.box(0, 0.3, 9, 2.4, color, corner: 1.2, 0.3) + S.box(1.6, 0.8, 6.4, 1.4, color, corner: 0.7)) }
    /// The new version, on its way to everybody.
    static let release = Sprite(26, 11, S.path("M14 2L0.4 5.5L14 9Z", "#5AF2FF", 0.4) + S.box(12, 1, 13, 9, "#5AF2FF", corner: 2) + S.box(13, 2, 11, 7, "#123A66", corner: 1.4) + S.line("M17 3.8L15 5.5L17 7.2M20 3.8L22 5.5L20 7.2", "#5AF2A4", 0.9))
}
