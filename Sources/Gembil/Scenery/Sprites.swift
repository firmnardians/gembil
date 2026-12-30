import Foundation

/// Every drawing in the themes. All of them were made for Gembil.
enum Sprites {
    typealias S = Shape
    /// The moments of one step.
    static let steps = stride(from: 0.0, to: 1, by: 0.125).map { $0 }

    /// Gembil's face, which hides somewhere in every theme.
    static func hamster(_ x: Double, _ y: Double, _ r: Double) -> String {
        S.circle(x - r * 0.68, y - r * 0.72, r * 0.36, "#F5A623") + S.circle(x + r * 0.68, y - r * 0.72, r * 0.36, "#F5A623")
            + S.circle(x - r * 0.68, y - r * 0.7, r * 0.19, "#FF9FA0") + S.circle(x + r * 0.68, y - r * 0.7, r * 0.19, "#FF9FA0")
            + S.oval(x, y, r * 1.02, r * 0.95, "#FFC247")
            + S.oval(x - r * 0.52, y + r * 0.42, r * 0.56, r * 0.42, "#FFF3DA") + S.oval(x + r * 0.52, y + r * 0.42, r * 0.56, r * 0.42, "#FFF3DA")
            + S.circle(x - r * 0.4, y - r * 0.1, r * 0.17, "#3A1F05") + S.circle(x + r * 0.4, y - r * 0.1, r * 0.17, "#3A1F05")
            + S.oval(x, y + r * 0.2, r * 0.13, r * 0.09, "#FF8A8C")
    }

    // MARK: Winter

    static func pine(_ leaf: String, _ shade: String, snow: String) -> Sprite {
        Sprite(14, 20, S.box(6.1, 16.5, 1.8, 3.5, "#5B3A29")
            + [(8.5, 17.5, 6.6), (4.5, 12.6, 5.2), (0.4, 7.8, 3.8)].map { top, bottom, half in
                S.path("M7 \(top)L\(7 + half) \(bottom)Q7 \(bottom + 1.4) \(7 - half) \(bottom)Z", leaf)
                    + S.path("M7 \(top)L\(7 + half) \(bottom)Q\(7 + half * 0.5) \(bottom + 0.9) 7 \(bottom + 0.7)Z", shade)
                    + S.path("M7 \(top)L\(7 + half * 0.52) \(top + (bottom - top) * 0.52)Q\(7 + half * 0.2) \(top + (bottom - top) * 0.42) 7 \(top + (bottom - top) * 0.62)Q\(7 - half * 0.25) \(top + (bottom - top) * 0.42) \(7 - half * 0.52) \(top + (bottom - top) * 0.52)Z", snow)
            }.joined())
    }

    /// The lights change places between the two pictures.
    static func christmasTree(isOther: Bool, hasStar: Bool = true) -> Sprite {
        let colors = isOther ? ["#FFD84D", "#FF5A5F", "#5AD1FF"] : ["#FF5A5F", "#5AD1FF", "#FFD84D"]
        let spots = [(9.0, 7.4), (6.6, 10.6), (11.2, 11.4), (8.8, 13.6), (5.0, 16.6), (12.8, 17.0), (9.0, 18.6)]
        return Sprite(18, 24, S.box(7.7, 20.6, 2.6, 3.4, "#6B432C")
            + [(12.0, 21.4, 7.8), (7.8, 16.4, 6.2), (3.4, 11, 4.4)].map { top, bottom, half in
                S.path("M9 \(top)L\(9 + half) \(bottom)Q9 \(bottom + 1.6) \(9 - half) \(bottom)Z", "#1F8A4C")
                    + S.path("M9 \(top)L\(9 + half) \(bottom)Q\(9 + half * 0.5) \(bottom + 1) 9 \(bottom + 0.8)Z", "#166B3A")
            }.joined()
            + S.line("M6.6 9.4Q9.6 10.6 11.6 8.6M4.6 14.6Q9.6 16.4 13.8 13.4M3.4 19.4Q9.6 21.4 15 18.2", "#FFE08A", 0.45)
            + zip(spots, spots.indices).map { spot, index in S.circle(spot.0, spot.1, 1.6, colors[index % 3], 0.3) + S.circle(spot.0, spot.1, 0.85, colors[index % 3]) }.joined()
            + (hasStar ? S.circle(9, 3, 2.7, "#FFE46B", isOther ? 0.4 : 0.2) + S.path("M9 0.4L9.8 2.2L11.7 2.4L10.3 3.7L10.7 5.6L9 4.6L7.3 5.6L7.7 3.7L6.3 2.4L8.2 2.2Z", "#FFE46B") : ""))
    }

    static func cottage(wall: String, roof: String) -> Sprite {
        Sprite(24, 17, S.box(16, 2.2, 2.8, 6, "#8C4A3A") + S.box(15.6, 1.4, 3.6, 1.4, "#FFFFFF", corner: 0.7)
            + S.box(3.4, 8, 17.2, 9, wall) + S.box(12, 8, 8.6, 9, "#000000", 0.1)
            + S.path("M12 1.4L23 9.4H1Z", roof) + S.path("M12 0.8L23.4 9.2Q22.4 10.6 21 9.4Q19 10.8 17.4 8.6Q15.8 9.4 14.6 6.8Q13.2 7.4 12 5.4Q10.8 7.4 9.4 6.8Q8.2 9.4 6.6 8.6Q5 10.8 3 9.4Q1.6 10.6 0.6 9.2Z", "#FFFFFF")
            + S.box(4.8, 10.6, 4, 3.4, "#FFD25E", corner: 0.4) + S.box(15, 10.6, 4, 3.4, "#FFD25E", corner: 0.4)
            + S.line("M6.8 10.6V14M4.8 12.3H8.8M17 10.6V14M15 12.3H19", "#7A4B2A", 0.5)
            + S.box(10.3, 10.8, 3.4, 6.2, "#7A2E2E", corner: 0.5) + S.circle(12, 12.7, 1.15, "#2E9E5B") + S.circle(12, 13.6, 0.4, "#FF5A5F")
            + S.oval(12, 17, 12, 0.9, "#FFFFFF"))
    }

