import CoreGraphics
import Foundation

// Beschriftung im Teller der neuen Gestaltung (`LookVariant.bold`): reine Geometrie, in den Tests geprüft.
// Alle Lagen in Punkten von der Tellermitte aus, y nach unten.

/// Was an einem Feld stehen soll.
struct PlateLabelNeed: Equatable, Sendable {
    enum Content: Equatable, Sendable {
        /// Leeres Feld.
        case empty
        /// Foto oder lose Zutat: füllt das Feld, die Schrift braucht einen hellen Grund.
        case food
        /// Ein freigestelltes Ding (Fläschchen, Tablette, Salz) auf ruhiger Fläche.
        case single
        /// Ruhige Fläche ohne Bild; `note` nennt die Zutat.
        case plain
    }

    var nutrient: Nutrient
    var level: Int
    var content: Content
    var name: String
    var word: String
    var note: String?
    var hasPlus = false
}

/// Fertige Beschriftung eines Felds.
struct PlateLabel: Equatable, Sendable {
    enum Plus: Equatable, Sendable { case none, above, beside }

    /// Umriss aller Zeilen, beim Schild samt Rand.
    var box: CGRect
    /// Umriss jeder Zeile, von oben.
    var rows: [CGRect]
    var isBadge: Bool
    var plus: Plus
    var nameSize: CGFloat
    var wordSize: CGFloat
    /// Der kleine Maßstab steht immer am Namen.
    var hasBars: Bool
    var hasNote: Bool
}

enum PlateLabels {
    /// Schriftgrößen von Name und Wort, dazu wie das Pluszeichen steht. Die erste Stufe, in der alles passt, gilt.
    private struct Step {
        var name: CGFloat
        var word: CGFloat
        var plusBeside: Bool
        var barsAtPlus: Bool
    }

    private static let steps: [Step] = [
        Step(name: 15, word: 14, plusBeside: false, barsAtPlus: true),
        Step(name: 15, word: 13, plusBeside: false, barsAtPlus: true),
        Step(name: 15, word: 13, plusBeside: true, barsAtPlus: true),
        Step(name: 14, word: 13, plusBeside: true, barsAtPlus: true),
        Step(name: 14, word: 13, plusBeside: true, barsAtPlus: false),
        Step(name: 14, word: 12, plusBeside: true, barsAtPlus: true),
        Step(name: 14, word: 12, plusBeside: true, barsAtPlus: false),
        Step(name: 13, word: 12, plusBeside: true, barsAtPlus: true),
        Step(name: 13, word: 12, plusBeside: true, barsAtPlus: false)
    ]

    static let wellShare: CGFloat = 0.84
    static let gap: CGFloat = 5
    /// Füllhöhe von „etwas“, wie in `PlateView`.
    static let partReach: CGFloat = 0.64
    static let barsWidth: CGFloat = 14
    static let bigPlus: CGFloat = 32
    static let smallPlus: CGFloat = 22
    static let smallPlusRoom: CGFloat = 27
    static let badgePad = CGSize(width: 7, height: 3.5)

    // MARK: Schälchen am Tellerrand

    /// Runder Rand des Salzschälchens: Mitte und Halbmesser. Es steht in der Ecke unten rechts und ragt samt Löffel nicht weiter
    /// nach außen als der Teller selbst.
    static func bowl(radius: CGFloat) -> (center: CGPoint, radius: CGFloat) {
        (CGPoint(x: radius * 0.77, y: radius * 0.78), radius * 0.2)
    }

    /// Das ganze Bild samt Löffel, quadratisch.
    static func bowlImage(radius: CGFloat) -> CGRect {
        let round = bowl(radius: radius)
        let side: CGFloat = round.radius * 2.146
        return CGRect(x: round.center.x - side * 0.466, y: round.center.y - side * 0.534, width: side, height: side)
    }

    /// Größter Teller, der ganz im Bild steht: mit etwas Luft an den Seiten und niedrig genug, dass Überschrift, Vorschlag und
    /// Ergänzung (zusammen rund 232 Punkte) ins erste Bild passen. Unter 130 Punkten
    /// passte die Schrift nicht mehr in die Felder (iPhone SE). `viewport` 0 = noch nicht gemessen.
    static func radius(width: CGFloat, viewport: CGFloat) -> CGFloat {
        let byWidth: CGFloat = (width + 14) / 2.207
        let byHeight: CGFloat = viewport > 0 ? max((viewport - 232) / 2.14, 130) : 150
        return max(min(byWidth, byHeight).rounded(.down), 90)
    }

    // MARK: Freigestelltes Ding im Feld

