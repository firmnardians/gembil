import Foundation

/// Gembil on two legs, who runs through every chapter in other clothes.
enum Outfit { case scarf, diver, explorer, robe, suit, hoodie }

extension Sprites {
    private struct Body {
        /// Degrees: zero points down, 90 forward and 180 up.
        var legs = (4.0, -4.0), arms = (35.0, -20.0), lift = 0.0, lean = 0.0
        var eyes = Eyes.open, isMouthOpen = false
        enum Eyes { case open, wide, closed, angry }
    }

    /// Looks for a player: run, stand, shock, cheer, fall, sleep, sit, type, dizzy and swim.
    static func gembil(_ outfit: Outfit) -> [String: [Sprite]] {
        func one(_ body: Body, _ extra: String = "") -> Sprite { gembil(body, outfit, extra) }
        let run = steps.map { phase in
            let swing = sin(phase * 2 * .pi)
            return one(Body(legs: (swing * 62, -swing * 62), arms: (-swing * 70 + 20, swing * 70 + 20), lift: abs(cos(phase * 2 * .pi)) * 1.3, lean: 10, isMouthOpen: true))
        }
        let swim = steps.map { phase in
            let kick = sin(phase * 2 * .pi)
            return one(Body(legs: (kick * 30 - 30, -kick * 30 - 30), arms: (90 + kick * 60, 90 - kick * 60), lift: 3, lean: 34))
        }
        return ["run": run, "swim": swim, "stand": [one(Body())], "blink": [one(Body()), one(Body()), one(Body()), one(Body(eyes: .closed))],
                "shock": [one(Body(arms: (130, -130), lift: 0.8, eyes: .wide, isMouthOpen: true))],
                "cheer": [one(Body(arms: (165, -165), isMouthOpen: true)), one(Body(legs: (24, -24), arms: (145, -145), lift: 2.4, isMouthOpen: true))],
                "fall": [one(Body(legs: (50, -50), arms: (150, -140), eyes: .wide, isMouthOpen: true)), one(Body(legs: (20, -70), arms: (120, -165), eyes: .wide, isMouthOpen: true))],
                "sleep": [one(Body(legs: (75, 60), arms: (30, 10), eyes: .closed))],
                "dizzy": [one(Body(legs: (75, 60), arms: (50, -30), lean: -6, eyes: .closed, isMouthOpen: true)), one(Body(legs: (75, 60), arms: (50, -30), lean: 8, eyes: .closed, isMouthOpen: true))],
                "ride": [one(Body(legs: (60, 30), arms: (70, 60), lean: 6, isMouthOpen: true))],
                "type": [one(Body(legs: (70, 60), arms: (70, 92), lean: 6)), one(Body(legs: (70, 60), arms: (92, 70), lean: 6))],
                "rage": [one(Body(legs: (70, 60), arms: (62, 100), lean: 12, eyes: .angry)), one(Body(legs: (70, 60), arms: (100, 62), lean: 12, eyes: .angry))],
                "sip": [one(Body(legs: (70, 60), arms: (118, -10), lean: -8, eyes: .closed), S.box(16.4, 7.6, 3, 3.4, "#FFFFFF", corner: 0.6) + S.box(16.4, 8.6, 3, 1, "#C4252E"))],
                "net": steps.map { phase in
                    let swing = sin(phase * 2 * .pi)
                    return one(Body(legs: (swing * 62, -swing * 62), arms: (135, swing * 50), lift: abs(cos(phase * 2 * .pi)) * 1.3, lean: 10, eyes: .angry), net(16, 8, 26, 3))
                },
                "swing": [one(Body(legs: (50, -40), arms: (80, -40), lean: 20, eyes: .angry), net(16, 13, 25, 16))],
                "caught": [one(Body(arms: (140, -20), isMouthOpen: true), net(16, 8, 24, 3) + "<g transform=\"translate(20 0.6) scale(0.55)\">\(bugShapes(0))</g>")]]
    }