    static let snowman = Sprite(10, 14, S.circle(5, 10.2, 3.8, "#FFFFFF") + S.circle(5, 5.4, 2.7, "#FFFFFF") + S.path("M5 6.4A3.8 3.8 0 0 1 5 14A3.8 3.8 0 0 0 8 10Z", "#B9D3EE")
        + S.box(2.6, 2.6, 4.8, 0.9, "#26304F", corner: 0.4) + S.box(3.4, 0.2, 3.2, 2.8, "#26304F", corner: 0.4) + S.box(3.4, 1.9, 3.2, 0.7, "#E5484D")
        + S.circle(5.4, 5, 0.38, "#26304F") + S.circle(7, 5, 0.38, "#26304F") + S.path("M6.2 5.6L9.2 6.2L6.2 6.6Z", "#FF8B2B")
        + S.line("M2.8 7.4Q5 8.6 7.2 7.4M6.4 8L7 10", "#E5484D", 1.1) + S.line("M1.8 9.4L0.5 7.4", "#6B432C", 0.5))

    /// A deer with antlers. Santa's have a harness and one has a red nose.
    static func deer(_ phase: Double, coat: String, shade: String, isGalloping: Bool = false, nose: String = "#33211A", harness: Bool = false) -> String {
        S.legs(front: 11.6, back: 5, top: 9.6, length: 6.2, phase: phase, swing: isGalloping ? 0.85 : 0.42, color: coat, far: shade, width: 1.05)
            + S.oval(8.2, 8.6, 4.6, 2.5, coat) + S.oval(8, 10.1, 3.2, 0.9, "#F2DFC4", 0.75) + S.oval(3.7, 7.4, 0.9, 0.7, "#FFF6E6")
            + S.path("M10.6 9.4L12.4 3.8L14.6 4.8L13 10Z", coat) + S.oval(14.6, 4.2, 2.1, 1.35, coat) + S.oval(16.1, 4.7, 1.1, 0.8, "#E9CFA8")
            + S.circle(17, 4.5, nose == "#33211A" ? 0.42 : 0.7, nose) + S.circle(14.6, 3.8, 0.34, "#33211A") + S.oval(12.3, 3.4, 1.1, 0.5, shade)
            + S.line("M13.2 3Q11.8 1.6 12.4 0.4M12.6 1.8L11 1M13.9 2.9Q14.2 1.4 15.4 0.5M14.2 1.8L15.6 2", shade, 0.55)
            + (harness ? S.line("M10.4 6.4V10.8M5.4 7Q9 8.4 12.8 6.6", "#D9363E", 0.7) : "")
    }

    static let reindeer = steps.map { Sprite(18, 16, deer($0, coat: "#A9713F", shade: "#744824")) }

    /// Santa arrives: three reindeer, the sleigh, a sack of presents and a hamster on top of it.
    static let santa = steps.map { phase in
        Sprite(88, 22, [(30.0, 0.0), (47.0, 0.3), (64.0, 0.6)].map { x, shift in
            "<g transform=\"translate(\(x) \(3.6 + sin((phase + shift) * 2 * .pi) * 0.7))\">\(deer(phase + shift, coat: "#B97C46", shade: "#7B4C27", isGalloping: true, nose: x > 60 ? "#FF3B30" : "#33211A", harness: true))</g>"
        }.joined()
            + S.line("M20 13Q30 10.4 38 11.2Q60 9.8 74 10.8", "#D9363E", 0.5)
            + hamster(5.6, 4.6, 2.5) + S.path("M1.4 13Q0.4 6 5.2 6Q10.4 6 10 13Z", "#8A5A32") + S.path("M6 13Q10 9 7.4 6.6Q10.4 7.4 10 13Z", "#6B4325")
            + S.box(8.6, 5.4, 2.8, 2.8, "#4FB3FF", corner: 0.3) + S.line("M10 5.4V8.2M8.6 6.8H11.4", "#FFFFFF", 0.5)
            + S.path("M12.4 13V8.4Q12.4 5.6 15.2 5.6Q18.2 5.6 18.2 8.6V13Z", "#D9363E") + S.line("M16 9L20.4 10.2", "#D9363E", 1.7) + S.circle(20.8, 10.3, 0.8, "#FFFFFF")
            + S.box(12.2, 10.4, 6.2, 0.9, "#26304F") + S.circle(15.6, 4, 1.9, "#FFD9BF") + S.path("M13.8 4.4Q14 8.2 16.4 8.2Q18.2 7.4 17.6 4.6Q15.8 5.8 13.8 4.4Z", "#FFFFFF")
            + S.path("M13.4 3.4Q14 0.2 16.4 1.2Q14.6 0.2 11.6 1.8Q12.4 2 13.4 3.4Z", "#D9363E") + S.path("M13.4 3.4Q14 0 17.4 3Z", "#D9363E") + S.box(13.1, 2.7, 4.8, 1, "#FFFFFF", corner: 0.5) + S.circle(11.4, 2, 0.8, "#FFFFFF")
            + S.circle(16.6, 4.3, 0.3, "#26304F")
            + S.path("M0.8 10.4H12L13 11.4H22Q24.6 11.4 24.4 8.4Q26.6 13.4 22.4 16.4H4.4Q0.4 15.4 0.8 10.4Z", "#C4252E") + S.path("M1.6 13.6Q12 15.4 24.4 12.6Q23.8 15.4 22.4 16.4H4.4Q2 15.8 1.6 13.6Z", "#93161E")
            + S.line("M1.2 11.2Q9 12.6 24.6 11.6", "#FFD25E", 0.6) + S.line("M6 16.4V18.6M19 16.4V18.6M1.6 18.8H22.6Q27.4 18.8 26.6 15.4", "#FFD25E", 0.8))
    }

