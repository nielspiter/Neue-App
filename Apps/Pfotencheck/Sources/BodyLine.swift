import CoreGraphics

/// Körperlinien der Tierarten in einem Feld von 320 x 230 Punkten (Boden bei y = 220, Blick nach links).
/// Erzeugt mit `tools/koerperlinien.py`; dort zeichnen, nicht hier.
struct BodyLine {
    struct Knot {
        let x: CGFloat
        let y: CGFloat
        let corner: Bool
        init(_ x: CGFloat, _ y: CGFloat, corner: Bool = false) {
            self.x = x
            self.y = y
            self.corner = corner
        }
        var point: CGPoint { CGPoint(x: x, y: y) }
    }

    static let size = CGSize(width: 320, height: 230)

    let outline: [Knot]
    /// Teile hinter dem Körper: die Beine der anderen Seite, das zweite Ohr.
    let behind: [[Knot]]
    /// Striche außerhalb des Körpers (Vogelbeine).
    let strokes: [[Knot]]
    /// Striche auf dem Körper.
    let inner: [[Knot]]
    let eye: CGPoint?
    let nose: CGPoint?

    static func of(_ species: Species) -> BodyLine {
        switch species {
        case .dog: return dog
        case .cat: return cat
        case .rabbit: return rabbit
        case .small_pet: return smallPet
        case .bird: return bird
        case .other: return other
        }
    }

    private static let dog = BodyLine(
        outline: [.init(17, 82), .init(24, 71), .init(42, 65), .init(55, 58), .init(63, 44), .init(80, 33), .init(100, 34), .init(115, 48), .init(132, 64), .init(156, 72), .init(192, 75), .init(226, 75), .init(248, 82), .init(264, 82), .init(282, 66), .init(296, 42), .init(306, 34), .init(309, 46), .init(300, 74), .init(286, 96), .init(277, 112), .init(277, 134), .init(272, 154), .init(280, 172), .init(277, 194), .init(273, 212), .init(268, 220), .init(247, 220), .init(243, 213), .init(253, 205), .init(257, 190), .init(253, 174), .init(240, 162), .init(227, 148), .init(206, 143), .init(180, 151), .init(153, 158), .init(146, 174), .init(142, 196), .init(140, 213), .init(135, 220), .init(114, 220), .init(110, 213), .init(121, 205), .init(122, 186), .init(117, 162), .init(105, 138), .init(93, 116), .init(81, 101), .init(65, 96), .init(44, 98), .init(27, 96), .init(19, 90)],
        behind: [
            [.init(157, 158), .init(162, 176), .init(161, 198), .init(150, 214), .init(153, 220), .init(170, 220), .init(174, 213), .init(175, 194), .init(180, 172), .init(183, 152)],
            [.init(236, 160), .init(234, 176), .init(228, 192), .init(228, 206), .init(217, 214), .init(220, 220), .init(238, 220), .init(242, 214)]
        ],
        strokes: [],
        inner: [
            [.init(84, 42), .init(98, 41), .init(109, 54), .init(111, 76), .init(103, 89), .init(93, 83), .init(87, 66), .init(83, 52), .init(84, 42)],
            [.init(28, 88), .init(38, 90), .init(48, 87)]
        ],
        eye: CGPoint(x: 61, y: 64),
        nose: CGPoint(x: 20, y: 81)
    )

    private static let cat = BodyLine(
        outline: [.init(28, 84), .init(33, 71), .init(39, 61), .init(39, 37, corner: true), .init(55, 50), .init(71, 49), .init(86, 36, corner: true), .init(89, 58), .init(98, 76), .init(116, 88), .init(144, 93), .init(178, 92), .init(212, 92), .init(240, 99), .init(258, 106), .init(276, 100), .init(289, 80), .init(291, 54), .init(286, 32), .init(294, 22), .init(304, 32), .init(308, 58), .init(303, 90), .init(288, 118), .init(271, 134), .init(267, 154), .init(272, 172), .init(268, 194), .init(265, 212), .init(260, 220), .init(239, 220), .init(236, 213), .init(246, 206), .init(248, 190), .init(243, 176), .init(230, 166), .init(214, 156), .init(188, 157), .init(160, 161), .init(140, 164), .init(134, 180), .init(131, 198), .init(130, 213), .init(125, 220), .init(106, 220), .init(103, 213), .init(113, 206), .init(114, 188), .init(109, 166), .init(97, 146), .init(84, 126), .init(74, 112), .init(56, 109), .init(39, 103), .init(29, 95)],
        behind: [
            [.init(146, 163), .init(150, 180), .init(149, 200), .init(139, 214), .init(142, 220), .init(158, 220), .init(162, 213), .init(163, 194), .init(166, 176), .init(170, 160)],
            [.init(226, 164), .init(223, 180), .init(219, 194), .init(219, 206), .init(209, 214), .init(212, 220), .init(230, 220), .init(234, 214)]
        ],
        strokes: [],
        inner: [
            [.init(29, 94), .init(37, 97), .init(45, 93)],
            [.init(50, 89), .init(70, 84)],
            [.init(50, 94), .init(71, 96)]
        ],
        eye: CGPoint(x: 48, y: 75),
        nose: CGPoint(x: 29, y: 85)
    )

