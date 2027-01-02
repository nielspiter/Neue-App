import CoreGraphics
import Foundation

// Beschriftung am Teller der neuen Gestaltung (`LookVariant.bold`): reine Geometrie, in den Tests geprüft.
// Die Namen stehen waagerecht neben dem Teller, jeder an seinem Feld: vier in den Ecken, die der runde Teller frei lässt, Protein darüber,
// Calcium darunter. Zum Namen gehört der Stand mit Zeichen und Wort. Alle Lagen in Punkten von der Tellermitte aus, y nach unten.

/// Was an einem Feld stehen soll.
struct PlateLabelNeed: Equatable, Sendable {
    var nutrient: Nutrient
    var level: Int
    var name: String
    /// „gut“, „etwas“, „noch Platz“; leer am Teller vor der ersten Mahlzeit.
    var word: String
    var hasPlus = false
}

/// Im leeren Feld: das Pluszeichen, dazu das Wort in ein bis drei Zeilen, wenn es neben dem Teller keinen Platz hat.
struct FieldNote: Equatable, Sendable {
    var lines: [String]
    /// Umriss jeder Zeile, von oben.
    var rows: [CGRect]
    var size: CGFloat
    var plus: CGRect?
}

/// Fertige Beschriftung eines Felds.
struct PlateLabel: Equatable, Sendable {
    var name: CGRect
    var nameSize: CGFloat
    /// Der Stand, in ein oder zwei Zeilen; das Zeichen steht vor der ersten. Leer: Das Wort steht im Feld.
    var lines: [String] = []
    var rows: [CGRect] = []
    var wordSize: CGFloat
    /// -1 linksbündig, 0 mittig, 1 rechtsbündig.
    var side: Int
    var note: FieldNote?

    var hasWord: Bool { !lines.isEmpty }
    var box: CGRect { rows.reduce(name) { $0.union($1) } }
}

enum PlateLabels {
    /// Schriftgrößen von groß nach klein. Die erste Stufe, in der alles passt, gilt für alle sechs Namen.
    private struct Step {
        var name: CGFloat
        var word: CGFloat
    }

    private static let steps: [Step] = [Step(name: 17, word: 15), Step(name: 16, word: 15), Step(name: 15, word: 14), Step(name: 14, word: 13)]

    /// Essfläche als Anteil des Tellers.
    static let wellShare: CGFloat = 0.88
    static let gap: CGFloat = 5
    /// Streifen über und unter dem Teller für Protein und Calcium.
    static let band: CGFloat = 24
    /// Luft zwischen Schrift und Teller.
    static let air: CGFloat = 4
    /// Zwischen Name und Stand, wenn beide in einer Zeile stehen.
    static let space: CGFloat = 7
    /// Unter diesem Halbmesser passt die Schrift nicht mehr in jeder Sprache.
    static let smallest: CGFloat = 108

    /// Platz für das Zeichen vor dem Wort samt Abstand.
    static func signRoom(_ size: CGFloat) -> CGFloat { (size * 1.15).rounded(.up) + 4 }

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

    /// Alles zwischen den gemessenen Teilen: Luft oben 4, über dem Teller, um den Satz, über den Zeilen und 10 über dem Knopf,
    /// dazu die zwei Streifen für Protein und Calcium.
    static func fixed(isLow: Bool) -> CGFloat { (isLow ? 46 : 56) + band * 2 }

    /// Was nach dem Teller übrig bleibt, rückt die Zeilen nach unten zum Knopf.
    static func slack(page: CGSize, head: CGFloat, rows: CGFloat, radius: CGFloat, isLow: Bool) -> CGFloat {
        guard page.height > 0 else { return 0 }
        let left: CGFloat = page.height - head - rows - fixed(isLow: isLow) - radius * 2.06
        return min(max(left, 0), 48).rounded(.down)
    }

    // MARK: Anordnung

    /// Alle Beschriftungen oder `nil`, wenn eine nicht passt: Dann steht die Liste unter dem Teller.
    /// `half` = halbe Breite, die neben der Tellermitte frei ist. `measure` = Breite eines Texts in dieser Größe, `true` für halbfett.
    static func plan(_ needs: [PlateLabelNeed], radius: CGFloat, half: CGFloat,
                     measure: (String, CGFloat, Bool) -> CGFloat) -> [Nutrient: PlateLabel]? {
        // Leere Felder sehen gleich aus: Hat „noch Platz“ bei einem daneben keinen Platz, steht es bei allen im Feld.
        for isOutside in [true, false] {
            for step in steps {
                for isWrapped in [false, true] {
                    if let found = plan(needs, step: step, isOutside: isOutside, isWrapped: isWrapped, radius: radius, half: half, measure: measure) {
                        return found
                    }
                }
            }
        }
        return nil
    }

    private static func plan(_ needs: [PlateLabelNeed], step: Step, isOutside: Bool, isWrapped: Bool, radius: CGFloat, half: CGFloat,
                             measure: (String, CGFloat, Bool) -> CGFloat) -> [Nutrient: PlateLabel]? {
        var out: [Nutrient: PlateLabel] = [:]
        for need in needs {
            let hasWord: Bool = !need.word.isEmpty && (need.level > 0 || isOutside)
            var label: PlateLabel = draft(need, hasWord: hasWord, isWrapped: isWrapped, step: step, measure: measure)
            if need.level == 0, !need.word.isEmpty {
                if hasWord {
                    if need.hasPlus { label.note = plusOnly(need, radius: radius) }
                } else {
                    guard let found = fieldNote(need, radius: radius, measure: measure) else { return nil }
                    label.note = found
                }
            }
            out[need.nutrient] = label
        }
        guard settle(&out, radius: radius, half: half) else { return nil }
        return out
    }