    static func gift(_ box: String, _ ribbon: String) -> Sprite {
        Sprite(9, 12, S.path("M0.6 4.4Q4.5 -2.6 8.4 4.4Q7 3.4 5.8 4.4Q4.5 3.4 3.2 4.4Q2 3.4 0.6 4.4Z", ribbon) + S.line("M0.8 4.4L4 8M8.2 4.4L5 8M4.5 4V8", "#FFFFFF", 0.3)
            + S.box(2.2, 7.6, 4.6, 4.2, box, corner: 0.4) + S.line("M4.5 7.6V11.8M2.2 9.6H6.8", ribbon, 0.8))
    }

    static let smoke = Sprite(8, 8, S.circle(3, 5, 2.4, "#FFFFFF", 0.5) + S.circle(5.2, 3.4, 1.9, "#FFFFFF", 0.4))

    // MARK: Ocean

    static func fish(_ phase: Double, body: String, shade: String, stripe: String?, fin: String) -> Sprite {
        let tail = sin(phase * 2 * .pi) * 1.3
        return Sprite(13, 9, S.path("M4 4.6L\(0.6) \(1.6 + tail)Q\(1.8) \(4.6 + tail * 0.6) \(0.6) \(7.6 + tail)Z", fin) + S.path("M5 2.4Q7 0 9.4 2Z", fin) + S.path("M6 6.6Q7 8.8 8.6 7Z", fin)
            + S.oval(7.6, 4.6, 4.4, 2.8, body) + S.path("M3.4 5.2Q7.6 7 11.9 5Q10.8 7.4 7.6 7.4Q4.6 7.4 3.4 5.2Z", shade)
            + (stripe.map { S.line("M8.8 2.3Q9.6 4.6 8.8 6.9", $0, 1) + S.line("M5.8 2.6Q6.4 4.6 5.8 6.6", $0, 0.9) } ?? "")
            + S.circle(10.2, 3.9, 0.85, "#FFFFFF") + S.circle(10.4, 3.9, 0.46, "#10203A"))
    }
    static let clownfish = steps.map { fish($0, body: "#FF8A2B", shade: "#E8641A", stripe: "#FFFFFF", fin: "#FF9F45") }
    static let blueFish = steps.map { fish($0, body: "#3E8BFF", shade: "#2A5FD0", stripe: nil, fin: "#FFD84D") }
    static let pinkFish = steps.map { fish($0, body: "#FF7DA8", shade: "#E0527F", stripe: "#FFD1E0", fin: "#FFB0CB") }

    /// Small yellow fish that keep together.
    static let school = steps.map { phase in
        Sprite(38, 18, [(4.0, 6.0), (10, 2.6), (11, 9.6), (17, 6), (18, 13.4), (24, 3.4), (25, 9.8), (31, 6.6), (5, 13.8)].map { x, y in
            let tail = sin((phase + x * 0.13) * 2 * .pi) * 0.6
            return S.path("M\(x) \(y)L\(x - 2) \(y - 1.2 + tail)V\(y + 1.2 + tail)Z", "#FFC93C") + S.oval(x + 1.4, y, 2.1, 1.05, "#FFE16B") + S.circle(x + 2.4, y - 0.2, 0.28, "#10203A")
        }.joined())
    }

    static let turtle = steps.map { phase in
        let flap = sin(phase * 2 * .pi) * 2.4
        return Sprite(21, 14, S.path("M13 8Q15 \(11 + flap) 11.6 \(12 + flap)Q10.6 10 10.6 8.4Z", "#5DAE6B") + S.path("M5.6 8Q4 \(10 + flap * 0.6) 2.4 \(9.6 + flap * 0.6)Q3.6 8 4.6 7Z", "#5DAE6B")
            + S.oval(17.4, 6.2, 2.5, 1.8, "#7CC98A") + S.circle(18.4, 5.7, 0.4, "#173A24") + S.path("M3.2 8.4Q4 2 10 2Q15.6 2 16 8.4Q9.6 10.4 3.2 8.4Z", "#2F7D5B")
            + S.line("M6 7.8L7.6 4.4L11.6 4.4L13.2 7.8M7.6 4.4L6.6 2.9M11.6 4.4L12.8 2.9", "#8FD3A2", 0.55) + S.path("M3.2 8.4Q9.6 10.4 16 8.4Q9.6 11.4 3.2 8.4Z", "#CDE8B4"))
    }

    static let jellyfish = steps.map { phase in
        let pulse = sin(phase * 2 * .pi)
        return Sprite(12, 17, (0..<4).map { index in
            let x = 3.2 + Double(index) * 1.9
            return S.line("M\(x) 7Q\(x + 1.2 * pulse) 10 \(x) 12Q\(x - 1.2 * pulse) 14 \(x + 0.4 * pulse) 16", "#F3B8FF", 0.6, 0.85)
        }.joined() + S.path("M\(1.2 - pulse * 0.5) 7.6Q1 1 6 1Q11 1 \(10.8 + pulse * 0.5) 7.6Q9 6.4 7.6 7.6Q6 6.4 4.4 7.6Q3 6.4 \(1.2 - pulse * 0.5) 7.6Z", "#D77BFF", 0.85)
            + S.oval(4.4, 3.8, 1.3, 1.7, "#FFFFFF", 0.4))
    }

    static func whale(_ color: String, _ belly: String, isOpen: Bool = false) -> Sprite {
        Sprite(62, 22, S.path("M10 12Q4 10 1 4Q6 5 8 7Q9 3 14 2Q13 7 13.4 9Q24 3 40 4.4Q58 6 60 13Q58 20 42 20Q24 20 10 12Z", color) + S.path("M22 16.6Q42 18.6 59.6 14Q56 20 42 20Q30 20 22 16.6Z", belly)
            + S.path("M36 17Q34 21.4 28.6 21.6Q30.4 18 31.4 16.6Z", color) + S.circle(49, 9.4, 1.1, "#0B1B33") + S.circle(49.4, 9, 0.4, "#FFFFFF")
            + (isOpen ? S.path("M61 8.4L42 14Q48 19 60 19.4Q62 14 61 8.4Z", "#3A1030") + S.path("M48 15.6Q53 14.6 59.6 18.6Q52 18.6 48 15.6Z", "#FF8FA8") : S.line("M58.6 15.4Q52 17.4 46 15", "#0B1B33", 0.5)))
    }

