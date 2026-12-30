import AppKit

/// Writes down what one person does, second by second, so it can be played by the window server.
private final class Actor {
    struct Look: Hashable { var pose: Fighter.Pose, facesRight: Bool, hasStar: Bool }
    let fighter: Fighter
    private(set) var clock = 0.0
    private(set) var x, y: Double
    var facesRight: Bool
    var hasStar = false
    private(set) var looks: [(Double, Look)] = []
    private(set) var across: [(Double, Double)], up: [(Double, Double)], shown: [(Double, Double)]

    init(_ fighter: Fighter, x: Double, y: Double, facesRight: Bool, isShown: Bool = true) {
        (self.fighter, self.x, self.y, self.facesRight) = (fighter, x, y, facesRight)
        (across, up, shown) = ([(0, x)], [(0, y)], [(0, isShown ? 1 : 0)])
    }

    private func pose(_ poses: [Fighter.Pose], until end: Double, rate: Double) {
        var time = clock, index = 0
        while time < end - 0.001 {
            looks.append((time, Look(pose: poses[index % poses.count], facesRight: facesRight, hasStar: hasStar)))
            if poses.count == 1 { break }
            time += 1 / rate
            index += 1
        }
    }

    func hold(_ poses: Fighter.Pose..., seconds: Double, rate: Double = 4, by distance: Double = 0) {
        pose(poses, until: clock + seconds, rate: rate)
        clock += seconds
        x += distance
        across.append((clock, x))
        up.append((clock, y))
    }

    func wait(until time: Double, _ poses: Fighter.Pose..., rate: Double = 3) {
        guard time > clock else { return }
        pose(poses, until: time, rate: rate)
        clock = time
        across.append((clock, x))
        up.append((clock, y))
    }

    func go(to place: Double, speed: Double, _ poses: [Fighter.Pose] = Fighter.Pose.run, rate: Double = 11) {
        facesRight = place > x
        let end = clock + abs(place - x) / speed
        pose(poses, until: end, rate: rate)
        (clock, x) = (end, place)
        across.append((clock, x))
        up.append((clock, y))
    }

    func jump(to place: Double, speed: Double, height: Double, landing: Double? = nil, seconds: Double? = nil) {
        if place != x { facesRight = place > x }
        let time = seconds ?? abs(place - x) / speed, end = landing ?? y
        pose([.jump], until: clock + time, rate: 1)
        for step in 1...8 {
            let part = Double(step) / 8
            up.append((clock + time * part, y + (end - y) * part + 4 * height * part * (1 - part)))
        }
        (clock, x, y) = (clock + time, place, end)
        across.append((clock, x))
    }

    func show(_ isShown: Bool) {
        shown.append((clock, shown.last!.1))
        shown.append((clock + 0.01, isShown ? 1 : 0))
    }

    /// Moves without being seen.
    func appear(at place: Double, _ height: Double, at time: Double) {
        across += [(time - 0.02, x), (time - 0.01, place)]
        up += [(time - 0.02, y), (time - 0.01, height)]
        (clock, x, y) = (time, place, height)
        show(true)
    }
}