    private static func net(_ x: Double, _ y: Double, _ toX: Double, _ toY: Double) -> String {
        S.line("M\(x) \(y)L\(toX - 2.6) \(toY)", "#C98A5E", 1) + S.oval(toX, toY, 3.4, 2.9, "#FFFFFF", 0.35)
            + "<ellipse cx=\"\(toX)\" cy=\"\(toY)\" rx=\"3.4\" ry=\"2.9\" fill=\"none\" stroke=\"#E8F4FF\" stroke-width=\"0.8\"/>" + S.line("M\(toX - 2) \(toY - 2)L\(toX + 2) \(toY + 2)M\(toX + 2) \(toY - 2)L\(toX - 2) \(toY + 2)", "#E8F4FF", 0.35)
    }

    /// 32 units wide to leave room for the net, with the feet in the middle.
    private static func gembil(_ body: Body, _ outfit: Outfit, _ extra: String) -> Sprite {
        let fur = "#FFC247", deep = "#F5A623", cream = "#FFF3DA"
        let cloth: String? = switch outfit { case .suit: "#F4F6FF"; case .hoodie: "#5D6BE8"; case .robe: "#C4252E"; default: nil }
        func end(_ x: Double, _ y: Double, _ angle: Double, _ length: Double) -> (Double, Double) { (x + sin(angle * .pi / 180) * length, y + cos(angle * .pi / 180) * length) }
        func leg(_ x: Double, _ angle: Double, _ color: String) -> String {
            let foot = end(x, 16.6, angle, 2.6)
            return S.line("M\(x) 16.6L\(foot.0) \(foot.1)", cloth ?? color, 2.3) + S.oval(foot.0 + 0.7, foot.1 + 0.1, 1.6, 0.9, outfit == .suit ? "#AEB6D6" : "#FF9FA0")
        }
        func arm(_ x: Double, _ angle: Double, _ color: String) -> String {
            let hand = end(x, 12.8, angle, 4)
            return S.line("M\(x) 12.8L\(hand.0) \(hand.1)", cloth ?? color, 2) + S.circle(hand.0, hand.1, 1.05, outfit == .suit ? "#AEB6D6" : cream)
        }
        let (hx, hy, r) = (17.0, 7.2, 5.2)
        var behind = "", front = "", hat = ""
        switch outfit {
        case .scarf:
            behind = S.line("M13.4 12Q10.6 \(10.6 + body.lift) 8.6 \(12 - body.lift * 1.6)", "#E5383B", 1.8)
            front = S.line("M12.8 11.6Q16.4 13.8 20.4 11.6", "#E5383B", 1.9)
            hat = S.path("M11.8 5Q12 -0.4 17 -0.2Q22 0 22.2 5Q17 3.2 11.8 5Z", "#E5383B") + S.line("M12 5Q17 3 22 5", "#FFFFFF", 1.5) + S.circle(16.4, -0.2, 1.3, "#FFFFFF")
        case .diver:
            hat = S.line("M12.4 8V0.6", "#FF8A2B", 1.1) + S.box(13.4, 4.4, 9, 4.6, "#FF8A2B", corner: 2) + S.box(14.2, 5.1, 7.4, 3.2, "#BFEFFF", corner: 1.4)
                + S.circle(16.2, 6.8, 0.8, "#3A1F05") + S.circle(20, 6.8, 0.8, "#3A1F05")
        case .explorer:
            hat = S.path("M12.6 3.8Q13 -0.8 17 -0.8Q21 -0.8 21.4 3.8Z", "#3F8F4F") + S.box(10.6, 3.2, 13, 1.3, "#2F6E3C", corner: 0.6) + S.line("M13 2.6L10.6 -0.4", "#FF6B5B", 1)
        case .robe:
            front = S.box(10.8, 14.2, 9.4, 1.2, "#FFD25E")
            hat = S.path("M10.8 4.4Q17 -2.4 23.2 4.4Q17 2.6 10.8 4.4Z", "#8A2430") + S.circle(17, 0.6, 0.9, "#FFD25E")
        case .suit:
            behind = S.box(8.6, 10, 4, 6.6, "#AEB6D6", corner: 1.2)
            front = S.box(14.6, 13, 3.4, 2, "#5B6BA8", corner: 0.5)
            hat = S.circle(hx, hy, 6.6, "#BFEAFF", 0.25) + "<circle cx=\"\(hx)\" cy=\"\(hy)\" r=\"6.5\" fill=\"none\" stroke=\"#F4F6FF\" stroke-width=\"1\"/>" + S.line("M13.2 4.4Q14.4 2.6 16.2 2.2", "#FFFFFF", 0.8)
        case .hoodie:
            behind = S.circle(hx - 1.4, hy + 0.6, 6.1, "#3F4BC0")
            front = S.line("M15.6 11.6V14M18 11.6V14", "#FFFFFF", 0.5)
            // Headphones and round glasses.
            hat = S.line("M12 6.6Q12.4 0.8 17 0.8Q21.6 0.8 22 6.6", "#26304F", 1.2) + S.box(10.8, 5, 2.2, 4, "#FF5DA2", corner: 1)
                + "<g fill=\"none\" stroke=\"#26304F\" stroke-width=\"0.6\"><circle cx=\"16\" cy=\"6.8\" r=\"1.6\"/><circle cx=\"20.2\" cy=\"6.8\" r=\"1.6\"/></g>"
        }
        let eyes: String
        switch body.eyes {
        case .open: eyes = S.circle(16, 6.8, 0.9, "#3A1F05") + S.circle(20.2, 6.8, 0.9, "#3A1F05") + S.circle(16.3, 6.5, 0.28, "#FFFFFF") + S.circle(20.5, 6.5, 0.28, "#FFFFFF")
        case .wide: eyes = S.circle(16, 6.6, 1.5, "#FFFFFF") + S.circle(20.2, 6.6, 1.5, "#FFFFFF") + S.circle(16.2, 6.6, 0.7, "#3A1F05") + S.circle(20.4, 6.6, 0.7, "#3A1F05")
        case .closed: eyes = S.line("M15 6.8Q16 7.6 17 6.8M19.2 6.8Q20.2 7.6 21.2 6.8", "#3A1F05", 0.6)
        case .angry: eyes = S.circle(16, 7, 0.9, "#3A1F05") + S.circle(20.2, 7, 0.9, "#3A1F05") + S.line("M14.6 5.2L17.2 6M21.6 5.2L19 6", "#3A1F05", 0.7)
        }
        let head = S.circle(hx - 3.7, hy - 3.8, 1.9, deep) + S.circle(hx + 3.5, hy - 3.8, 1.9, deep) + S.circle(hx - 3.7, hy - 3.7, 1, "#FF9FA0") + S.circle(hx + 3.5, hy - 3.7, 1, "#FF9FA0")
            + S.oval(hx, hy, r * 1.05, r * 0.95, fur) + S.oval(15.4, 9.4, 2.9, 2.2, cream) + S.oval(20.4, 9.4, 2.4, 2.2, cream) + eyes + S.oval(18.2, 8, 0.7, 0.5, "#FF8A8C")
            + (body.isMouthOpen ? S.oval(18.2, 10, 1, 1.1, "#8F2C2C") : S.line("M17.2 9.4Q18.2 10.2 19.2 9.4", "#8F5A2C", 0.45))
        return Sprite(32, 20, "<g transform=\"translate(0 \(-body.lift)) rotate(\(body.lean) 16 18)\">" + behind + arm(12.6, body.arms.1, deep) + leg(13.8, body.legs.1, deep)
            + S.oval(15.4, 13.6, 4.9, 4.5, cloth ?? fur) + (cloth == nil ? S.oval(16.8, 14.2, 3, 3.2, cream) : "") + leg(17.4, body.legs.0, fur) + front + head + hat + arm(17.8, body.arms.0, fur) + extra + "</g>")
    }

