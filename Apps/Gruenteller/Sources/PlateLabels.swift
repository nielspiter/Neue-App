import CoreGraphics
import Foundation

// Beschriftung am Teller der neuen Gestaltung (`LookVariant.bold`): reine Geometrie, in den Tests geprüft.
// Alle Namen stehen waagerecht außen neben ihrem Stück: oben und unten in einer Zeile mit der Stufe, an den Seiten die Stufe darunter.
// Alle Lagen in Punkten von der Tellermitte aus, y nach unten.

/// Was an einem Feld stehen soll.
struct PlateLabelNeed: Equatable, Sendable {
    var nutrient: Nutrient
    var name: String
    /// „gut“, „etwas“, „noch Platz“; leer am Beispielteller.
    var word: String
}

/// Fertige Beschriftung eines Felds.
struct PlateLabel: Equatable, Sendable {
    /// Auf welcher Seite des Tellers die Schrift steht.
    enum Side: Equatable, Sendable { case left, middle, right }

    var name: String
    /// Die Stufe in ein bis drei Zeilen; in der Mitte steht sie neben dem Namen.
    var lines: [String]
    var nameSize: CGFloat
    var wordSize: CGFloat
    var side: Side
    /// Umriss der ganzen Beschriftung.
    var box: CGRect
}

enum PlateLabels {
    private struct Step {
        var name: CGFloat
        var word: CGFloat
    }

    /// Die erste Größe, in der alles passt, gilt für alle sechs Namen.
    private static let steps: [Step] = [
        Step(name: 16, word: 15), Step(name: 15, word: 14), Step(name: 14, word: 13), Step(name: 13, word: 12)
    ]

    /// Essfläche: Der Rand trägt keine Schrift und darf schmal sein.
    static let wellShare: CGFloat = 0.88
    static let gap: CGFloat = 5
    /// Luft zwischen Name und Stufe in einer Zeile.
    static let space: CGFloat = 5
    /// Luft zwischen Teller und Schrift.
    static let air: CGFloat = 7
    /// Füllhöhe von „etwas“: die Hälfte bis zur Zielkante.
    static let partReach: CGFloat = 0.5
    /// Kleiner wird der Teller nie; dann rollt die Seite.
    static let smallest: CGFloat = 90
    /// Platz über und unter dem Teller für die Namen oben und unten.
    static let cap: CGFloat = 26

    // MARK: Größe

    /// Halbe Breite, in der Teller und Namen stehen.
    static func half(page: CGSize, margin: CGFloat) -> CGFloat {
        page.width > 0 ? page.width / 2 - margin : 181
    }

    /// Größter Teller, neben dem die Namen Platz haben und unter dem der Satz, der Vorschlag und die Ergänzungen über dem Knopf stehen.
    /// `head` und `rows` sind gemessen, 0 = noch nicht.
    static func radius(page: CGSize, head: CGFloat, rows: CGFloat, isLow: Bool, margin: CGFloat) -> CGFloat {
        guard page.height > 0, page.width > 0 else { return 150 }
        let room: CGFloat = half(page: page, margin: margin)
        let byWidth: CGFloat = room * (room < 150 ? 0.74 : 0.84)
        let free: CGFloat = page.height - head - rows - fixed(isLow: isLow)
        return min(byWidth, max(free / 2, smallest)).rounded(.down)
    }

    /// Luft über der Überschrift. Auf dem kleinen iPhone steht die Uhr direkt darüber, dort etwas mehr.
    static func top(isLow: Bool) -> CGFloat { isLow ? 12 : 4 }

    /// Alles zwischen den gemessenen Teilen: Luft oben, über dem Teller, die Namen oben und unten, der Satz, Luft über den Zeilen und
    /// 10 über dem Knopf.
    static func fixed(isLow: Bool) -> CGFloat {
        let above: CGFloat = isLow ? 4 : 10
        let below: CGFloat = isLow ? 4 : 6
        let caps: CGFloat = cap * 2
        return top(isLow: isLow) + above + caps + below + 34
    }

    /// Was nach dem Teller übrig bleibt, rückt die Zeilen nach unten zum Knopf.
    static func slack(page: CGSize, head: CGFloat, rows: CGFloat, radius: CGFloat, isLow: Bool) -> CGFloat {
        guard page.height > 0 else { return 0 }
        let left: CGFloat = page.height - head - rows - fixed(isLow: isLow) - radius * 2
        return min(max(left, 0), 48).rounded(.down)
    }

    // MARK: Anordnung

    /// Alle Beschriftungen oder `nil`, wenn eine nicht passt: Dann steht die Liste unter dem Teller.
    /// `half` = halbe Breite, `measure` = Breite eines Texts in dieser Größe, `true` für halbfett.
    static func plan(_ needs: [PlateLabelNeed], radius: CGFloat, half: CGFloat,
                     measure: (String, CGFloat, Bool) -> CGFloat) -> [Nutrient: PlateLabel]? {
        for step in steps {
            if let found = plan(needs, step: step, radius: radius, half: half, measure: measure) { return found }
        }
        return nil
    }

