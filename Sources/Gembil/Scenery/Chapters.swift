import AppKit

private typealias S = Shape

/// Each chapter returns how long it lasts. The golden star leaves at its end, and enters the next one the same way.
extension Stage {
    /// Fast enough to cross any display in about the same time.
    var pace: Double { max(78, width / 24) }

    // MARK: 1. Winter: the star falls off the Christmas tree

    func winterStory(tree: Double, snowman: Double, hole: Double) -> Double {
        let script = Script(self), treeTop = 19.0, flight = max(88, width / 16)
        let hit = 1.5 + (tree - 36 + 50) / flight

        let santa = Player(["fly": Sprites.santa], x: -50, y: 7.6, size: 0.98)
        santa.hold("fly", 1.5, rate: 11)
        santa.go(to: tree - 36, speed: flight, "fly", rate: 11)
        script.spark(hit, tree, 23)
        santa.turn(to: 9, seconds: 0.25)
        santa.go(to: tree + 10, 10.6, speed: flight, "fly", rate: 11)
        santa.turn(to: -7, seconds: 0.4)
        santa.go(to: tree + 60, 8, speed: flight, "fly", rate: 11)
        santa.turn(to: 0, seconds: 0.5)
        santa.go(to: width + 60, 10, speed: flight, "fly", rate: 11)

        // The star bounces, wakes a snowman and slides over the ice.
        let star = Player(Sprites.starLooks, x: tree, y: treeTop, size: 0.74, isShown: false, turnsAroundMiddle: true)
        star.show(true, seconds: 0.8)
        star.hold("star", hit)
        star.leap(to: tree + 28, 2, rise: 5, seconds: 0.9, "star", spins: 1)
        star.leap(to: tree + 42, 2, rise: 5, seconds: 0.5, "star", spins: 0.5)
        star.roll(to: snowman - 7, speed: pace, radius: 4.4, "star")
        let bump = star.clock
        script.spark(bump, snowman - 4, 9)
        star.leap(to: snowman + 26, 2, rise: 15, seconds: 1.1, "star", spins: 1.5)
        star.leap(to: snowman + 40, 2, rise: 4, seconds: 0.45, "star", spins: 0.5)
        star.roll(to: hole - 20, speed: pace, radius: 4.4, "star")
        star.leap(to: hole, 1.6, rise: 6, seconds: 0.7, "star", spins: 1)
        script.splash(star.clock - 0.05, hole, 1)
        star.show(false)

        let friend = Player(["stand": [Sprites.snowman]], x: snowman, y: 2.4)
        friend.hold("stand", bump)
        friend.turn(to: -14, seconds: 0.2)
        friend.leap(to: snowman, 2.4, rise: 5, seconds: 0.5, "stand", turns: false)
        friend.turn(to: 10, seconds: 0.2)
        friend.hold("stand", 0.3)
        friend.turn(to: 0, seconds: 0.3)
        script.sign("?!", bump + 0.5, 1.3, snowman, 24)

        // Gembil runs after it, slips and turns into a snowball.
        let gembil = Player(Sprites.gembil(.scarf), x: tree + 17, y: 2, size: 0.86, facesRight: false)
        gembil.wait(until: hit, "blink", rate: 2)
        gembil.hold("shock", 0.9)
        script.sign("!", hit, 0.9, tree + 17, 26)
        gembil.facesRight = true
        gembil.hold("shock", 0.4)
        let slip = snowman + (hole - snowman) * 0.36
        // He never gets ahead of the star.
        gembil.go(to: slip, speed: (slip - gembil.x) / (star.across(slip + 40) - gembil.clock), "run")
        script.sign("OOPS", gembil.clock, 0.8, slip + 4, 24, height: 7)
        gembil.leap(to: slip + 16, 2, rise: 7, seconds: 0.6, "fall", spins: 1)
        script.puff(gembil.clock - 0.05, slip + 16, 1, ("#DCEBFF", "#FFFFFF"))
        gembil.show(false)
        let ball = Player(["roll": [Sprites.snowball]], x: slip + 16, y: 1.4, size: 1, isShown: false, turnsAroundMiddle: true)
        ball.grow(to: 0.7, seconds: 0.01)
        ball.appear(at: slip + 16, 1.4, time: gembil.clock)
        let edge = hole - 34
        let rolls = max(2, star.clock + 0.3 - ball.clock)
        ball.grow(to: 1.25, seconds: rolls)
        ball.roll(to: edge, 3.4, speed: (edge - slip - 16) / rolls, radius: 9, "roll")
        ball.show(false)
        script.puff(ball.clock - 0.05, edge, 1, ("#DCEBFF", "#FFFFFF"), size: 1.1)
        gembil.appear(at: edge, 6, time: ball.clock)
        gembil.leap(to: hole - 16, 2, rise: 10, seconds: 0.7, "fall", spins: 1)
        gembil.hold("dizzy", 1.1, rate: 4)
        gembil.hold("stand", 0.7)
        script.sign("...", gembil.clock - 0.7, 0.7, hole - 16, 25)
        gembil.show(false)

        // He puts on his mask and follows.
        let diver = Player(Sprites.gembil(.diver), x: hole - 16, y: 2, size: 0.86, isShown: false)
        diver.appear(at: hole - 16, 2, time: gembil.clock)
        diver.hold("cheer", 0.9, rate: 4)
        diver.leap(to: hole, -6, rise: 17, seconds: 0.95, "fall")
        script.splash(diver.clock - 0.25, hole, 1)
        diver.show(false)
        let period = diver.clock + 3.4

        // A reindeer comes to look.
        let deer = Player(["run": Sprites.reindeer, "stand": [Sprites.reindeer[0]]], x: tree - 70, y: 2.2, size: 0.95)
        deer.wait(until: hit + 2.2, "stand")
        deer.go(to: hole - 30, speed: (hole - tree + 40) / (diver.clock - hit - 3), "run", rate: 12)
        deer.hold("stand", 0.4)
        script.sign("?", deer.clock, 1.6, hole - 24, 25)
        deer.wait(until: period, "stand")

        if isMoving {
            for (index, look) in [("#E5383B", "#FFD84D"), ("#3E8BFF", "#FFFFFF"), ("#2E9E5B", "#FF5A5F")].enumerated() {
                let gift = Player(["fall": [Sprites.gift(look.0, look.1)]], x: tree + 40, y: 14, size: 0.85, isShown: false)
                let drop = tree + [-64.0, 236, 420][index]
                gift.appear(at: drop, 15, time: 1.5 + (drop + 50) / flight)
                gift.go(to: drop + 6, 2.4, speed: 3.4, "fall", turns: false)
                gift.wait(until: period - 2, "fall")
                gift.show(false, seconds: 1)
                perform(gift, period: period)
            }
        }
        perform(friend, period: period, still: ("stand", snowman, 2.4))
        perform(deer, period: period, still: ("run", tree - 62, 2.2))
        perform(santa, period: period, still: ("fly", tree - 34, 8.4))
        perform(star, period: period, still: ("star", tree + 9, 19))
        perform(gembil, period: period, still: ("shock", tree + 20, 2))
        perform(ball, period: period)
        perform(diver, period: period)
        script.finish(period: period)
        return period
    }