    // MARK: Things the story needs

    static func starShapes(_ x: Double, _ y: Double, _ r: Double, _ color: String = "#FFE46B") -> String {
        let points = (0..<10).map { index -> String in
            let angle = Double(index) * .pi / 5, radius = index % 2 == 0 ? r : r * 0.5
            return "\(x + sin(angle) * radius) \(y - cos(angle) * radius)"
        }
        return "<path d=\"M\(points.joined(separator: "L"))Z\" fill=\"\(color)\" stroke=\"\(color)\" stroke-width=\"\(r * 0.22)\" stroke-linejoin=\"round\"/>"
    }

    /// The golden star that everybody is after. It has a face, because it has feelings too.
    static let star = Sprite(12, 12, S.circle(6, 6, 5.9, "#FFE27A", 0.18) + S.circle(6, 6, 4.4, "#FFE27A", 0.16) + starShapes(6, 6.2, 4.9, "#FFB52E") + starShapes(6, 6.1, 4) + S.circle(4.9, 6.2, 0.5, "#5A3208") + S.circle(7.1, 6.2, 0.5, "#5A3208") + S.line("M5.2 7.5Q6 8.1 6.8 7.5", "#5A3208", 0.4))
    static let sadStar = Sprite(12, 12, starShapes(6, 6.2, 4.9, "#A07A3A") + starShapes(6, 6.1, 4, "#C9B27A") + S.line("M4.3 6.2H5.5M6.5 6.2H7.7M5.2 8Q6 7.3 6.8 8", "#5A3208", 0.4))
    static let starLooks = ["star": [star], "sad": [sadStar], "comet": [Sprite(40, 12, S.path("M34 2Q14 4 0.4 6Q14 8 34 10Z", "#FFB52E", 0.45) + S.path("M34 3.6Q20 5 10 6Q20 7 34 8.4Z", "#FFF1B8", 0.7) + "<g transform=\"translate(28 0)\">\(star.shapes)</g>")]]