    /// The hamster is its captain.
    static func submarine(hasCaptain: Bool) -> [Sprite] { steps.map { phase in
        let blade = abs(cos(phase * 2 * .pi)) * 3.6 + 0.5
        return Sprite(44, 23, S.line("M23 6V1.4H26.4", "#D98A12", 1.2) + S.circle(26.6, 1.5, 0.8, "#BFEFFF") + S.path("M17 9L18.4 4.8H26.6L28 9Z", "#F5A623") + S.box(17.8, 4.2, 9.4, 1.2, "#D98A12", corner: 0.6)
            + S.box(3.6, 13, 3, 1.6, "#8A5A12") + S.oval(3, 13.8, 0.8, blade, "#FFE7A8") + S.path("M8 9.4L4.4 6V20.6L8 18Z", "#D98A12")
            + S.path("M6 13.8Q6 7.6 15 7.6H31Q41.6 7.6 41.6 13.8Q41.6 20.4 31 20.4H15Q6 20.4 6 13.8Z", "#FFC93C") + S.path("M6.2 15Q22 18 41.4 15Q40.4 20.4 31 20.4H15Q6.8 20.4 6.2 15Z", "#EFA01E")
            + S.box(10, 9, 17, 1.1, "#FFFFFF", corner: 0.5, 0.55)
            + [14.0, 22.0].map { S.circle($0, 13.6, 2.6, "#C27A10") + S.circle($0, 13.6, 1.9, "#8FE3FF") }.joined()
            + S.circle(33.4, 13.2, 4.7, "#C27A10") + S.circle(33.4, 13.2, 3.9, "#8FE3FF") + (hasCaptain ? hamster(33.4, 14, 2.7) : "") + S.line("M31 10.8Q32 9.8 33.4 9.8", "#FFFFFF", 0.6, 0.9)
            + S.path("M41 12L43.6 9.8V17.4L41 15.6Z", "#FFF6C9", 0.9))
    } }

    static func coral(_ kind: Int) -> Sprite {
        switch kind % 4 {
        case 0: Sprite(14, 14, S.line("M7 14V6M7 11Q3 10 3 5M7 9.4Q11 9 11 3.6M3 7.4Q0.8 7 1 4M11 6.4Q13 6 13 4M7 7Q5.4 5 6 1.6M7 7Q8.6 5 8.2 2.6", "#FF5D73", 1.5))
        case 1: Sprite(14, 10, S.path("M0.6 10Q0 3 5 3.4Q7 -0.6 10 2.4Q14.4 3 13.4 10Z", "#B565F2") + S.line("M3 9Q3 6 5 6Q5 8 7 7.6Q7 4.4 9 5Q9 8 11.4 7", "#D9A3FF", 0.7))
        case 2: Sprite(12, 13, [1.4, 4.6, 7.6].enumerated().map { index, x in
            let top = [5.0, 1, 3.6][index]
            return S.box(x, top, 2.6, 13 - top, "#FFB02E", corner: 1.2) + S.oval(x + 1.3, top + 0.7, 0.8, 0.5, "#A35A0C") + S.box(x + 0.3, top + 1.6, 0.5, 9 - top, "#FFE08A", corner: 0.2)
        }.joined())
        default: Sprite(14, 12, S.path("M7 12Q-1 8 1 2Q3 0 5 1.4Q7 -1 9 1.4Q11.4 0 13 2Q15 8 7 12Z", "#FF8FB8") + S.line("M7 12L2.6 3M7 12L5 2M7 12L9 2M7 12L11.6 3M7 12V1.6", "#E0527F", 0.45))
        }
    }

    static func kelp(_ color: String) -> Sprite {
        Sprite(10, 25, S.line("M5 25Q2.6 19 5 13Q7.4 7 5 1", color, 1.2) + [(21.0, -1.0), (17, 1), (13, -1), (9, 1), (5, -1)].map { y, side in
            S.path("M5 \(y)Q\(5 + side * 5) \(y - 1) \(5 + side * 4) \(y - 5)Q\(5 + side) \(y - 4) 5 \(y)Z", color)
        }.joined())
    }

    static let octopus = steps.map { phase in
        Sprite(17, 14, (0..<6).map { index in
            let x = 3.4 + Double(index) * 2, curl = sin((phase + Double(index) * 0.17) * 2 * .pi) * 1.1
            return S.line("M\(x) 8Q\(x + (x - 8.4) * 0.5 + curl) 11 \(x + (x - 8.4) * 0.45 - curl) 13.4", index % 2 == 0 ? "#F0683C" : "#D94F28", 1.4)
        }.joined() + S.path("M3 9Q1.6 0.6 8.4 0.6Q15.2 0.6 13.8 9Q8.4 11 3 9Z", "#F5794E") + S.circle(6.6, 5.4, 1.3, "#FFFFFF") + S.circle(10.8, 5.4, 1.3, "#FFFFFF")
            + S.circle(6.9, 5.5, 0.65, "#10203A") + S.circle(11.1, 5.5, 0.65, "#10203A") + S.line("M7.6 8Q8.7 8.8 9.8 8", "#8F2C10", 0.5))
    }

    static let treasure = Sprite(14, 10, S.oval(7, 4.4, 5, 2, "#FFD84D") + S.circle(4.6, 3.6, 1, "#FFE98A") + S.circle(8.6, 3.2, 1, "#FFE98A") + S.path("M1 4L2.4 0.4H11.6L13 3Z", "#7A4B2A", 0.95)
        + S.box(1, 4.6, 12, 5.4, "#8A5A32", corner: 0.6) + S.box(1, 4.6, 12, 1.2, "#D9A441") + S.box(6, 5, 2, 2.4, "#D9A441", corner: 0.4))