    // MARK: 2. Ocean: an octopus finds it first

    func oceanStory() -> Double {
        let script = Script(self), home = width * 0.31, dock = width * 0.2, hide = width * 0.655, whaleX = width * 0.87
        let ink = ("#2A1B4A", "#4A3570")

        let star = Player(Sprites.starLooks, x: width * 0.24, y: 38, size: 0.74, turnsAroundMiddle: true)
        star.hold("star", 0.8)
        for (step, side) in [1.0, -1, 1, -1].enumerated() {
            star.turn(to: 22 * side, seconds: 1)
            star.go(to: width * 0.24 + (home - width * 0.24) * Double(step + 1) / 4, 38 - 6.4 * Double(step + 1), speed: hypot((home - width * 0.24) / 4, 6.4) / 1, "star")
        }
        star.turn(to: 0, seconds: 0.2)
        let caught = star.clock

        let octopus = Player(["swim": Sprites.octopus, "rest": [Sprites.octopus[0]]], x: home, y: 1.4, size: 0.95)
        octopus.wait(until: caught, "swim", rate: 3)
        script.sign("!", caught, 0.8, home + 12, 25)
        octopus.leap(to: home, 1.4, rise: 4, seconds: 0.6, "swim", turns: false)
        octopus.hold("swim", 1.3, rate: 5)

        // Gembil dives to the submarine.
        let diver = Player(Sprites.gembil(.diver), x: width * 0.1, y: 38, size: 0.86)
        diver.hold("swim", 1.4)
        diver.go(to: dock - 40, 12, speed: 24, "swim", rate: 8)
        diver.go(to: dock, 10, speed: 24, "swim", rate: 8)
        diver.show(false, seconds: 0.2)
        let boards = diver.clock
        let submarine = Player(["empty": [Sprites.submarine(hasCaptain: false)[0]], "go": Sprites.submarine(hasCaptain: true)], x: dock, y: 4, size: 0.9)
        submarine.wait(until: boards, "empty")
        submarine.leap(to: dock, 6, rise: 2, seconds: 0.6, "go", rate: 12, turns: false)

        // A burst of ink, and away.
        octopus.wait(until: boards + 0.3, "swim", rate: 5)
        script.puff(octopus.clock, home - 2, 2, ink, size: 1.1)
        func jet(to place: Double, _ height: Double, _ factor: Double) {
            // An octopus swims in pushes.
            let count = max(1, Int(abs(place - octopus.x) / 70)), from = (octopus.x, octopus.y)
            for step in 1...count {
                let part = Double(step) / Double(count)
                octopus.leap(to: from.0 + (place - from.0) * part, from.1 + (height - from.1) * part, rise: step % 2 == 0 ? -2 : 3, seconds: abs(place - from.0) / Double(count) / (pace * factor), "swim", rate: 12)
            }
        }
        jet(to: hide, 9, 1.05)
        octopus.go(to: hide, 0.6, speed: 20, "swim")
        script.puff(octopus.clock - 0.2, hide, 0, ("#C39A63", "#E3C28E"), size: 0.7)
        submarine.go(to: home, 8, speed: pace * 0.8, "go")
        submarine.go(to: hide - 40, 10, speed: pace, "go")
        submarine.go(to: hide + 70, 11, speed: pace * 0.7, "go")
        script.sign("?", submarine.clock, 1.4, hide + 70, 27, height: 7)
        submarine.hold("go", 0.7)
        submarine.facesRight = false
        submarine.hold("go", 0.8)

        // It sneaks away, is seen, and slips past underneath.
        octopus.wait(until: submarine.clock - 1.1, "rest")
        octopus.go(to: hide - 34, 1, speed: 24, "swim", rate: 5)
        script.sign("!!", submarine.clock, 0.8, hide + 60, 27, height: 7)
        submarine.hold("go", 0.3)
        submarine.go(to: hide + 4, 9, speed: pace * 0.9, "go")
        octopus.wait(until: submarine.clock - 0.4, "rest")
        script.puff(octopus.clock + 0.1, hide - 22, 1, ink, size: 1.25)
        octopus.facesRight = true
        octopus.leap(to: hide + 20, 0.4, rise: 0, seconds: 0.6, "swim", rate: 12)
        submarine.go(to: hide - 22, 8, speed: pace * 0.5, "go")
        submarine.hold("go", 0.4)
        submarine.facesRight = true
        submarine.hold("go", 0.3)

        // Neither of them looks where it is going.
        let mouth = whaleX - 25
        jet(to: mouth - 14, 8, 0.95)
        octopus.grow(to: 0.35, seconds: 0.45)
        octopus.go(to: mouth + 6, 5, speed: 46, "swim")
        octopus.show(false)
        submarine.go(to: mouth - 26, 7, speed: pace * 1.15, "go")
        submarine.grow(to: 0.25, seconds: 0.5)
        submarine.go(to: mouth + 6, 7, speed: 64, "go")
        submarine.show(false)
        star.ride(on: octopus, until: octopus.clock - 0.45, dx: 0, dy: 11.6, "star")
        star.grow(to: 0.3, seconds: 0.4)
        star.go(to: mouth + 6, 6, speed: 50, "star", turns: false)
        star.show(false)
        star.grow(to: 1, seconds: 0.01)

        let whale = Player(["swim": [Sprites.whale("#1C5C9C", "#4E8BC4")], "open": [Sprites.whale("#1C5C9C", "#4E8BC4", isOpen: true)]], x: width + 50, y: -0.6, size: 0.95, facesRight: false)
        whale.wait(until: octopus.clock - 7, "swim")
        whale.go(to: whaleX, speed: (width + 50 - whaleX) / 5, "swim")
        whale.wait(until: submarine.clock, "open")
        script.sign("GULP", whale.clock, 1.1, whaleX - 6, 27, height: 8)
        whale.hold("swim", 1.1)
        for side in [4.0, -4, 5, -5, 0] {
            whale.turn(to: side, seconds: 0.25)
            whale.hold("swim", 0.25)
        }
        whale.turn(to: 0, seconds: 0.1)
        let blow = whale.clock, hole = whaleX - 14
        whale.leap(to: whaleX, -0.6, rise: -3, seconds: 0.6, "swim", turns: false)
        whale.hold("open", 0.8)

        // Out they go, up to the land.
        let jetOut = Player(["blow": [Sprites.spout]], x: hole, y: 13, isShown: false)
        jetOut.appear(at: hole, 13, time: blow)
        jetOut.leap(to: hole, 13, rise: 3, seconds: 1.9, "blow")
        jetOut.show(false, seconds: 0.4)
        star.appear(at: hole, 14, time: blow + 0.1)
        star.leap(to: hole - 6, 42, rise: 0, seconds: 0.8, "star", spins: 2)
        diver.appear(at: hole, 14, time: blow + 0.6)
        diver.leap(to: hole + 8, 46, rise: 0, seconds: 1, "fall", spins: 1)
        octopus.grow(to: 1, seconds: 0.2)
        octopus.appear(at: mouth, 5, time: blow + 0.7)
        octopus.leap(to: mouth - 46, 1.2, rise: 9, seconds: 1, "swim", rate: 12, spins: -2, turns: false)
        script.sign("?!", octopus.clock, 1.6, mouth - 46, 25)
        octopus.turn(to: -720, seconds: 0.01)
        octopus.hold("swim", 2, rate: 4)
        let period = octopus.clock + 1.4
        octopus.wait(until: period, "swim", rate: 4)
        whale.go(to: whaleX + 14, speed: 6, "swim", turns: false)

        perform(jetOut, period: period)
        perform(whale, period: period)
        perform(octopus, period: period, still: ("swim", width * 0.52, 7))
        perform(star, period: period, still: ("star", width * 0.52, 18.4))
        perform(diver, period: period)
        let boat = perform(submarine, period: period, still: ("go", width * 0.45, 6))
        if isMoving, let boat {
            for step in 0..<3 {
                let trail = put([Sprites.bubbles], x: 0, y: 0, size: 0.5, in: boat)
                follow("position.x", [(0, 20), (2.1, 20)], on: trail, period: 2.1)
                follow("position.y", [(0, 14), (2.1, 34)], on: trail, period: 2.1, elapsed: Double(step) * 0.7)
                follow("opacity", [(0, 0), (0.2, 1), (2.1, 0)], on: trail, period: 2.1, elapsed: Double(step) * 0.7)
            }
        }
        script.finish(period: period)
        return period
    }