    static func cloud(_ color: String, _ light: String) -> Sprite {
        Sprite(26, 20, [(13.0, 10.0, 7.0), (6, 12, 5), (20, 12, 5), (9, 6, 4.6), (17.4, 5.6, 4.6), (4, 16, 3.4), (22, 16.4, 3.2), (13, 15.6, 4)].map { S.circle($0, $1, $2, color) + S.circle($0 - $2 * 0.2, $1 - $2 * 0.25, $2 * 0.6, light) }.joined())
    }
    static let splash = Sprite(26, 18, S.path("M8 18Q4 12 1 10Q7 10 10 15Q8 7 5 3Q11 6 13 14Q15 6 21 3Q18 7 16 15Q19 10 25 10Q22 12 18 18Z", "#BFE9FF") + S.circle(4, 5, 0.9, "#E8F8FF") + S.circle(22, 6, 0.8, "#E8F8FF") + S.circle(13, 4, 1, "#E8F8FF") + S.circle(9, 1.4, 0.6, "#E8F8FF"))
    static func burst(_ color: String) -> Sprite {
        Sprite(30, 30, (0..<12).map { index in
            let angle = Double(index) * .pi / 6, (dx, dy) = (sin(angle), cos(angle))
            return S.line("M\(15 + dx * 4) \(15 + dy * 4)L\(15 + dx * 10) \(15 + dy * 10)", color, 1.1) + S.circle(15 + dx * 13, 15 + dy * 13, 0.9, "#FFF6C9")
        }.joined() + S.circle(15, 15, 2, "#FFFFFF"))
    }

    // Winter
    static let snowball = Sprite(18, 18, S.oval(3, 3.4, 1.6, 2, "#FF9FA0") + S.oval(15.4, 4.6, 1.6, 2, "#FF9FA0") + S.circle(9, 9, 7.6, "#FFFFFF") + S.path("M9 16.6A7.6 7.6 0 0 0 16.6 9A9 9 0 0 1 9 16.6Z", "#B9D3EE")
        + S.oval(9, 9, 4, 3.6, "#FFC247") + S.circle(7.4, 8.4, 0.7, "#3A1F05") + S.circle(10.6, 8.4, 0.7, "#3A1F05") + S.oval(9, 10.6, 0.9, 1, "#8F2C2C") + S.line("M4 13Q6 14.6 8 14.8", "#D5E6F7", 0.6))
    /// Ice with a hole for fishing.
    static let pond = Sprite(96, 5, S.oval(48, 2.6, 47.6, 2.3, "#8FD0F2") + S.oval(48, 2.2, 45, 1.6, "#C9ECFB") + S.line("M12 2.2H22M30 3H38M78 2.4H86", "#FFFFFF", 0.4) + S.oval(62, 2.5, 10, 1.7, "#5BA4D0") + S.oval(62, 2.7, 9, 1.3, "#123A66"))

    // Forest
    static let hollowLog = Sprite(34, 13, S.box(2, 2, 30, 11, "#7A5233", corner: 5) + S.line("M10 5H24M8 9.4H20M24 8H28", "#5B3A22", 0.6) + S.oval(4.4, 7.5, 3.8, 5.3, "#C79A66") + S.oval(4.4, 7.5, 3, 4.4, "#3A2415") + S.path("M18 2Q20 -0.4 23 2Z", "#6DBF4B"))