extension Stage {
    /// A short film for two: a ninja steals the golden star, the hero runs after, and Gembil rolls over both of them.
    func chase(ground: Double, roof: ClosedRange<Double>, roofHeight: Double, crates: Double) -> Double {
        let size = 0.8, speed = max(78, width / 24)
        let temple = width * 0.36, home = temple - 38, taunt = temple + 82
        let hero = Actor(.hero, x: home, y: ground, facesRight: true), ninja = Actor(.ninja, x: temple + 40, y: 34, facesRight: false)
        var sparks: [(Double, Double, Double)] = [], puffs: [(Double, Double, Double)] = [], signs: [(String, Double, Double, Double, Double)] = []

        // The star comes through the gate, and Gembil promises to look after it.
        let guardPlace = temple + 27, rest = ground + 5.4
        let star = Player(Sprites.starLooks, x: -10, y: 16, size: 0.7, turnsAroundMiddle: true)
        let gembil = Player(Sprites.gembil(.robe).merging(["guard": [Sprites.guardian(isAwake: false)]]) { $1 }, x: -20, y: ground, size: 0.86)
        star.hold("star", 0.3)
        star.leap(to: width * 0.08, ground - 0.4, rise: 2, seconds: 0.9, "star", spins: 1)
        star.leap(to: width * 0.15, ground - 0.4, rise: 12, seconds: 1, "star", spins: 1)
        star.roll(to: temple - 30, speed: pace * 1.5, radius: 4.2, "star")
        star.leap(to: temple, rest, rise: 10, seconds: 0.8, "star", spins: 1)
        star.turn(to: (star.lastAngle / 360).rounded() * 360, seconds: 0.2)
        gembil.hold("run", 1)
        gembil.go(to: guardPlace, speed: pace * 1.7, "run", rate: 14)
        gembil.facesRight = false
        gembil.hold("cheer", 1, rate: 4)
        gembil.facesRight = true
        gembil.hold("stand", 0.4)
        gembil.hold("guard", 0.8)

        // The theft.
        ninja.hold(.jump, seconds: gembil.clock)
        ninja.jump(to: temple + 34, speed: 1, height: 0, landing: ground, seconds: 0.4)
        ninja.hold(.crouch, seconds: 0.6)
        ninja.go(to: temple + 8, speed: 14, Fighter.Pose.sneak, rate: 3)
        ninja.hold(.sneak2, seconds: 0.4)
        ninja.hold(.punch, seconds: 0.35)
        let stolen = ninja.clock
        ninja.hasStar = true
        ninja.hold(.sneak2, seconds: 0.5)
        ninja.facesRight = true
        ninja.hold(.sneak1, .sneak2, seconds: 0.7, rate: 3, by: 5)
        hero.wait(until: ninja.clock - 0.3, .sit)
        signs.append(("!", home, hero.clock, hero.clock + 0.9, 25))
        hero.hold(.crouch, seconds: 0.2)
        hero.hold(.ready, seconds: 0.5)

        // Over the crates and up to the roof.
        ninja.go(to: crates - 15, speed: speed)
        ninja.jump(to: crates + 15, speed: speed, height: 9)
        ninja.go(to: roof.lowerBound - 14, speed: speed)
        ninja.jump(to: roof.lowerBound + 9, speed: speed * 0.8, height: 5, landing: roofHeight)
        hero.go(to: crates - 15, speed: speed * 1.03)
        hero.jump(to: crates + 15, speed: speed, height: 9)
        hero.go(to: roof.lowerBound - 14, speed: speed * 1.03)
        hero.jump(to: roof.lowerBound + 9, speed: speed * 0.8, height: 5, landing: roofHeight)
        let middle = (roof.lowerBound + roof.upperBound) / 2
        ninja.go(to: middle + 30, speed: speed)

        // A throwing star misses, and they fight.
        ninja.facesRight = false
        ninja.wait(until: hero.clock - 0.1, .ready, .step)
        let thrown = ninja.clock + 0.1, starFrom = ninja.x - 9
        ninja.hold(.punch, seconds: 0.4)
        hero.hold(.crouch, seconds: 0.7)
        hero.go(to: middle + 12, speed: speed * 0.8)
        ninja.wait(until: hero.clock, .ready, .step)
        func hit(_ x: Double, _ y: Double) { sparks.append((hero.clock + 0.05, x, y)) }
        hit(middle + 22, roofHeight + 13); hero.hold(.punch, seconds: 0.35, by: 3); ninja.hold(.block, seconds: 0.35, by: 1)
        hit(middle + 22, roofHeight + 11); hero.hold(.block, seconds: 0.4, by: -2); ninja.hold(.kick, seconds: 0.4, by: -2)
        hero.hold(.ready, seconds: 0.25); ninja.hold(.ready, seconds: 0.25)
        hit(middle + 21, roofHeight + 15); hero.hold(.highKick, seconds: 0.4, by: 2); ninja.hold(.block, seconds: 0.4, by: 2)
        hit(middle + 20, roofHeight + 13); hero.hold(.hit, seconds: 0.4, by: -6); ninja.hold(.punch, seconds: 0.4, by: -3)
        hero.hold(.ready, seconds: 0.3); ninja.hold(.ready, seconds: 0.3)
        hero.hold(.flyingKick, seconds: 0.45, by: 8)
        ninja.hold(.crouch, seconds: 0.2)

        // Gone in smoke, and back on the other side.
        puffs.append((ninja.clock - 0.05, ninja.x, ninja.y))
        ninja.show(false)
        hero.facesRight = true
        hero.hold(.ready, seconds: 0.5)
        signs.append(("?", hero.x - 11, hero.clock, hero.clock + 1, 29))
        hero.facesRight = false
        hero.hold(.ready, seconds: 0.5)
        hero.facesRight = true
        hero.hold(.ready, seconds: 0.5)
        let returns = hero.clock - 0.4
        puffs.append((returns, taunt, ground))
        ninja.facesRight = true
        ninja.appear(at: taunt, ground, at: returns + 0.15)
        signs.append(("HA HA", taunt, returns + 0.6, returns + 2.4, 28))
        hero.go(to: roof.lowerBound + 6, speed: speed)
        hero.jump(to: roof.lowerBound - 18, speed: speed * 0.8, height: 3, landing: ground)
        hero.go(to: crates + 15, speed: speed * 1.1)
        hero.jump(to: crates - 15, speed: speed, height: 9)
        hero.go(to: taunt + 26, speed: speed * 1.1)
        ninja.wait(until: hero.clock, .laugh1, .laugh2, rate: 5)

        // A second round, with the ninja on the run again.
        hit(taunt + 9, ground + 13); hero.hold(.flyingKick, seconds: 0.4, by: -10); ninja.hold(.block, seconds: 0.4, by: -2)
        hit(taunt + 8, ground + 12); hero.hold(.hit, seconds: 0.35, by: 4); ninja.hold(.uppercut, seconds: 0.35, by: 2)
        hero.hold(.ready, seconds: 0.25); ninja.hold(.ready, seconds: 0.25)
        hit(taunt + 9, ground + 14); hero.hold(.punch, seconds: 0.35, by: -4); ninja.hold(.hit, seconds: 0.35, by: -5)
        hero.hold(.step, seconds: 0.2)
        ninja.go(to: -30, speed: speed * 1.05)
        hero.go(to: -30, speed: speed * 1.05)

        // Something bigger comes back with them.
        let alarm = stolen + 1
        gembil.wait(until: alarm, "guard")
        signs.append(("!!", guardPlace, alarm, alarm + 1.2, 27))
        gembil.hold("shock", 1.2)
        gembil.go(to: -24, speed: pace * 0.8, "run")
        let turn = hero.clock + 0.6, rush = speed * 1.15, fuse = width * 0.93
        ninja.appear(at: -30, ground, at: turn + 0.35)
        hero.appear(at: -30, ground, at: turn)
        hero.go(to: fuse - 8, speed: rush, Fighter.Pose.panic, rate: 13)
        ninja.go(to: fuse - 34, speed: rush, Fighter.Pose.panic, rate: 13)
        let ball = Player(["roll": [Sprites.hamsterBall]], x: -92, y: ground - 0.4)
        ball.hold("roll", turn)
        ball.go(to: fuse - 66, speed: rush, "roll", rate: 1)
        ball.show(false)
        puffs.append((ball.clock - 0.05, fuse - 66, ground))

        // The ninja stumbles, and the star gets stuck on a firework.
        let tip = ground + 14.6
        ninja.hasStar = false
        let lost = ninja.clock
        ninja.hold(.hit, seconds: 0.5, by: 6)
        ninja.hold(.crouch, seconds: 0.9)
        star.wait(until: stolen, "star")
        star.show(false)
        star.appear(at: fuse - 34, ground + 9, time: lost)
        star.leap(to: fuse, tip, rise: 8, seconds: 0.7, "star", spins: 1)
        sparks.append((star.clock, fuse, tip + 4))
        hero.jump(to: fuse + 22, speed: speed, height: 13)
        hero.facesRight = false
        signs.append(("?!", fuse + 22, hero.clock + 0.2, hero.clock + 1.3, 27))
        let rocket = Player(["wait": [Sprites.firework], "lit": Sprites.fireworkLit], x: fuse, y: ground, size: 0.95)
        gembil.appear(at: fuse - 66, ground, time: ball.clock)
        gembil.hold("stand", 0.3)
        gembil.go(to: fuse - 24, speed: pace, "run")
        gembil.leap(to: fuse - 6, ground + 1, rise: 7, seconds: 0.5, "fall")
        signs.append(("GOT IT!", fuse - 30, gembil.clock, gembil.clock + 0.6, 27))
        gembil.hold("cheer", 0.6)
        rocket.wait(until: gembil.clock, "wait")
        signs.append(("!?", fuse - 14, gembil.clock, gembil.clock + 0.9, 27))
        puffs.append((gembil.clock + 0.75, fuse, ground - 1))
        rocket.hold("lit", 0.9, rate: 14)
        let launch = rocket.clock
        for (part, height) in [(0.3, 2.0), (0.3, 8), (0.3, 18), (0.3, 32)] { rocket.go(to: fuse, ground + height, speed: abs(ground + height - rocket.y) / part, "lit", rate: 14) }
        gembil.ride(on: rocket, until: rocket.clock, dx: -6, dy: 1, "shock", turns: false)
        star.ride(on: rocket, until: rocket.clock, dx: 0, dy: 14.6, "star", turns: false)

        // Fireworks for everybody. The two make peace.
        hero.wait(until: launch + 1, .crouch)
        ninja.wait(until: launch + 1, .crouch)
        hero.hold(.win, seconds: 1.5)
        ninja.hold(.win, seconds: 1.5)
        hero.hold(.ready, seconds: 0.4)
        ninja.hold(.ready, seconds: 0.4)
        hero.hold(.bow, seconds: 1)
        ninja.hold(.bow, seconds: 1)
        let period = hero.clock + 1.8
        hero.wait(until: period, .ready)
        ninja.wait(until: period, .ready)

        // MARK: What it looks like

        /// Visible only between two moments.
        func flash(_ layer: CALayer, _ from: Double, _ to: Double) {
            follow("opacity", [(0, 0), (from, 0), (from + 0.05, 1), (to - 0.05, 1), (to, 0), (period, 0)], on: layer, period: period)
        }

        twinkle(put([Sprites.shine], x: temple, y: ground + 3.4), from: 0.3, seconds: 2)
        perform(rocket, period: period, still: ("wait", fuse, ground))
        perform(star, period: period)
        perform(gembil, period: period, still: ("shock", guardPlace + 2, ground))
        if let holder = perform(ball, period: period) {
            // The shell rolls while Gembil stays upright inside.
            let shell = put([Sprites.ballShell], x: 12, y: 0, in: holder)
            shell.anchorPoint = CGPoint(x: 0.5, y: 0.5)
            shell.position = CGPoint(x: 12, y: 12)
            let rolls = (ball.clock - turn) / 1.1
            follow("transform.rotation.z", [(0, 0), (turn, 0), (ball.clock, -2 * .pi * rolls), (period, -2 * .pi * rolls)], on: shell, period: period)
        }
        if isMoving {
            for step in 0..<3 {
                let dream = label("z", color: .white, x: guardPlace + 7 + Double(step) * 3.4, y: 20 + Double(step) * 3, height: 4 + Double(step)), sleeps = alarm - 4.4
                follow("opacity", [(0, 0), (sleeps, 0), (sleeps + 0.5, 0.9), (alarm, 0.9), (alarm + 0.05, 0), (period, 0)], on: dream, period: period)
            }
        } else {
            _ = label("!!", color: Self.signColor, x: guardPlace, y: 26, height: 9)
        }

        for (actor, stillX, isHero) in [(ninja, temple + 6.0, false), (hero, temple - 22, true)] {
            let layer = put([actor.fighter.sprite(isHero ? .run1 : .run3, hasStar: !isHero)], x: stillX, y: ground, size: size)
            guard isMoving, let picture = layer.sublayers?.first else { continue }
            var pictures: [Actor.Look: CGImage] = [:]
            for look in Set(actor.looks.map(\.1)) { pictures[look] = image(actor.fighter.sprite(look.pose, facesRight: look.facesRight, hasStar: look.hasStar), size: size) }
            play(actor.looks.compactMap { pictures[$0.1] }, on: picture, times: actor.looks.map { $0.0 / period } + [1], period: period)
            follow("position.x", actor.across + [(period, actor.x)], on: layer, period: period)
            follow("position.y", actor.up + [(period, actor.y)], on: layer, period: period)
            follow("opacity", actor.shown + [(period, actor.shown.last!.1)], on: layer, period: period)
        }
        guard isMoving else { return period }

        let blade = put([Sprites.throwingStar], x: starFrom, y: roofHeight + 11)
        flash(blade, thrown, thrown + 0.7)
        follow("position.x", [(0, starFrom), (thrown, starFrom), (thrown + 0.7, starFrom - 90), (period, starFrom - 90)], on: blade, period: period)
        follow("transform.rotation.z", [(0, 0), (0.25, 2 * .pi)], on: blade, period: 0.25)
        for (time, x, y) in sparks { flash(put([Sprites.spark], x: x, y: y - 5, size: 0.68), time, time + 0.28) }
        for (time, x, y) in puffs {
            let puff = put([Sprites.puff], x: x, y: y - 1)
            follow("opacity", [(0, 0), (time, 0), (time + 0.06, 1), (time + 0.5, 0.9), (time + 1.1, 0), (period, 0)], on: puff, period: period)
            follow("transform.scale", [(0, 0.3), (time, 0.3), (time + 0.2, 1), (time + 1.1, 1.25), (period, 1.25)], on: puff, period: period)
        }
        for (text, x, from, to, y) in signs { flash(label(text, color: Self.signColor, x: x, y: min(y, 27), height: text.count > 2 ? 6.5 : 9), from, to) }
        let script = Script(self)
        for (index, color) in ["#FF6B8A", "#5AD1FF", "#FFD84D", "#7BE07B", "#D77BFF"].enumerated() {
            script.burst(launch + 1.2 + Double(index) * 0.55, fuse + [-20.0, 24, -58, 4, -96][index], [4.0, 1, 2, 5, 3][index], color, size: 0.9)
        }
        script.finish(period: period)
        return period
    }
}