    static let bubbles = Sprite(8, 14, [(2.4, 11.6, 1.5), (5.6, 7.6, 1.1), (3, 3.6, 0.8), (6, 1.8, 0.55)].map { x, y, r in
        S.circle(x, y, r, "#FFFFFF", 0.22) + "<circle cx=\"\(x)\" cy=\"\(y)\" r=\"\(r)\" fill=\"none\" stroke=\"#FFFFFF\" stroke-opacity=\"0.75\" stroke-width=\"0.3\"/>" + S.circle(x - r * 0.35, y - r * 0.35, r * 0.25, "#FFFFFF", 0.9)
    }.joined())

    // MARK: Forest

    static func broadTree(_ leaf: String, _ light: String, _ trunk: String) -> Sprite {
        Sprite(24, 27, S.path("M10.4 27Q11.4 20 10.8 14H13.4Q13 20 14 27Z", trunk) + S.line("M12 18L7.6 13.6M12.4 17L16.4 13", trunk, 1.1)
            + S.circle(6.4, 11.6, 5.6, leaf) + S.circle(17.6, 11.6, 5.6, leaf) + S.circle(12, 7.4, 7, leaf) + S.circle(12, 13, 5.4, leaf)
            + S.circle(10, 5, 3.6, light, 0.75) + S.circle(5, 9.6, 2.6, light, 0.65) + S.circle(16.4, 9, 2.6, light, 0.6))
    }

    static func bush(_ leaf: String, _ light: String) -> Sprite {
        Sprite(20, 9, S.circle(4.6, 6, 4.2, leaf) + S.circle(10, 4.8, 4.8, leaf) + S.circle(15.6, 6, 4.2, leaf) + S.box(1, 6, 18, 3, leaf) + S.circle(9, 3, 1.9, light, 0.6) + S.circle(4, 4.6, 1.5, light, 0.6) + S.circle(15, 4.4, 1.5, light, 0.6))
    }

    static let mushrooms = Sprite(12, 9, S.path("M4 9Q4.6 6 4.2 4H6.8Q6.4 6 7 9Z", "#FFF1DC") + S.path("M0.8 4.8Q1.2 0.4 5.6 0.4Q10 0.4 10.2 4.8Q5.6 6 0.8 4.8Z", "#E5383B") + S.circle(3.6, 3, 0.8, "#FFFFFF") + S.circle(6.4, 1.9, 0.75, "#FFFFFF") + S.circle(8.2, 3.8, 0.6, "#FFFFFF")
        + S.path("M9 9Q9.3 7.6 9.1 6.8H10.3Q10.1 7.6 10.4 9Z", "#FFF1DC") + S.path("M7.6 7.2Q8 5.2 9.7 5.2Q11.4 5.2 11.8 7.2Z", "#FF8A5B"))

    static let forestDeer = steps.map { Sprite(18, 16, deer($0, coat: "#C98548", shade: "#8A5528") + S.circle(6, 7.6, 0.45, "#FFF1DC") + S.circle(8, 7, 0.45, "#FFF1DC") + S.circle(9.6, 8, 0.45, "#FFF1DC")) }

    static let fox = steps.map { phase in
        let bounce = sin(phase * 4 * .pi) * 0.5
        return Sprite(21, 12, "<g transform=\"translate(0 \(0.6 + bounce))\">" + S.path("M6.4 6Q1.6 1.6 0.6 4.6Q0.4 7.6 6.4 7.6Z", "#F0722C") + S.path("M2.4 3.4Q0.8 3.2 0.6 4.6Q0.6 6 2 6.6Z", "#FFF6E6")
            + S.legs(front: 13.4, back: 7.4, top: 7.4, length: 3.8, phase: phase, swing: 0.95, color: "#5A2E18", far: "#44210F", width: 1)
            + S.oval(10.4, 6.6, 4.6, 2.1, "#F0722C") + S.path("M12.4 7.8L14 3.6L18.2 4.4L16.6 7Z", "#F0722C") + S.path("M14 4L14 0.8L15.8 3Z", "#5A2E18") + S.path("M16 3.4L16.8 0.8L17.6 3.8Z", "#F0722C")
            + S.path("M14.2 3.4Q17.4 2.4 18 4.4L20.4 5.9Q18.6 7.2 15.6 6.8Q13.8 5.8 14.2 3.4Z", "#F0722C") + S.path("M16.4 6.8Q18.4 7.1 20.4 5.9Q18 5.3 16.4 6.8Z", "#FFF6E6") + S.circle(17.4, 4.6, 0.38, "#2A140A") + S.circle(20.3, 5.8, 0.45, "#2A140A") + "</g>")
    }

    static let rabbit = steps.map { phase in
        let hop = max(0, sin(phase * 2 * .pi)), stretch = hop * 1.6
        return Sprite(13, 14, "<g transform=\"translate(0 \(3.6 - hop * 3.4))\">" + S.circle(1.7, 6.8, 1.2, "#FFFFFF") + S.line("M3.6 8.6L\(2.4 - stretch * 0.4) 10M8.4 8.4L\(8.8 + stretch) 10", "#C9B5A0", 1.3)
            + S.oval(5.4, 7, 3.8, 2.7, "#E0CDB8") + S.oval(4, 8, 2, 1.7, "#CDB79E") + S.path("M8 4Q6.4 0.6 7.6 0Q9.2 0.6 9.2 4Z", "#E0CDB8") + S.path("M9.4 3.6Q9.2 0.4 10.4 0.4Q11.4 1.4 10.4 4Z", "#CDB79E")
            + S.circle(9.6, 5.2, 2, "#E0CDB8") + S.circle(10.2, 4.8, 0.4, "#2A1A10") + S.circle(11.5, 5.4, 0.35, "#FF8A8C") + "</g>")
    }

