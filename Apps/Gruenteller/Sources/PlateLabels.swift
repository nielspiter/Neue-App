import CoreGraphics
import Foundation

// Beschriftung am Teller der neuen Gestaltung (`LookVariant.bold`): reine Geometrie, in den Tests geprüft.
// Die Namen laufen gebogen auf dem Tellerrand, das Wort zur Menge steht daneben. Winkel 0 zeigt nach oben, dann im Uhrzeigersinn.
// Alle Lagen in Punkten von der Tellermitte aus, y nach unten.

/// Was an einem Feld stehen soll.
struct PlateLabelNeed: Equatable, Sendable {
    var nutrient: Nutrient
    var level: Int
    var name: String
    /// „gut“, „etwas“, „noch Platz“; leer am Beispielteller.
    var word: String
    var hasPlus = false
}

/// Ein Zeichen auf dem Rand.
struct RimGlyph: Equatable, Sendable {
    var text: String
    var isName: Bool
    /// Wo es auf dem Rand steht.
    var angle: CGFloat
    /// Wie weit es gedreht ist: unten herum gelesen, damit dort nichts auf dem Kopf steht.
    var turn: CGFloat
}

/// Schrift im leeren Feld: das Wort in ein bis drei Zeilen, dazu das Pluszeichen.
struct FieldNote: Equatable, Sendable {
    var lines: [String]
    /// Umriss jeder Zeile, von oben.
    var rows: [CGRect]
    var size: CGFloat
    var plus: CGRect?
}

/// Fertige Beschriftung eines Felds.
struct PlateLabel: Equatable, Sendable {
    var glyphs: [RimGlyph]
    var nameSize: CGFloat
    var wordSize: CGFloat
    /// Steht die Menge auf dem Rand? Sonst steht sie im Feld.
    var hasWordOnRim: Bool
    var note: FieldNote?
}

enum PlateLabels {
    /// Schriftgrößen auf dem Rand und die halbe Länge, die ein Name samt Wort neben der Senkrechten höchstens hat (in Grad).
    /// Zuerst kleinere Schrift, dann erst mehr Drehung. Die erste Stufe, in der alles passt, gilt für alle sechs Namen.
    private struct Step {
        var name: CGFloat
        var word: CGFloat
        var reach: CGFloat
    }

    private static let steps: [Step] = [
        Step(name: 16, word: 15, reach: 20),
        Step(name: 15, word: 14, reach: 20),
        Step(name: 14, word: 13, reach: 20),
        Step(name: 15, word: 14, reach: 23),
        Step(name: 14, word: 13, reach: 23),
        Step(name: 13, word: 12, reach: 23),
        Step(name: 13, word: 12, reach: 26.6)
    ]

    /// Essfläche: lässt einen Rand, der die Namen trägt.
    static let wellShare: CGFloat = 0.8
    /// Mitte der Schrift auf dem Rand.
    static let rimShare: CGFloat = 0.91
    static let gap: CGFloat = 5
    /// Luft zwischen Name und Wort.
    static let space: CGFloat = 5
    /// Füllhöhe von „etwas“, wie in `PlateView`.
    static let partReach: CGFloat = 0.64
    /// Unter diesem Halbmesser passt die Schrift nicht mehr in jeder Sprache.
    static let smallest: CGFloat = 130

    // MARK: Größe

    /// Größter Teller, der ganz im Bild steht und darunter den Satz, den Vorschlag und die Ergänzungen über dem Knopf lässt.
    /// `head` und `rows` sind gemessen, 0 = noch nicht.
    static func radius(page: CGSize, head: CGFloat, rows: CGFloat, isLow: Bool, margin: CGFloat) -> CGFloat {
        guard page.height > 0, page.width > 0 else { return 150 }
        let byWidth: CGFloat = (page.width - margin * 2) / 2
        let free: CGFloat = page.height - head - rows - fixed(isLow: isLow)
        let byHeight: CGFloat = max(free / 2.06, smallest)
        return min(byWidth, byHeight).rounded(.down)
    }

    /// Alles zwischen den gemessenen Teilen: Luft oben 4, über dem Teller, um den Satz, über den Zeilen und 10 über dem Knopf.
    static func fixed(isLow: Bool) -> CGFloat { isLow ? 46 : 56 }

    /// Was nach dem Teller übrig bleibt, rückt die Zeilen nach unten zum Knopf.
    static func slack(page: CGSize, head: CGFloat, rows: CGFloat, radius: CGFloat, isLow: Bool) -> CGFloat {
        guard page.height > 0 else { return 0 }
        let left: CGFloat = page.height - head - rows - fixed(isLow: isLow) - radius * 2.06
        return min(max(left, 0), 48).rounded(.down)
    }