    /// Mitte und Seite des Bilds, damit daneben Platz für die Schrift bleibt. `filled` = Radius der Füllung.
    static func single(index: Int, filled: CGFloat) -> (center: CGPoint, side: CGFloat) {
        let share: CGPoint
        switch index {
        case 0: share = CGPoint(x: 0, y: -0.42)
        case 1: share = CGPoint(x: 0.357, y: -0.274)
        case 2: share = CGPoint(x: 0.39, y: 0.225)
        case 3: share = CGPoint(x: 0, y: 0.42)
        case 4: share = CGPoint(x: -0.44, y: 0.27)
        default: share = CGPoint(x: -0.39, y: -0.225)
        }
        return (CGPoint(x: share.x * filled, y: share.y * filled), filled * 0.48)
    }

    // MARK: Anordnung

    /// Alle Beschriftungen im Teller oder `nil`, wenn eine nicht passt (lange Wörter, kleiner Teller): Dann stehen alle außen.
    /// `measure` = Breite eines Texts in dieser Größe, `true` für halbfett.
    static func plan(_ needs: [PlateLabelNeed], radius: CGFloat, hasBowl: Bool,
                     measure: (String, CGFloat, Bool) -> CGFloat) -> [Nutrient: PlateLabel]? {
        for step in steps {
            if let found = plan(needs, step: step, radius: radius, hasBowl: hasBowl, measure: measure) { return found }
        }
        return nil
    }

    private static func plan(_ needs: [PlateLabelNeed], step: Step, radius: CGFloat, hasBowl: Bool,
                             measure: (String, CGFloat, Bool) -> CGFloat) -> [Nutrient: PlateLabel]? {
        var out: [Nutrient: PlateLabel] = [:]
        for need in needs {
            guard let label = make(need, step: step, radius: radius, hasBowl: hasBowl, measure: measure) else { return nil }
            for other in out.values where other.box.intersects(label.box) {
                let meets = other.rows.contains { row in label.rows.contains { $0.intersects(row) } }
                if meets { return nil }
            }
            out[need.nutrient] = label
        }
        return out
    }

    private static func make(_ need: PlateLabelNeed, step: Step, radius: CGFloat, hasBowl: Bool,
                              measure: (String, CGFloat, Bool) -> CGFloat) -> PlateLabel? {
        let index: Int = Nutrient.plateOrder.firstIndex(of: need.nutrient) ?? 0
        let nameWidth: CGFloat = measure(need.name, step.name, true)
        let wordWidth: CGFloat = measure(need.word, step.word, false)
        let nameHeight: CGFloat = (step.name * 1.2).rounded()
        let wordHeight: CGFloat = (step.word * 1.2).rounded()
        // Über Essen bleibt das Pluszeichen klein am Namen.
        let isBeside: Bool = need.hasPlus && (step.plusBeside || need.level > 0)
        let plus: PlateLabel.Plus = !need.hasPlus ? .none : isBeside ? .beside : .above
        let topHeight: CGFloat = isBeside ? smallPlus + 2 : nameHeight
        let plusWidth: CGFloat = isBeside ? smallPlusRoom : 0

        if !(need.content == .food && need.level == 2) {
            let bars: Bool = !isBeside || step.barsAtPlus
            var sizes: [CGSize] = []
            if plus == .above { sizes.append(CGSize(width: bigPlus, height: bigPlus + 3)) }
            sizes.append(CGSize(width: nameWidth + plusWidth + (bars ? barsWidth : 0), height: topHeight))
            sizes.append(CGSize(width: wordWidth, height: wordHeight))
            let bare = PlateLabel(box: .zero, rows: [], isBadge: false, plus: plus, nameSize: step.name, wordSize: step.word,
                                  hasBars: bars, hasNote: false)
            if let note = need.note, !note.isEmpty {
                let more = sizes + [CGSize(width: measure(note, 12, false), height: 15)]
                if let rows = place(more, need: need, index: index, radius: radius, hasBowl: hasBowl) {
                    return filled(bare, rows: rows, hasNote: true)
                }
            }
            if let rows = place(sizes, need: need, index: index, radius: radius, hasBowl: hasBowl) {
                return filled(bare, rows: rows, hasNote: false)
            }
        }
        // Auf einem leeren Feld wirkte ein Schild wie ein Knopf: Dann lieber alles nach außen.
        guard need.level > 0 else { return nil }
        let width: CGFloat = max(nameWidth + plusWidth + barsWidth, wordWidth) + badgePad.width * 2
        let height: CGFloat = topHeight + wordHeight + badgePad.height * 2
        guard let box = badge(CGSize(width: width, height: height), index: index, radius: radius) else { return nil }
        return PlateLabel(box: box, rows: [box], isBadge: true, plus: plus, nameSize: step.name, wordSize: step.word, hasBars: true, hasNote: false)
    }