    static func bird(_ body: String, _ wing: String) -> [Sprite] {
        steps.map { phase in
            let flap = cos(phase * 2 * .pi) * 4.4
            return Sprite(13, 12, S.path("M3 6L0.4 4.8L0.8 7.6Z", wing) + S.oval(6, 6.2, 3.4, 1.7, body) + S.circle(9.2, 5.2, 1.6, body) + S.path("M10.6 4.9L12.8 5.4L10.6 6Z", "#FFB02E") + S.circle(9.7, 4.9, 0.36, "#1A1A2A")
                + S.path("M4 5.8Q\(4.4) \(5.6 - flap) \(2.6) \(5.6 - flap)Q\(7.6) \(5.4 - flap * 0.6) 7.6 5.8Z", wing))
        }
    }

    static func butterfly(_ color: String) -> [Sprite] {
        steps.map { phase in
            let open = 0.35 + abs(cos(phase * 2 * .pi)) * 0.65
            return Sprite(7, 7, S.oval(3.5 - 1.7 * open, 2.4, 1.6 * open, 1.8, color) + S.oval(3.5 + 1.7 * open, 2.4, 1.6 * open, 1.8, color) + S.oval(3.5 - 1.3 * open, 4.8, 1.2 * open, 1.3, color, 0.8) + S.oval(3.5 + 1.3 * open, 4.8, 1.2 * open, 1.3, color, 0.8) + S.line("M3.5 1.6V5.6", "#2A1A10", 0.6))
        }
    }

    /// The other picture has closed eyes.
    static func owl(isBlinking: Bool) -> Sprite {
        Sprite(15, 13, S.line("M0.6 12Q8 11 14.6 12.2", "#5B3A29", 1.4) + S.path("M3.6 6Q3 1.6 4 0.8L6 2.2H9L11 0.8Q12 1.6 11.4 6Q12 12 7.5 12Q3 12 3.6 6Z", "#8A6242") + S.path("M5.2 7.4Q7.5 6 9.8 7.4Q10 11.4 7.5 11.4Q5 11.4 5.2 7.4Z", "#D9BB92")
            + S.circle(5.7, 4.6, 1.75, "#FFF1DC") + S.circle(9.3, 4.6, 1.75, "#FFF1DC")
            + (isBlinking ? S.line("M4.7 4.8Q5.7 5.4 6.7 4.8M8.3 4.8Q9.3 5.4 10.3 4.8", "#2A1A10", 0.5) : S.circle(5.8, 4.6, 0.95, "#2A1A10") + S.circle(9.2, 4.6, 0.95, "#2A1A10") + S.circle(6.1, 4.3, 0.3, "#FFFFFF") + S.circle(9.5, 4.3, 0.3, "#FFFFFF"))
            + S.path("M6.9 5.4H8.1L7.5 6.8Z", "#FFB02E"))
    }

    static let squirrel = Sprite(12, 12, S.path("M4 11Q-0.6 10 0.8 4.6Q1.6 0.6 4.4 1.4Q6 2.4 4.4 4Q3 6 5 9Z", "#B5602B") + S.oval(6.6, 8.6, 2.4, 3, "#CF7A3E") + S.oval(7.4, 9, 1.2, 2, "#FFE6C9") + S.circle(8.2, 4.8, 2, "#CF7A3E") + S.path("M7 3.4L7.2 1.6L8.4 2.9Z", "#B5602B")
        + S.circle(8.9, 4.5, 0.38, "#2A1A10") + S.circle(10.1, 5, 0.32, "#2A1A10") + S.line("M7.6 7.6L9.8 7.4", "#B5602B", 0.8) + S.oval(10.4, 7.2, 0.8, 0.95, "#8A5A32"))

    /// The hamster looks out of a hollow log.
    static let logHamster = Sprite(24, 12, S.box(3, 3, 20, 9, "#7A5233", corner: 4.4) + S.line("M12 5.6H20M10.6 8.6H18.6", "#5B3A22", 0.6) + S.oval(6.6, 7.5, 4.6, 4.5, "#C79A66") + S.oval(6.6, 7.5, 3.7, 3.6, "#3A2415") + hamster(6.6, 7.9, 2.9) + S.path("M14 3Q16 0.6 18.6 3Z", "#6DBF4B"))

    // MARK: Fight Night

    static func gate(_ color: String, _ shade: String) -> Sprite {
        Sprite(36, 27, S.box(6.4, 6, 2.6, 21, color) + S.box(27, 6, 2.6, 21, color) + S.box(8.2, 6, 0.8, 21, shade) + S.box(28.8, 6, 0.8, 21, shade) + S.box(5, 9.6, 26, 2, color) + S.path("M0.6 1.2Q18 5 35.4 1.2L34 5.6Q18 7.4 2 5.6Z", shade) + S.path("M0.6 0.6Q18 4.4 35.4 0.6L35 2.8Q18 6 1 2.8Z", color) + S.box(16.6, 5.8, 2.8, 4, "#FFD25E"))
    }

    static func pagoda(_ color: String, _ light: String) -> Sprite {
        Sprite(26, 27, S.line("M13 0.4V4", color, 0.8) + [(4.0, 6.0), (11.0, 8.4), (18.4, 11.0)].map { y, half in
            S.box(13 - half * 0.62, y + 2, half * 1.24, 7, color) + S.box(13 - half * 0.4, y + 3.4, 1.6, 2, light, corner: 0.2) + S.box(13 + half * 0.4 - 1.6, y + 3.4, 1.6, 2, light, corner: 0.2)
                + S.path("M\(13 - half - 1.4) \(y + 1.8)Q\(13 - half * 0.6) \(y + 2) \(13 - half * 0.4) \(y - 1)H\(13 + half * 0.4)Q\(13 + half * 0.6) \(y + 2) \(13 + half + 1.4) \(y + 1.8)Q13 \(y + 3.6) \(13 - half - 1.4) \(y + 1.8)Z", color)
        }.joined())
    }

