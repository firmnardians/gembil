import Foundation

/// The two people of Fight Night, drawn from joint angles. Zero points down, 90 forward and 180 up.
struct Fighter {
    var skin, hair, top, trousers, glove, belt: String
    var isNinja = false

    static let hero = Fighter(skin: "#F2C49B", hair: "#2A1A14", top: "#F7F7FB", trousers: "#F7F7FB", glove: "#E5383B", belt: "#E5383B")
    static let ninja = Fighter(skin: "#E9B48C", hair: "#7A2FD0", top: "#8A3FE0", trousers: "#4A2F92", glove: "#FFD25E", belt: "#FFD25E", isNinja: true)

    enum Pose: Hashable, CaseIterable {
        case ready, step, punch, uppercut, kick, highKick, flyingKick, block, hit, win
        case run1, run2, run3, run4, panic1, panic2, panic3, panic4, sneak1, sneak2, sit, crouch, jump, bow, laugh1, laugh2

        static let run = [run1, run2, run3, run4], panic = [panic1, panic2, panic3, panic4], sneak = [sneak1, sneak2], laugh = [laugh1, laugh2]
    }

    private struct Joints {
        var lean = 0.0, front = (45.0, 120.0), back = (15.0, 120.0), frontLeg = (34.0, -4.0), backLeg = (-28.0, -34.0), air = 0.0
    }

    private static func joints(_ pose: Pose) -> Joints {
        switch pose {
        case .ready: Joints(lean: 8, front: (48, 122), back: (18, 126))
        case .step: Joints(lean: 11, front: (54, 114), back: (24, 118), frontLeg: (24, 2), backLeg: (-18, -40))
        case .punch: Joints(lean: 20, front: (92, 90), back: (-20, 100), frontLeg: (52, 2), backLeg: (-42, -40))
        case .uppercut: Joints(lean: -4, front: (125, 172), back: (-30, 60), frontLeg: (18, -2), backLeg: (-14, -16), air: 1.5)
        case .kick: Joints(lean: -26, front: (30, 100), back: (-40, 40), frontLeg: (92, 90), backLeg: (-4, -4))
        case .highKick: Joints(lean: -40, front: (10, 80), back: (-60, 10), frontLeg: (128, 124), backLeg: (-2, -8))
        case .flyingKick: Joints(lean: 16, front: (10, 90), back: (-70, -20), frontLeg: (86, 84), backLeg: (50, -70), air: 5)
        case .block: Joints(lean: -8, front: (74, 168), back: (60, 160))
        case .hit: Joints(lean: -26, front: (30, 60), back: (-10, 40), frontLeg: (24, 14), backLeg: (-34, -18))
        case .win: Joints(front: (168, 178), back: (-165, -176), frontLeg: (14, 2), backLeg: (-14, -4))
        case .run1: Joints(lean: 24, front: (-55, 25), back: (58, 140), frontLeg: (66, 4), backLeg: (-34, -92), air: 1.2)
        case .run2: Joints(lean: 24, front: (-15, 70), back: (20, 110), frontLeg: (12, -22), backLeg: (22, -92))
        case .run3: Joints(lean: 24, front: (58, 140), back: (-55, 25), frontLeg: (-34, -92), backLeg: (66, 4), air: 1.2)
        case .run4: Joints(lean: 24, front: (20, 110), back: (-15, 70), frontLeg: (22, -92), backLeg: (12, -22))
        case .panic1: Joints(lean: 12, front: (150, 172), back: (-160, 172), frontLeg: (66, 4), backLeg: (-34, -92), air: 1.4)
        case .panic2: Joints(lean: 12, front: (165, 150), back: (-150, -172), frontLeg: (12, -22), backLeg: (22, -92))
        case .panic3: Joints(lean: 12, front: (150, 172), back: (-160, 172), frontLeg: (-34, -92), backLeg: (66, 4), air: 1.4)
        case .panic4: Joints(lean: 12, front: (165, 150), back: (-150, -172), frontLeg: (22, -92), backLeg: (12, -22))
        case .sneak1: Joints(lean: 32, front: (70, 150), back: (48, 142), frontLeg: (64, -18), backLeg: (-6, -52))
        case .sneak2: Joints(lean: 28, front: (62, 158), back: (56, 134), frontLeg: (28, -34), backLeg: (38, -46))
        case .sit: Joints(front: (32, 74), back: (20, 66), frontLeg: (82, -66), backLeg: (74, -74))
        case .crouch: Joints(lean: 38, front: (40, 120), back: (-20, 60), frontLeg: (78, -40), backLeg: (30, -78))
        case .jump: Joints(lean: 14, front: (112, 150), back: (-70, -30), frontLeg: (74, -20), backLeg: (-24, -84))
        case .bow: Joints(lean: 62, front: (10, 30), back: (4, 26), frontLeg: (4, -2), backLeg: (-4, -6))
        case .laugh1: Joints(lean: -16, front: (28, 112), back: (14, 104), frontLeg: (16, 0), backLeg: (-16, -8))
        case .laugh2: Joints(lean: 6, front: (34, 118), back: (20, 112), frontLeg: (20, -6), backLeg: (-16, -16))
        }
    }