    // MARK: 3. Forest: everybody wants the star

    func forestStory(gate: Double) -> Double {
        let script = Script(self), ground = 2.0, log = width * 0.335, perch = width * 0.63, landing = width * 0.12

        // First the star falls from the sky, then Gembil.
        let star = Player(Sprites.starLooks, x: landing + 10, y: 42, size: 0.74, turnsAroundMiddle: true)
        star.hold("star", 0.6)
        star.leap(to: landing + 40, 1.6, rise: 4, seconds: 0.9, "star", spins: 1)
        star.leap(to: landing + 62, 1.6, rise: 8, seconds: 0.7, "star", spins: 1)
        star.leap(to: landing + 72, 1.6, rise: 3, seconds: 0.4, "star")
        let gembil = Player(Sprites.gembil(.explorer), x: landing - 20, y: 44, size: 0.86)
        gembil.hold("fall", 1.5)
        gembil.leap(to: landing, ground, rise: 2, seconds: 0.9, "fall", spins: 1)
        script.puff(gembil.clock - 0.05, landing, 0, ("#BFE3A8", "#E8F7D8"), size: 0.8)
        gembil.hold("dizzy", 1.6, rate: 4)

        // The fox is quicker.
        let fox = Player(["run": Sprites.fox, "stand": [Sprites.fox[0]]], x: landing + 150, y: 1.4, size: 1.05, facesRight: false)
        fox.hold("stand", 2)
        fox.go(to: landing + 84, speed: 30, "run", rate: 10)
        script.sign("!", fox.clock, 0.8, landing + 88, 24)
        fox.hold("stand", 0.7)
        let taken = fox.clock
        fox.facesRight = true
        gembil.wait(until: taken - 0.2, "stand")
        script.sign("HEY!", gembil.clock, 0.9, landing, 25, height: 7)
        gembil.hold("shock", 0.8)
        fox.go(to: log - 24, speed: pace, "run", rate: 14)
        fox.leap(to: log + 24, 1.4, rise: 17, seconds: 48 / pace, "run", rate: 14)
        fox.go(to: perch, speed: pace, "run", rate: 14)
        fox.hold("stand", 0.5)
        gembil.go(to: perch - 58, speed: pace * 0.97, "run")

        // A rabbit and a deer join in.
        let rabbit = Player(["run": Sprites.rabbit, "stand": [Sprites.rabbit[0]]], x: log + 50, y: 1.4)
        rabbit.wait(until: fox.across(log + 50) + 0.15, "stand")
        script.sign("!", rabbit.clock - 0.1, 0.6, log + 50, 23, height: 7)
        rabbit.leap(to: log + 50, 1.4, rise: 8, seconds: 0.4, "stand")
        rabbit.wait(until: gembil.across(log + 50) + 0.35, "stand")
        rabbit.go(to: perch - 84, speed: pace * 0.97, "run", rate: 15)
        let deer = Player(["run": Sprites.forestDeer, "stand": [Sprites.forestDeer[0]]], x: log + 78, y: 2.2, size: 1.05)
        deer.wait(until: rabbit.across(log + 78) + 0.4, "stand")
        deer.go(to: perch - 58, speed: pace * 0.97, "run", rate: 13)

        // Three birds take the star from the fox.
        let snatch = fox.clock
        script.sign("?", snatch + 0.7, 1.2, perch + 4, 24)
        fox.hold("stand", 0.3)
        fox.leap(to: perch + 16, 1.4, rise: 12, seconds: 0.7, "run", rate: 10)
        fox.hold("stand", 0.9)
        fox.go(to: gate - 62, speed: pace * 0.8, "run", rate: 13)
        let birds = [(0.0, 0.0), (-13, 5), (-14, -4)].map { dx, dy in
            let bird = Player(["fly": Sprites.bird("#FF6B5B", "#D9443A")], x: perch + 150 + dx, y: 42 + dy, size: 0.85, facesRight: false)
            bird.wait(until: snatch - 1.7, "fly", rate: 16)
            bird.go(to: perch + 10 + dx * 0.6, 12 + dy * 0.6, speed: hypot(140, 30) / 1.7, "fly", rate: 16)
            // The star is heavy for them.
            bird.leap(to: perch + 40 + dx, 17 + dy, rise: 2, seconds: 0.9, "fly", rate: 20)
            let count = 6
            for step in 1...count {
                bird.leap(to: perch + 40 + (gate - 40 - perch - 40) * Double(step) / Double(count) + dx, 17 + dy * 0.8, rise: step % 2 == 0 ? 3 : -4, seconds: (gate - perch - 80) / Double(count) / (pace * 0.72), "fly", rate: 18)
            }
            return bird
        }
        let dropped = birds[0].clock
        for (index, bird) in birds.enumerated() { bird.go(to: width + 30, [44.0, 50, 38][index], speed: pace * 1.2, "fly", rate: 14) }

        star.wait(until: taken, "star")
        star.ride(on: fox, until: snatch, dx: 13, dy: 3, "star", turns: false)
        star.ride(on: birds[0], until: dropped, dx: 2, dy: -7, "star", turns: false)
        star.leap(to: gate - 18, 1.6, rise: 0, seconds: 0.6, "star", spins: 1)
        star.leap(to: gate + 6, 1.6, rise: 8, seconds: 0.8, "star", spins: 1)
        star.roll(to: width + 14, speed: pace * 0.7, radius: 4.4, "star")

        // Gembil goes on with four legs.
        gembil.wait(until: max(deer.clock, snatch + 0.5), "stand")
        deer.wait(until: gembil.clock + 0.55, "stand")
        gembil.facesRight = true
        gembil.leap(to: perch - 60, 11, rise: 10, seconds: 0.55, "fall", turns: false)
        script.sign("GO!", gembil.clock, 0.8, perch - 56, 27, height: 7)
        deer.hold("stand", 0.2)
        let arrives = max(dropped + 1.1, deer.clock + (gate - 30 - deer.x) / (pace * 1.2))
        deer.go(to: gate - 30, speed: (gate - 30 - deer.x) / (arrives - deer.clock), "run", rate: 16)
        gembil.ride(on: deer, until: deer.clock, dx: -2, dy: 8.8, "ride")
        deer.turn(to: 8, seconds: 0.15)
        deer.hold("stand", 0.2)
        deer.turn(to: 0, seconds: 0.4)
        gembil.leap(to: width + 30, 6, rise: 14, seconds: 1.4, "fall", spins: 2)
        rabbit.wait(until: deer.clock - 6, "stand")
        rabbit.go(to: gate - 52, speed: pace * 0.8, "run", rate: 15)
        let period = max(gembil.clock, rabbit.clock, fox.clock) + 2.6
        script.sign("?", period - 2.4, 1.2, gate - 46, 24)
        for animal in [fox, rabbit, deer] { animal.wait(until: period, "stand") }

        perform(deer, period: period, still: ("run", width * 0.32, 2.2))
        perform(gembil, period: period, still: ("ride", width * 0.32 - 2, 11))
        perform(rabbit, period: period, still: ("run", width * 0.295, 1.4))
        put([Sprites.hollowLog], x: log, y: 1.2)
        perform(fox, period: period, still: ("run", width * 0.36, 9))
        for (index, bird) in birds.enumerated() { perform(bird, period: period, still: ("fly", width * 0.4 + Double(index) * 9, 18 + Double(index % 2) * 5)) }
        perform(star, period: period, still: ("star", width * 0.36 + 13, 12))
        script.finish(period: period)
        return period
    }
}