    // MARK: Anordnung

    /// Alle Beschriftungen oder `nil`, wenn eine nicht passt: Dann steht die Liste unter dem Teller.
    /// `measure` = Breite eines Texts in dieser Größe, `true` für halbfett.
    static func plan(_ needs: [PlateLabelNeed], radius: CGFloat,
                     measure: (String, CGFloat, Bool) -> CGFloat) -> [Nutrient: PlateLabel]? {
        for step in steps {
            if let found = plan(needs, step: step, radius: radius, measure: measure) { return found }
        }
        return nil
    }

    private static func plan(_ needs: [PlateLabelNeed], step: Step, radius: CGFloat,
                             measure: (String, CGFloat, Bool) -> CGFloat) -> [Nutrient: PlateLabel]? {
        // Leere Felder sehen gleich aus: Steht „noch Platz“ bei einem im Feld, dann bei allen, und nie zweimal am selben Feld.
        let open: [PlateLabelNeed] = needs.filter { $0.level == 0 }
        let hasPlus: Bool = open.contains { $0.hasPlus }
        let fitsOpen: Bool = !hasPlus && open.allSatisfy { rim($0, hasWord: true, step: step, radius: radius, measure: measure) != nil }
        var out: [Nutrient: PlateLabel] = [:]
        for need in needs {
            let hasWord: Bool = !need.word.isEmpty && (need.level > 0 || fitsOpen)
            guard let glyphs = rim(need, hasWord: hasWord, step: step, radius: radius, measure: measure) else { return nil }
            var label = PlateLabel(glyphs: glyphs, nameSize: step.name, wordSize: step.word, hasWordOnRim: hasWord, note: nil)
            // Unter dem Pluszeichen steht „noch Platz“ immer.
            if need.level == 0, !need.word.isEmpty, need.hasPlus || !hasWord {
                guard let found = fieldNote(need, radius: radius, measure: measure) else { return nil }
                label.note = found
            }
            out[need.nutrient] = label
        }
        return out
    }

    // MARK: Auf dem Rand

    private static func rim(_ need: PlateLabelNeed, hasWord: Bool, step: Step, radius: CGFloat,
                            measure: (String, CGFloat, Bool) -> CGFloat) -> [RimGlyph]? {
        let index: Int = Nutrient.plateOrder.firstIndex(of: need.nutrient) ?? 0
        let isSide: Bool = index % 3 != 0
        let isUpper: Bool = index == 0 || index == 1 || index == 5
        // Etwas innerhalb der Schriftmitte gemessen: So stoßen die Füße oben nicht zusammen.
        let along: CGFloat = radius * rimShare - step.name * 0.3
        let nameWidth: CGFloat = measure(need.name, step.name, true)
        let wordStart: CGFloat = nameWidth + space
        let width: CGFloat = hasWord && !need.word.isEmpty ? wordStart + measure(need.word, step.word, false) : nameWidth
        let half: CGFloat = width / along / 2
        let most: CGFloat = (isSide ? step.reach : 27) * .pi / 180
        guard half <= most else { return nil }

        // Seitliche Namen rücken in ihrem Feld zur Senkrechten hin: So stehen sie weniger schräg.
        let lean: CGFloat = isSide ? max(44 * .pi / 180, 32 * .pi / 180 + half) : 0
        let middle: CGFloat
        switch index {
        case 0: middle = 0
        case 1: middle = lean
        case 2: middle = .pi - lean
        case 3: middle = .pi
        case 4: middle = .pi + lean
        default: middle = -lean
        }

        var glyphs: [RimGlyph] = []
        func add(_ text: String, from start: CGFloat, size: CGFloat, isName: Bool) {
            var head = ""
            var left: CGFloat = 0
            for character in text {
                head.append(character)
                let right: CGFloat = measure(head, size, isName)
                let shift: CGFloat = (start + (left + right) / 2 - width / 2) / along
                left = right
                if character == " " { continue }
                let angle: CGFloat = isUpper ? middle + shift : middle - shift
                glyphs.append(RimGlyph(text: String(character), isName: isName, angle: angle, turn: isUpper ? angle : angle - .pi))
            }
        }
        add(need.name, from: 0, size: step.name, isName: true)
        if hasWord { add(need.word, from: wordStart, size: step.word, isName: false) }
        return glyphs
    }

    // MARK: Im leeren Feld