    /// Standing in the middle of the box. The ninja carries the star on the back.
    func sprite(_ pose: Pose, facesRight: Bool = true, hasStar: Bool = false) -> Sprite {
        let j = Self.joints(pose), thigh = 5.0, shin = 5.2, limb = 3.7, ground = 29.4
        func end(_ from: (Double, Double), _ angle: Double, _ length: Double) -> (Double, Double) {
            (from.0 + sin(angle * .pi / 180) * length, from.1 + cos(angle * .pi / 180) * length)
        }
        func text(_ point: (Double, Double)) -> String { "\(point.0) \(point.1)" }
        func reach(_ leg: (Double, Double)) -> Double { max(cos(leg.0 * .pi / 180) * thigh, cos(leg.0 * .pi / 180) * thigh + cos(leg.1 * .pi / 180) * shin) }
        let hip = (22.0, ground - 0.8 - max(reach(j.frontLeg), reach(j.backLeg)) - j.air)
        let neck = end(hip, 180 - j.lean, 7.2), head = end(neck, 180 - j.lean * 0.7, 2.6), shoulder = end(hip, 180 - j.lean, 6.4)
        func leg(_ angles: (Double, Double), _ shade: Double) -> String {
            let knee = end(hip, angles.0, thigh), foot = end(knee, angles.1, shin), toe = end(foot, angles.1 + 82, 1.5)
            return Shape.line("M\(text(hip))L\(text(knee))L\(text(foot))", trousers, 2.5) + Shape.line("M\(text(hip))L\(text(knee))L\(text(foot))", "#000000", 2.5, shade) + Shape.line("M\(text(foot))L\(text(toe))", isNinja ? trousers : skin, 1.7)
        }
        func arm(_ angles: (Double, Double), _ shade: Double) -> String {
            let elbow = end(shoulder, angles.0, limb), hand = end(elbow, angles.1, limb)
            return Shape.line("M\(text(shoulder))L\(text(elbow))", top, 2) + Shape.line("M\(text(elbow))L\(text(hand))", isNinja ? top : skin, 1.6) + Shape.line("M\(text(shoulder))L\(text(elbow))L\(text(hand))", "#000000", 1.8, shade) + Shape.circle(hand.0, hand.1, 1.35, glove)
        }
        let belly = end(hip, 180 - j.lean, 1)
        var body = isNinja ? Shape.line("M\(text(head))Q\(head.0 - 3) \(head.1 - 2.4) \(text(end(head, -100 - j.lean, 5.4)))", belt, 1) : Shape.line("M\(text(head))L\(text(end(head, -95, 4.4)))M\(text(head))L\(text(end(head, -75, 4)))", belt, 0.7)
        body += arm(j.back, 0.22) + leg(j.backLeg, 0.24) + Shape.line("M\(text(hip))L\(text(shoulder))", top, 4)
        if hasStar {
            let back = end(shoulder, -62 - j.lean, 4.2)
            body += Sprites.starShapes(back.0, back.1, 4.6, "#FFB52E") + Sprites.starShapes(back.0, back.1, 3.7)
        }
        body += leg(j.frontLeg, 0) + Shape.line("M\(belly.0 - 1.6) \(belly.1)L\(belly.0 + 1.8) \(belly.1 + 0.3)", belt, 1.2)
            + Shape.line("M\(text(neck))L\(text(head))", skin, 1.6) + Shape.circle(head.0, head.1, 2.4, skin)
        if isNinja {
            // Everything but the eyes is covered.
            body += Shape.circle(head.0, head.1, 2.6, hair) + Shape.line("M\(head.0 + 0.2) \(head.1)H\(head.0 + 1.9)", skin, 1.5) + Shape.line("M\(head.0 - 2.4) \(head.1 - 1.3)L\(head.0 + 2.2) \(head.1 - 1.3)", belt, 0.7)
        } else {
            body += Shape.path("M\(head.0 - 2.5) \(head.1 + 0.6)Q\(head.0 - 2.8) \(head.1 - 3) \(head.0 + 0.4) \(head.1 - 2.8)Q\(head.0 + 2.6) \(head.1 - 2.6) \(head.0 + 2.3) \(head.1 - 0.9)Q\(head.0) \(head.1 - 1.4) \(head.0 - 0.9) \(head.1 + 0.9)Z", hair)
                + Shape.line("M\(head.0 - 2.3) \(head.1 - 0.9)L\(head.0 + 2.3) \(head.1 - 0.8)", belt, 0.7)
        }
        body += Shape.circle(head.0 + 1.3, head.1 + 0.1, 0.38, "#1A1210") + arm(j.front, 0)
        return Sprite(44, 30, facesRight ? body : "<g transform=\"translate(44 0) scale(-1 1)\">\(body)</g>")
    }
}