    // MARK: Neben dem Teller

    private static func order(_ nutrient: Nutrient) -> Int { Nutrient.plateOrder.firstIndex(of: nutrient) ?? 0 }

    /// Maße einer Beschriftung, linke obere Ecke bei 0. An den Seiten steht der Stand unter dem Namen, oben und unten daneben.
    private static func draft(_ need: PlateLabelNeed, hasWord: Bool, isWrapped: Bool, step: Step,
                              measure: (String, CGFloat, Bool) -> CGFloat) -> PlateLabel {
        let index: Int = order(need.nutrient)
        let side: Int = index % 3 == 0 ? 0 : index < 3 ? 1 : -1
        let nameHeight: CGFloat = (step.name * 1.22).rounded(.up)
        let wordHeight: CGFloat = (step.word * 1.22).rounded(.up)
        var label = PlateLabel(name: CGRect(x: 0, y: 0, width: measure(need.name, step.name, true).rounded(.up), height: nameHeight),
                               nameSize: step.name, wordSize: step.word, side: side)
        guard hasWord else { return label }
        let choices: [[String]] = splits(need.word)
        label.lines = side != 0 && isWrapped && choices.count > 1 ? choices[1] : [need.word]
        for (place, line) in label.lines.enumerated() {
            let width: CGFloat = measure(line, step.word, false).rounded(.up) + (place == 0 ? signRoom(step.word) : 0)
            let y: CGFloat = side == 0 ? (nameHeight - wordHeight) / 2 : nameHeight + CGFloat(place) * wordHeight
            label.rows.append(CGRect(x: side == 0 ? label.name.maxX + space : 0, y: y, width: width, height: wordHeight))
        }
        return label
    }

    /// Setzt alle sechs an ihren Platz. Die Ecken rücken so nah an ihr Feld, wie es der Teller zulässt, links und rechts auf gleicher Höhe.
    private static func settle(_ labels: inout [Nutrient: PlateLabel], radius: CGFloat, half: CGFloat) -> Bool {
        for isUpper in [true, false] {
            let pair: [Nutrient] = labels.keys.filter { (order($0) == 1 || order($0) == 5) == isUpper && order($0) % 3 != 0 }
            var top: CGFloat = isUpper ? -radius * 0.5 : radius * 0.5
            for nutrient in pair {
                guard let label = labels[nutrient],
                      let found = corner(label.box.size, isUpper: isUpper, radius: radius, half: half) else { return false }
                top = isUpper ? min(top, found) : max(top, found)
            }
            for nutrient in pair {
                guard let label = labels[nutrient] else { continue }
                let moved: PlateLabel = place(label, top: top, half: half)
                if !isUpper, moved.box.maxY > radius + band { return false }
                labels[nutrient] = moved
            }
        }
        for nutrient in labels.keys where order(nutrient) % 3 == 0 {
            guard let label = labels[nutrient] else { continue }
            let top: CGFloat = order(nutrient) == 0 ? -radius - label.box.height - 2 : radius + 2
            labels[nutrient] = place(label, top: top, half: half)
        }
        let boxes: [CGRect] = labels.values.map(\.box)
        for (index, box) in boxes.enumerated() {
            guard box.minX >= -half, box.maxX <= half else { return false }
            if boxes[(index + 1)...].contains(where: { $0.insetBy(dx: -8, dy: 0).intersects(box) }) { return false }
        }
        return true
    }

    /// Oberkante einer Beschriftung am Seitenrand, die den Teller gerade nicht berührt; `nil`, wenn sie dafür zu breit ist.
    private static func corner(_ size: CGSize, isUpper: Bool, radius: CGFloat, half: CGFloat) -> CGFloat? {
        let inner: CGFloat = half - size.width
        guard inner > 0 else { return nil }
        let far: CGFloat = radius + air
        let away: CGFloat = inner >= far ? 0 : (far * far - inner * inner).squareRoot()
        let top: CGFloat = isUpper ? -max(away, radius * 0.5) - size.height : max(away, radius * 0.5)
        let isInside: Bool = isUpper ? top >= -radius - band : top + size.height <= radius + band
        return isInside ? top : nil
    }

    private static func place(_ label: PlateLabel, top: CGFloat, half: CGFloat) -> PlateLabel {
        var out: PlateLabel = label
        let width: CGFloat = label.box.width
        func move(_ box: CGRect) -> CGRect {
            switch label.side {
            case -1: return box.offsetBy(dx: -half, dy: top)
            case 1: return box.offsetBy(dx: half - box.width, dy: top)
            default: return box.offsetBy(dx: -width / 2, dy: top)
            }
        }
        out.name = move(label.name)
        out.rows = label.rows.map(move)
        return out
    }

    // MARK: Im leeren Feld

    /// Nur das Pluszeichen: Das Wort steht schon neben dem Teller.
    private static func plusOnly(_ need: PlateLabelNeed, radius: CGFloat) -> FieldNote {
        let angle: CGFloat = CGFloat(order(need.nutrient)) * .pi / 3
        let far: CGFloat = radius * wellShare * 0.6
        let side: CGFloat = (radius * 0.27).rounded()
        return FieldNote(lines: [], rows: [], size: 0, plus: CGRect(x: sin(angle) * far - side / 2, y: -cos(angle) * far - side / 2, width: side, height: side))
    }

    private static func fieldNote(_ need: PlateLabelNeed, radius: CGFloat, measure: (String, CGFloat, Bool) -> CGFloat) -> FieldNote? {
        let index: Int = order(need.nutrient)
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