    static let lantern = Sprite(9, 13, S.line("M4.5 0V2.6M4.5 10.4V13", "#FFD25E", 0.6) + S.circle(4.5, 6.4, 4.4, "#FF7A3D", 0.28) + S.oval(4.5, 6.4, 3.3, 3.7, "#F0402F") + S.oval(4.5, 6.4, 1.5, 3.7, "#FF7A4D") + S.box(3, 2.2, 3, 1, "#3A1F1F", corner: 0.4) + S.box(3, 9.7, 3, 1, "#3A1F1F", corner: 0.4))

    static let spark = Sprite(15, 15, S.path("M7.5 0L9 5L14 2.6L10.8 7.2L15 9L10 9.6L11 14.6L7.4 11L4 14.4L4.6 9.6L0 8.6L4.4 6.6L1.6 2L6.2 4.8Z", "#FFD84D") + S.path("M7.5 3.4L8.4 6.2L11.4 5L9.4 7.6L11.8 8.8L8.8 9L9 11.8L7.2 9.8L5 11.6L5.8 8.8L3.2 8.2L5.8 7.2L4.6 4.8L7 6.2Z", "#FFFFFF"))
    static let puff = Sprite(26, 20, [(13.0, 10.0, 7.0), (6, 12, 5), (20, 12, 5), (9, 6, 4.6), (17.4, 5.6, 4.6), (4, 16, 3.4), (22, 16.4, 3.2), (13, 15.6, 4)].map { S.circle($0, $1, $2, "#E9DDF5") + S.circle($0 - $2 * 0.2, $1 - $2 * 0.25, $2 * 0.6, "#FFFFFF") }.joined())
    static let throwingStar = Sprite(6, 6, S.path("M3 0L3.8 2.2L6 3L3.8 3.8L3 6L2.2 3.8L0 3L2.2 2.2Z", "#E6ECFF") + S.circle(3, 3, 0.6, "#3A3F5E"))
    static let scroll = Sprite(9, 5, S.box(0.4, 0.6, 8.2, 3.8, "#C4252E", corner: 1) + S.box(1.6, 0.4, 5.8, 4.2, "#FFE27A") + S.box(4, 0.4, 1, 4.2, "#C4252E"))
    static let shine = Sprite(18, 14, S.circle(9, 7, 6.6, "#FFE27A", 0.16) + S.circle(9, 7, 4.4, "#FFE27A", 0.2))
    static let pedestal = Sprite(12, 6, S.box(0.6, 0, 10.8, 1.6, "#B9A3C9", corner: 0.4) + S.box(2.2, 1.6, 7.6, 3, "#8D779F") + S.box(1, 4.4, 10, 1.6, "#B9A3C9", corner: 0.4))
    static let crates = Sprite(20, 11, [(0.4, 4.6), (10, 4.6), (5.2, 0.2)].map { x, y in
        let height = y > 1 ? 6.4 : 4.6
        return S.box(x, y, 9.4, height, "#A8703C", corner: 0.4) + S.line("M\(x + 0.9) \(y + 0.9)H\(x + 8.5)V\(y + height - 0.9)H\(x + 0.9)ZL\(x + 8.5) \(y + height - 0.9)", "#6E4522", 0.7)
    }.joined())

    /// The hamster guards the scroll, more or less.
    static func guardian(isAwake: Bool) -> Sprite {
        let face = hamster(7.5, 7.4, 5)
        return Sprite(15, 17, S.path("M2.6 17Q2 11 7.5 11Q13 11 12.4 17Z", "#C4252E") + S.box(2.8, 14, 9.4, 1.2, "#FFD25E") + face
            + (isAwake ? S.circle(7.5, 10.9, 0.9, "#7A1F1F") : S.circle(5.5, 6.9, 1.15, "#FFC247") + S.circle(9.5, 6.9, 1.15, "#FFC247") + S.line("M4.4 6.9Q5.5 7.8 6.5 6.9M8.5 6.9Q9.6 7.8 10.6 6.9", "#3A1F05", 0.6))
            + S.path("M2.6 4.4Q7.5 -1.4 12.4 4.4Q7.5 2.8 2.6 4.4Z", "#8A2430") + S.circle(7.5, 1, 0.9, "#FFD25E"))
    }
    static let hamsterBall = Sprite(24, 24, S.circle(12, 12, 11.6, "#BFEAFF", 0.35) + hamster(12, 13, 7) + S.path("M7.6 10.6L10.6 11.8M16.4 10.6L13.4 11.8", "none") + S.line("M7.4 9.8L10.8 11.2M16.6 9.8L13.2 11.2", "#3A1F05", 0.9) + S.line("M10.6 17.4Q12 16.6 13.4 17.4", "#3A1F05", 0.7))
    static let ballShell = Sprite(24, 24, "<circle cx=\"12\" cy=\"12\" r=\"11\" fill=\"none\" stroke=\"#E4F7FF\" stroke-width=\"1.2\"/>" + S.line("M4.4 4.6Q12 9.6 19.6 4.6M4.4 19.4Q12 14.4 19.6 19.4", "#E4F7FF", 0.8, 0.8) + S.oval(5.4, 12, 1, 2.2, "#FFFFFF", 0.7))

    // MARK: Space