    // Fight Night
    static let firework = Sprite(12, 22, S.line("M6 10V22", "#A8703C", 1) + S.box(3.4, 5, 5.2, 9.4, "#E5383B", corner: 0.6) + S.box(3.4, 7, 5.2, 1.4, "#FFD25E") + S.box(3.4, 11, 5.2, 1.4, "#FFD25E") + S.path("M2.4 5.4L6 0.4L9.6 5.4Z", "#3E63C9") + S.line("M7 14.4Q8.6 16 9.6 15.4", "#F4F6FF", 0.5))
    static let fireworkLit = [2.0, 4.4].map { flame in Sprite(12, 22, firework.shapes + S.path("M3.6 14.4H8.4L6 \(17 + flame)Z", "#FF8A2B") + S.path("M4.8 14.4H7.2L6 \(15.4 + flame * 0.7)Z", "#FFE46B") + S.circle(9.8, 15.2, 1.2, "#FFE46B")) }

    // Ocean
    static let gulp = ("#1C5C9C", "#4E8BC4")
    static let spout = Sprite(22, 16, S.path("M9 16Q9.6 8 8 5Q4 1 0.6 6Q1 0 8 0.4Q11 0.4 11 3Q11 0.4 14 0.4Q21 0 21.4 6Q18 1 14 5Q12.4 8 13 16Z", "#D8F3FF") + S.circle(2, 9, 0.8, "#D8F3FF") + S.circle(20, 9, 0.8, "#D8F3FF") + S.circle(5, 12, 0.6, "#D8F3FF") + S.circle(17, 12, 0.6, "#D8F3FF"))

    // Space
    static let spaceCow = Sprite(16, 12, "<g transform=\"translate(1 4)\">\(cow.shapes)</g>" + S.circle(11.8, 6.6, 3.6, "#BFEAFF", 0.3) + "<circle cx=\"11.8\" cy=\"6.6\" r=\"3.5\" fill=\"none\" stroke=\"#F4F6FF\" stroke-width=\"0.6\"/>")
    static let earth = Sprite(84, 26, S.circle(42, 44, 41.6, "#8FD8FF", 0.18) + S.circle(42, 44, 38, "#2F86D9") + S.path("M20 13Q28 8 38 10Q42 14 36 18Q26 24 17 21Z", "#4FAE5B") + S.path("M52 9Q62 12 68 18Q64 22 56 19Q50 14 52 9Z", "#4FAE5B") + S.line("M24 11Q36 7 48 8.4M46 20Q56 24 66 23", "#FFFFFF", 1.2, 0.7))
    static let asteroid = Sprite(14, 12, S.path("M2 5L5 1L10 0.6L13.4 4.6L12.4 9.6L7.6 11.6L2.6 10Z", "#8B84A8") + S.path("M7.6 11.6L12.4 9.6L13.4 4.6Q11 9 7.6 11.6Z", "#5E5880") + S.oval(5.6, 4.6, 1.5, 1.1, "#5E5880") + S.oval(9, 7.4, 1.1, 0.8, "#5E5880"))