    private static func filled(_ label: PlateLabel, rows: [CGRect], hasNote: Bool) -> PlateLabel {
        var out = label
        out.rows = rows
        out.box = rows.dropFirst().reduce(rows[0]) { $0.union($1) }
        out.hasNote = hasNote
        return out
    }

    /// Schild so weit außen, wie es ganz auf dem Teller liegt: So verdeckt es das Essen am wenigsten.
    static func badge(_ size: CGSize, index: Int, radius: CGFloat) -> CGRect? {
        let angle: CGFloat = CGFloat(index) * .pi / 3
        var distance: CGFloat = radius * 0.95
        while distance > radius * 0.42 {
            let x: CGFloat = sin(angle) * distance
            let y: CGFloat = -cos(angle) * distance
            let far: CGFloat = hypot(abs(x) + size.width / 2, abs(y) + size.height / 2)
            if far <= radius - 2 { return CGRect(x: x - size.width / 2, y: y - size.height / 2, width: size.width, height: size.height) }
            distance -= 1
        }
        return nil
    }

    /// Beste Stelle für freie Schrift: ganz im Feld, nicht auf dem Essen, nicht auf dem Ding, mit Abstand zum Schälchen.
    private static func place(_ sizes: [CGSize], need: PlateLabelNeed, index: Int, radius: CGFloat, hasBowl: Bool) -> [CGRect]? {
        let well: CGFloat = radius * wellShare
        let reach: CGFloat = need.level == 2 ? 1 : partReach
        var thing: CGRect?
        if need.content == .single, need.level > 0 {
            let shown = single(index: index, filled: well * reach)
            thing = CGRect(x: shown.center.x - shown.side * 0.3, y: shown.center.y - shown.side / 2, width: shown.side * 0.6, height: shown.side)
        }
        let food: CGFloat = need.content == .food && need.level > 0 ? well * reach + 2 : 0
        let round = bowl(radius: radius)
        let angle: CGFloat = CGFloat(index) * .pi / 3
        let out = CGPoint(x: sin(angle), y: -cos(angle))
        let wanted: CGFloat = need.level == 0 ? 0.64 : 0.8
        var best: [CGRect]?
        var least: CGFloat = .infinity
        for step in 0...30 {
            for turn in -6...6 {
                let along: CGFloat = 0.3 + CGFloat(step) * 0.02
                let across: CGFloat = CGFloat(turn) * 0.04
                let cost: CGFloat = abs(along - wanted) + abs(across) * 0.6
                guard cost < least - 0.0001 else { continue }
                let center = CGPoint(x: (along * out.x - across * out.y) * well, y: (along * out.y + across * out.x) * well)
                let rows = stack(sizes, around: center)
                let fits: Bool = rows.allSatisfy { row in
                    guard corners(row).allSatisfy({ isInField($0, index: index, well: well) }) else { return false }
                    if hasBowl, distance(row, round.center) < round.radius + 8 { return false }
                    if let thing, thing.intersects(row) { return false }
                    return food == 0 || distance(row, .zero) >= food
                }
                guard fits else { continue }
                best = rows
                least = cost
            }
        }
        return best
    }

    private static func stack(_ sizes: [CGSize], around center: CGPoint) -> [CGRect] {
        let height: CGFloat = sizes.reduce(0) { $0 + $1.height }
        var y: CGFloat = center.y - height / 2
        var rows: [CGRect] = []
        for size in sizes {
            rows.append(CGRect(x: center.x - size.width / 2, y: y, width: size.width, height: size.height))
            y += size.height
        }
        return rows
    }

    static func corners(_ box: CGRect) -> [CGPoint] {
        [CGPoint(x: box.minX, y: box.minY), CGPoint(x: box.maxX, y: box.minY), CGPoint(x: box.minX, y: box.maxY), CGPoint(x: box.maxX, y: box.maxY)]
    }

    /// Abstand eines Punkts vom Rechteck, 0 = darin.
    static func distance(_ box: CGRect, _ point: CGPoint) -> CGFloat {
        let x: CGFloat = min(max(point.x, box.minX), box.maxX)
        let y: CGFloat = min(max(point.y, box.minY), box.maxY)
        return hypot(x - point.x, y - point.y)
    }

    /// Liegt der Punkt mit 3 Punkten Luft im Feld?
    static func isInField(_ point: CGPoint, index: Int, well: CGFloat, margin: CGFloat = 3) -> Bool {
        let angle: CGFloat = CGFloat(index) * .pi / 3
        let along: CGFloat = point.x * sin(angle) - point.y * cos(angle)
        let across: CGFloat = point.x * cos(angle) + point.y * sin(angle)
        let toSide: CGFloat = along * 0.5 - abs(across) * CGFloat(3).squareRoot() / 2
        return toSide >= gap / 2 + margin && hypot(point.x, point.y) <= well - margin
    }
}