    static let ringPlanet = Sprite(34, 22, S.line("M3.4 16.4Q1 14.6 8 10.6", "#FFE0A8", 1.6) + S.circle(17, 11, 8.4, "#E08A5B") + S.path("M9 8.4Q17 11 25 8Q25.4 10 25.3 11.4Q17 13.6 8.7 11.4Q8.6 10 9 8.4Z", "#F2B27C") + S.path("M10.4 16.2Q17 17.6 23.6 16.2Q21 19.4 17 19.4Q13 19.4 10.4 16.2Z", "#C46B40")
        + S.path("M17 2.6A8.4 8.4 0 0 1 17 19.4A11 11 0 0 0 17 2.6Z", "#5A2440", 0.25) + S.line("M3.4 16.4Q9 18.4 21 12.6Q32.6 6.6 30.6 5.2Q29.4 4.2 25 5.4", "#FFE0A8", 1.6) + S.line("M5 15.2Q11 16 20.4 11.4Q28 7.6 28.6 6.4", "#C99A62", 0.6))
    static func planet(_ base: String, _ spot: String) -> Sprite {
        Sprite(14, 14, S.circle(7, 7, 6.6, base) + S.oval(4.8, 5, 2.4, 1.4, spot) + S.oval(9.6, 8.6, 2.6, 1.7, spot) + S.oval(5.4, 10.8, 1.6, 0.9, spot) + S.path("M7 0.4A6.6 6.6 0 0 1 7 13.6A8.6 8.6 0 0 0 7 0.4Z", "#10103A", 0.28))
    }
    static let rocket = steps.map { phase in
        let flame = 3 + abs(sin(phase * 2 * .pi)) * 3.4
        return Sprite(36, 14, S.path("M9 5L\(9 - flame - 2.4) 7L9 9Z", "#FF8A2B") + S.path("M9 5.8L\(9 - flame) 7L9 8.2Z", "#FFE46B") + S.path("M14 4.4L8.4 0.8V5.4ZM14 9.6L8.4 13.2V8.6Z", "#D9363E") + S.path("M9 4Q20 1.4 27 3.4Q32 5 35 7Q32 9 27 10.6Q20 12.6 9 10Z", "#F4F6FF") + S.path("M9 8Q24 10 34 7.6Q31 9.4 27 10.6Q20 12.6 9 10Z", "#C5CCE8")
            + S.path("M28 3.7Q32.4 5.2 35 7Q32.4 8.8 28 10.3Q29.6 7 28 3.7Z", "#D9363E") + S.circle(22.4, 7, 3, "#5B6BA8") + S.circle(22.4, 7, 2.4, "#9BE4FF") + hamster(22.4, 7.4, 1.7) + S.box(11.6, 4, 1.4, 6.2, "#D9363E"))
    }
    static let ufo = Sprite(28, 13, S.path("M8 6Q8 0.6 14 0.6Q20 0.6 20 6Z", "#A8F0FF", 0.85) + S.circle(14, 4.6, 2.2, "#7BE07B") + S.circle(13.2, 4.2, 0.55, "#1A2A1A") + S.circle(14.9, 4.2, 0.55, "#1A2A1A") + S.oval(14, 7.8, 13.4, 3.4, "#8E93B8") + S.oval(14, 6.8, 12.4, 2.4, "#C3C8E6")
        + [4.0, 9, 14, 19, 24].enumerated().map { S.circle($1, 8.2 + ($0 == 2 ? 0.9 : $0 % 2 == 1 ? 0.6 : 0), 0.9, ["#FFD84D", "#FF6B8A"][$0 % 2]) }.joined())
    static let beam = Sprite(24, 18, S.path("M9 0H15L24 18H0Z", "#D8FF8A", 0.4) + S.path("M11 0H13L17 18H7Z", "#F4FFD0", 0.4))
    static let cow = Sprite(12, 8, S.line("M3 5V7.6M4.4 5V7.6M8 5V7.6M9.2 5V7.6M1.6 3Q0.4 4 1 6", "#3A2A2A", 0.8) + S.box(1.8, 1.8, 8, 4, "#FFFFFF", corner: 1.8) + S.oval(4.6, 3.2, 1.4, 1, "#3A2A2A") + S.oval(8, 4.6, 1, 0.8, "#3A2A2A") + S.oval(10.4, 2.4, 1.5, 1.4, "#FFFFFF") + S.oval(11.2, 3, 0.8, 0.7, "#FFB0B8") + S.circle(10.2, 2, 0.3, "#22151A"))
    static let astronaut = Sprite(17, 21, S.box(2.4, 10, 5, 7, "#AEB6D6", corner: 1.4) + S.line("M7 17.4L5.8 20M10.6 17.4L12.4 19.6", "#F4F6FF", 2.6) + S.line("M5.8 12.4L2.2 10.4M11.6 12.4L15.2 9.4", "#F4F6FF", 2.3) + S.box(4.6, 10, 8, 8.4, "#F4F6FF", corner: 2.6) + S.box(6.8, 13.4, 3.6, 2.4, "#5B6BA8", corner: 0.5) + S.circle(7.8, 14.6, 0.5, "#FF6B6B") + S.circle(9.3, 14.6, 0.5, "#7BE07B")
        + S.circle(8.6, 6, 5.8, "#F4F6FF") + S.circle(8.6, 6.2, 4.7, "#2B3566") + hamster(8.6, 7, 3.5) + S.line("M5.4 4.4Q6.4 2.8 8 2.4", "#FFFFFF", 0.7, 0.85))
    static let satellite = Sprite(26, 11, S.box(0.4, 2.4, 9, 6, "#3E63C9", corner: 0.4) + S.box(16.6, 2.4, 9, 6, "#3E63C9", corner: 0.4) + S.line("M3.4 2.4V8.4M6.4 2.4V8.4M0.4 5.4H9.4M19.6 2.4V8.4M22.6 2.4V8.4M16.6 5.4H25.6", "#A9C2FF", 0.4) + S.line("M9.4 5.4H16.6", "#C5CCE8", 1) + S.box(10.2, 2, 5.6, 6.8, "#E8C26A", corner: 0.8) + S.path("M11 9.4H15L14 11H12Z", "#F4F6FF"))
    static let comet = Sprite(34, 7, S.path("M31 1.6Q12 2.4 0.4 3.5Q12 4.6 31 5.4Z", "#CFE6FF", 0.35) + S.path("M31 2.4Q18 3 10 3.5Q18 4 31 4.6Z", "#FFFFFF", 0.6) + S.circle(31, 3.5, 2, "#FFFFFF"))
}