    private static let rabbit = BodyLine(
        outline: [.init(40, 130), .init(46, 113), .init(60, 98), .init(76, 90), .init(82, 70), .init(87, 42), .init(97, 21), .init(108, 16), .init(115, 28), .init(113, 54), .init(106, 78), .init(103, 92), .init(116, 104), .init(138, 102), .init(170, 90), .init(204, 88), .init(236, 100), .init(258, 124), .init(268, 152), .init(280, 158), .init(286, 170), .init(278, 182), .init(264, 186), .init(254, 202), .init(240, 214), .init(222, 220), .init(176, 220), .init(164, 215), .init(168, 207), .init(180, 203), .init(158, 205), .init(134, 207), .init(124, 215), .init(116, 220), .init(96, 220), .init(91, 213), .init(102, 206), .init(107, 192), .init(98, 176), .init(86, 163), .init(68, 157), .init(52, 152), .init(42, 142)],
        behind: [
            [.init(106, 86), .init(115, 66), .init(126, 42), .init(137, 26), .init(145, 24), .init(146, 38), .init(139, 62), .init(127, 86), .init(118, 102)]
        ],
        strokes: [],
        inner: [
            [.init(182, 203), .init(170, 186), .init(172, 164), .init(190, 148), .init(214, 146)],
            [.init(44, 139), .init(53, 142), .init(61, 137)]
        ],
        eye: CGPoint(x: 69, y: 118),
        nose: CGPoint(x: 42, y: 131)
    )

    private static let smallPet = BodyLine(
        outline: [.init(30, 160), .init(36, 142), .init(50, 126), .init(70, 115), .init(92, 108), .init(120, 95), .init(158, 87), .init(200, 89), .init(238, 102), .init(266, 128), .init(276, 160), .init(268, 188), .init(252, 205), .init(236, 215), .init(222, 220), .init(202, 220), .init(196, 214), .init(204, 207), .init(180, 209), .init(150, 209), .init(126, 209), .init(120, 216), .init(112, 220), .init(94, 220), .init(90, 214), .init(98, 206), .init(88, 196), .init(66, 189), .init(46, 183), .init(33, 173)],
        behind: [],
        strokes: [],
        inner: [
            [.init(90, 120), .init(103, 109), .init(117, 117), .init(116, 134), .init(103, 142), .init(92, 134), .init(90, 120)],
            [.init(34, 170), .init(44, 173), .init(53, 168)],
            [.init(214, 206), .init(204, 190), .init(208, 170), .init(226, 160)]
        ],
        eye: CGPoint(x: 63, y: 142),
        nose: CGPoint(x: 32, y: 161)
    )

    private static let bird = BodyLine(
        outline: [.init(32, 84, corner: true), .init(48, 72), .init(56, 54), .init(74, 39), .init(97, 38), .init(114, 51), .init(124, 72), .init(146, 91), .init(184, 112), .init(218, 138), .init(254, 166), .init(290, 194), .init(298, 204), .init(286, 207), .init(254, 196), .init(222, 187), .init(196, 184), .init(172, 190), .init(146, 188), .init(120, 178), .init(97, 160), .init(80, 136), .init(71, 112), .init(62, 99), .init(49, 94)],
        behind: [],
        strokes: [
            [.init(140, 187), .init(136, 204), .init(130, 218)],
            [.init(114, 219), .init(130, 218), .init(146, 220)],
            [.init(164, 190), .init(162, 206), .init(157, 218)],
            [.init(142, 220), .init(157, 218), .init(174, 220)]
        ],
        inner: [
            [.init(110, 102), .init(114, 130), .init(134, 154), .init(166, 168), .init(204, 172), .init(238, 173)],
            [.init(49, 72), .init(54, 83), .init(60, 97)]
        ],
        eye: CGPoint(x: 76, y: 61),
        nose: nil
    )

    private static let other = BodyLine(
        outline: [.init(160, 112), .init(186, 120), .init(204, 144), .init(224, 166), .init(228, 190), .init(212, 206), .init(190, 204), .init(160, 198), .init(130, 204), .init(108, 206), .init(92, 190), .init(96, 166), .init(116, 144), .init(134, 120)],
        behind: [
            [.init(99.3, 114.6), .init(102.2, 132.1), .init(94.4, 143.6), .init(80.6, 142.5), .init(68.7, 129.4), .init(65.8, 111.9), .init(73.6, 100.4), .init(87.4, 101.5)],
            [.init(147.9, 73.8), .init(144.9, 93.4), .init(133.2, 102.8), .init(119.6, 96.5), .init(112.1, 78.2), .init(115.1, 58.6), .init(126.8, 49.2), .init(140.4, 55.5)],
            [.init(207.9, 78.2), .init(200.4, 96.5), .init(186.8, 102.8), .init(175.1, 93.4), .init(172.1, 73.8), .init(179.6, 55.5), .init(193.2, 49.2), .init(204.9, 58.6)],
            [.init(251.3, 129.4), .init(239.4, 142.5), .init(225.6, 143.6), .init(217.8, 132.1), .init(220.7, 114.6), .init(232.6, 101.5), .init(246.4, 100.4), .init(254.2, 111.9)]
        ],
        strokes: [],
        inner: [],
        eye: nil,
        nose: nil
    )
}