    private static func fieldNote(_ need: PlateLabelNeed, radius: CGFloat, measure: (String, CGFloat, Bool) -> CGFloat) -> FieldNote? {
        let index: Int = Nutrient.plateOrder.firstIndex(of: need.nutrient) ?? 0
        let well: CGFloat = radius * wellShare
        let choices: [[String]] = splits(need.word)
        for option in options(hasPlus: need.hasPlus) {
            let side: CGFloat = (radius * option.plus).rounded()
            for lines in choices {
                var sizes: [CGSize] = lines.map { CGSize(width: measure($0, option.size, false), height: (option.size * 1.2).rounded()) }
                let plusAt: Int? = !need.hasPlus ? nil : option.isBelow ? sizes.count : 0
                if let plusAt { sizes.insert(CGSize(width: side, height: side + 6), at: plusAt) }
                guard var rows = place(sizes, plusAt: plusAt, index: index, well: well) else { continue }
                var plus: CGRect?
                if let plusAt {
                    let row: CGRect = rows.remove(at: plusAt)
                    plus = CGRect(x: row.minX, y: row.midY - side / 2, width: side, height: side)
                }
                return FieldNote(lines: lines, rows: rows, size: option.size, plus: plus)
            }
        }
        return nil
    }

    private struct Option {
        var size: CGFloat
        /// Durchmesser des Pluszeichens als Anteil des Tellers.
        var plus: CGFloat
        var isBelow: Bool
    }

    /// Von groß nach klein, Schrift und Pluszeichen im Wechsel. Nur wenn sonst nichts passt, steht das Plus unter dem Wort.
    private static func options(hasPlus: Bool) -> [Option] {
        let sizes: [CGFloat] = [14, 13, 12]
        guard hasPlus else { return sizes.map { Option(size: $0, plus: 0, isBelow: false) } }
        let shares: [CGFloat] = [0.27, 0.24, 0.21, 0.18, 0.15]
        var above: [Option] = []
        for loss in 0...(sizes.count + shares.count - 2) {
            for (down, size) in sizes.enumerated() where loss >= down && loss - down < shares.count {
                above.append(Option(size: size, plus: shares[loss - down], isBelow: false))
            }
        }
        return above + above.map { Option(size: $0.size, plus: $0.plus, isBelow: true) }
    }

    /// Das Wort in einer, zwei und drei Zeilen, jeweils möglichst gleich lang.
    static func splits(_ text: String) -> [[String]] {
        let words: [String] = text.split(separator: " ").map(String.init)
        guard !words.isEmpty else { return [] }
        return (1...min(3, words.count)).map { split(words, lines: $0) }
    }

    private static func split(_ words: [String], lines: Int) -> [String] {
        guard lines > 1 else { return [words.joined(separator: " ")] }
        var best: [String] = []
        var least = Int.max
        for cut in 1...(words.count - lines + 1) {
            let found: [String] = [words[..<cut].joined(separator: " ")] + split(Array(words[cut...]), lines: lines - 1)
            let longest: Int = found.map(\.count).max() ?? 0
            if longest < least {
                least = longest
                best = found
            }
        }
        return best
    }

    /// Beste Stelle für die Zeilen: ganz im Feld, möglichst in dessen Mitte.
    private static func place(_ sizes: [CGSize], plusAt: Int?, index: Int, well: CGFloat) -> [CGRect]? {
        let angle: CGFloat = CGFloat(index) * .pi / 3
        let out = CGPoint(x: sin(angle), y: -cos(angle))
        var best: [CGRect]?
        var least: CGFloat = .infinity
        for step in 0...30 {
            for turn in -6...6 {
                let along: CGFloat = 0.3 + CGFloat(step) * 0.02
                let across: CGFloat = CGFloat(turn) * 0.05
                let cost: CGFloat = abs(along - 0.6) + abs(across) * 0.6
                guard cost < least - 0.0001 else { continue }
                let center = CGPoint(x: (along * out.x - across * out.y) * well, y: (along * out.y + across * out.x) * well)
                let rows: [CGRect] = stack(sizes, around: center)
                let fits: Bool = rows.enumerated().allSatisfy { line, row in
                    if line == plusAt {
                        return isInField(CGPoint(x: row.midX, y: row.midY), index: index, well: well, margin: row.width / 2 + 3)
                    }
                    return corners(row).allSatisfy { isInField($0, index: index, well: well) }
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

    /// Liegt der Punkt mit `margin` Punkten Luft im Feld?
    static func isInField(_ point: CGPoint, index: Int, well: CGFloat, margin: CGFloat = 3) -> Bool {
        let angle: CGFloat = CGFloat(index) * .pi / 3
        let along: CGFloat = point.x * sin(angle) - point.y * cos(angle)
        let across: CGFloat = point.x * cos(angle) + point.y * sin(angle)
        let toSide: CGFloat = along * 0.5 - abs(across) * CGFloat(3).squareRoot() / 2
        return toSide >= gap / 2 + margin && hypot(point.x, point.y) <= well - margin
    }

    // MARK: Beispielteller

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
}