    private static func plan(_ needs: [PlateLabelNeed], step: Step, radius: CGFloat, half: CGFloat,
                             measure: (String, CGFloat, Bool) -> CGFloat) -> [Nutrient: PlateLabel]? {
        var out: [Nutrient: PlateLabel] = [:]
        // Oben und unten zuerst: Die seitlichen Namen weichen ihnen aus.
        let middle: [PlateLabelNeed] = needs.filter { index(of: $0.nutrient) % 3 == 0 }
        let sides: [PlateLabelNeed] = needs.filter { index(of: $0.nutrient) % 3 != 0 }
        for need in middle {
            guard let label = middleLabel(need, step: step, radius: radius, half: half, measure: measure) else { return nil }
            out[need.nutrient] = label
        }
        for need in sides {
            let taken: [CGRect] = out.values.map(\.box)
            guard let label = sideLabel(need, taken: taken, step: step, radius: radius, half: half, measure: measure) else { return nil }
            out[need.nutrient] = label
        }
        return out
    }

    static func index(of nutrient: Nutrient) -> Int { Nutrient.plateOrder.firstIndex(of: nutrient) ?? 0 }

    static func lineHeight(_ size: CGFloat) -> CGFloat { (size * 1.2).rounded() }

    private static func middleLabel(_ need: PlateLabelNeed, step: Step, radius: CGFloat, half: CGFloat,
                                    measure: (String, CGFloat, Bool) -> CGFloat) -> PlateLabel? {
        var width: CGFloat = measure(need.name, step.name, true)
        if !need.word.isEmpty { width += space + measure(need.word, step.word, false) }
        guard width <= half * 2 else { return nil }
        let height: CGFloat = lineHeight(step.name)
        let top: CGFloat = index(of: need.nutrient) == 0 ? -radius - air - height : radius + air
        return PlateLabel(name: need.name, lines: need.word.isEmpty ? [] : [need.word], nameSize: step.name, wordSize: step.word, side: .middle,
                          box: CGRect(x: -width / 2, y: top, width: width, height: height))
    }

    /// Neben der Mitte des Stücks; ist dort kein Platz, rückt die Schrift am Rand entlang nach oben oder unten, aber nie aus ihrem Stück heraus.
    private static func sideLabel(_ need: PlateLabelNeed, taken: [CGRect], step: Step, radius: CGFloat, half: CGFloat,
                                  measure: (String, CGFloat, Bool) -> CGFloat) -> PlateLabel? {
        let place: Int = index(of: need.nutrient)
        let isRight: Bool = place < 3
        let isUpper: Bool = place == 1 || place == 5
        let choices: [[String]] = need.word.isEmpty ? [[]] : splits(need.word)
        let nameWidth: CGFloat = measure(need.name, step.name, true)
        var best: PlateLabel?
        var least: CGFloat = .infinity
        for (extra, lines) in choices.enumerated() {
            let width: CGFloat = lines.map { measure($0, step.word, false) }.reduce(nameWidth, max)
            let height: CGFloat = lineHeight(step.name) + lineHeight(step.word) * CGFloat(lines.count)
            guard let spot = sideSpot(CGSize(width: width, height: height), radius: radius, half: half) else { continue }
            // Nicht höher oder tiefer als die Namen oben und unten: Darüber steht die Überschrift, darunter der Satz.
            guard spot.middle + height / 2 <= radius + cap else { continue }
            let x: CGFloat = isRight ? spot.inner : -spot.inner - width
            let y: CGFloat = isUpper ? -spot.middle - height / 2 : spot.middle - height / 2
            let box = CGRect(x: x, y: y, width: width, height: height)
            guard !taken.contains(where: { $0.insetBy(dx: -4, dy: -4).intersects(box) }) else { continue }
            let cost: CGFloat = spot.moved + CGFloat(extra) * 8
            guard cost < least else { continue }
            least = cost
            best = PlateLabel(name: need.name, lines: lines, nameSize: step.name, wordSize: step.word, side: isRight ? .right : .left, box: box)
        }
        return best
    }

    /// Abstand der Schrift von der Senkrechten (`inner`) und ihrer Mitte von der Waagerechten (`middle`).
    private static func sideSpot(_ size: CGSize, radius: CGFloat, half: CGFloat) -> (inner: CGFloat, middle: CGFloat, moved: CGFloat)? {
        let reach: CGFloat = radius + air
        var moved: CGFloat = 0
        while moved <= radius {
            let middle: CGFloat = reach * 0.5 + moved
            let near: CGFloat = max(middle - size.height / 2, 0)
            guard near <= reach * 0.86 else { return nil }
            let inner: CGFloat = (reach * reach - near * near).squareRoot()
            if inner + size.width <= half { return (inner: inner, middle: middle, moved: moved) }
            moved += 1
        }
        return nil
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

    static func corners(_ box: CGRect) -> [CGPoint] {
        [CGPoint(x: box.minX, y: box.minY), CGPoint(x: box.maxX, y: box.minY), CGPoint(x: box.minX, y: box.maxY), CGPoint(x: box.maxX, y: box.maxY)]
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