    // Night Shift
    static func bugShapes(_ phase: Double) -> String {
        let step = sin(phase * 2 * .pi) * 1.3
        return [(5.0, 1.0), (8.0, -1.0), (11.0, 1.0)].map { x, side in S.line("M\(x) 7L\(x - 0.8 + step * side) 10.6M\(x) 5L\(x - 1 - step * side) 1.2", "#1A1030", 0.8) }.joined()
            + S.oval(8, 6, 5.4, 3.7, "#FF4D5E") + S.line("M8 2.4V9.6", "#A81F33", 0.6) + S.circle(5.6, 4.6, 0.9, "#A81F33") + S.circle(6, 7.8, 0.8, "#A81F33") + S.circle(10, 4.4, 0.8, "#A81F33")
            + S.circle(13, 6, 2.3, "#3A1448") + S.circle(13.8, 5.2, 0.8, "#FFFFFF") + S.circle(14, 5.2, 0.4, "#1A1030") + S.line("M14 4L15.6 1.6M12.6 3.8L13 1.2", "#3A1448", 0.6)
    }
    static let bug = steps.map { Sprite(17, 11, bugShapes($0)) }
    /// Three screens full of code. The lines change from picture to picture.
    static let desk = (0..<3).map { frame in
        var random = SteadyRandom(UInt64(frame) + 90)
        func screen(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> String {
            S.box(x, y, width, height, "#26304F", corner: 0.8) + S.box(x + 0.7, y + 0.7, width - 1.4, height - 1.4, "#0E1A33", corner: 0.4)
                + stride(from: y + 1.8, to: y + height - 1.2, by: 1.4).map { line in
                    let indent = Double.random(in: 0...2, using: &random)
                    return S.box(x + 1.4 + indent, line, .random(in: 2...max(2.2, width - 5), using: &random), 0.7, ["#5AF2A4", "#5AD1FF", "#FFD84D", "#FF7DB8"].randomElement(using: &random)!)
                }.joined()
        }
        return Sprite(38, 20, S.box(2, 14, 34, 1.4, "#8A6BC9", corner: 0.5) + S.line("M5 15V20M33 15V20", "#5D468F", 1.2) + S.line("M12 12V14M23 11V14M33 12V14", "#26304F", 1.2) + screen(6.4, 5, 10.6, 7.4) + screen(16.6, 1.4, 12, 10) + screen(28.2, 5, 9, 7.4)
            + S.box(1.6, 13.2, 5.4, 0.9, "#D5DCF5", corner: 0.4))
    }
    static let coffee = Sprite(5, 5, S.box(0.6, 1, 3, 4, "#FFFFFF", corner: 0.5) + S.box(0.6, 2, 3, 1.1, "#C4252E") + S.line("M3.8 2.2Q5 2.8 3.8 3.8", "#FFFFFF", 0.5))
    /// Where the star gives its power to the city.
    static let core = Sprite(22, 13, S.line("M1 12.4H21", "#FFC247", 0.8) + S.box(4, 6, 14, 7, "#2B3566", corner: 1) + [5.4, 8.2, 11, 13.8, 16.6].map { S.box($0 - 0.5, 11.6, 1, 1.4, "#FFC247") }.joined() + S.path("M5 6Q6 1.4 2.6 0.6M17 6Q16 1.4 19.4 0.6", "none") + S.line("M6 6Q3 4 4 1M16 6Q19 4 18 1", "#8FA4E8", 1.2) + S.box(7, 7.6, 8, 2, "#5AF2FF", corner: 0.5))
    /// A gate that the code has to pass. Nil has not been tried yet.
    static func check(_ passed: Bool?) -> Sprite {
        let color = passed.map { $0 ? "#4DE88A" : "#FF4D5E" } ?? "#7C86B8"
        let mark = passed.map { $0 ? S.line("M7.2 4.2L8.7 5.8L11.2 2.6", "#0E2A1A", 1) : S.line("M7.4 2.6L10.6 5.8M10.6 2.6L7.4 5.8", "#3A0A12", 1) } ?? S.line("M7.6 4.2H10.4", "#1A2348", 1)
        return Sprite(18, 23, S.box(1, 7, 2.2, 16, "#4A5AA8", corner: 0.4) + S.box(14.8, 7, 2.2, 16, "#4A5AA8", corner: 0.4) + S.box(0.4, 6.4, 17.2, 2.4, "#6C7CD0", corner: 0.8) + S.circle(9, 4.2, 4.1, color, 0.3) + S.circle(9, 4.2, 3.3, color) + mark + S.line("M2.1 10V21M15.9 10V21", color, 0.6))
    }
    static let portal = [0.0, 30, 60].map { turn in
        Sprite(24, 28, S.oval(12, 14, 11.6, 13.6, "#B565F2", 0.3) + S.oval(12, 14, 9.6, 11.6, "#7A35E0") + S.oval(12, 14, 7.4, 9.2, "#D77BFF") + S.oval(12, 14, 5.4, 7, "#2A0E5C")
            + "<g transform=\"translate(12 14) scale(0.8 1) rotate(\(turn))\">" + (0..<4).map { index in "<g transform=\"rotate(\(index * 90))\">" + S.line("M0 -1Q5 -3 3 -8", "#F6D9FF", 0.8) + "</g>" }.joined() + "</g>")
    }
}
