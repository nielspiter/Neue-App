import CoreGraphics

/// Rechnet, welches Fach wie viel Platz in der Dose bekommt. Fläche = Netto-Kohlenhydrate, Innenbreite = Tagesbudget.
enum BoxLayout {
    struct Slot: Equatable {
        /// Stelle der Mahlzeit in der übergebenen Liste.
        let index: Int
        let rect: CGRect
    }

    /// Ab so viel Gramm bekommt eine Mahlzeit ein Fach. Darunter braucht sie keinen Platz.
    static let smallestMeal = 0.5

    /// Fachregel: Reihenfolge nach Uhrzeit, von links. Die nächste Mahlzeit kommt unter die vorige, wenn das schmalste Fach
    /// dadurch weniger schmal wird, sonst rechts daneben.
    static func columns(_ nets: [Double], pointsPerGram: CGFloat, height: CGFloat) -> [[Int]] {
        guard pointsPerGram > 0, height > 0 else { return [] }
        var result: [[Int]] = []
        for index in nets.indices where nets[index] >= smallestMeal {
            if let last = result.last,
               narrowest(last + [index], nets, pointsPerGram, height) < narrowest(last, nets, pointsPerGram, height) {
                result[result.count - 1].append(index)
            } else {
                result.append([index])
            }
        }
        return result
    }

    /// Seitenverhältnis des schmalsten Fachs einer Spalte (1 = Quadrat, größer = schmaler).
    private static func narrowest(_ column: [Int], _ nets: [Double], _ unit: CGFloat, _ height: CGFloat) -> CGFloat {
        let grams: Double = column.reduce(0) { $0 + nets[$1] }
        let width: CGFloat = CGFloat(grams) * unit
        var worst: CGFloat = 0
        for index in column {
            let part: CGFloat = height * CGFloat(nets[index] / grams)
            worst = max(worst, width / part, part / width)
        }
        return worst
    }

    /// Fächer in der Dose. `inner` ist die Innenfläche; was über dem Budget liegt, ragt rechts hinaus.
    /// Schmale Fächer werden auf `minimumWidth` verbreitert, damit auch 1 g sichtbar bleibt.
    static func slots(_ nets: [Double], budget: Double, inner: CGSize, minimumWidth: CGFloat = 10) -> [Slot] {
        guard budget > 0, inner.width > 0 else { return [] }
        let unit: CGFloat = inner.width / CGFloat(budget)
        let groups = columns(nets, pointsPerGram: unit, height: inner.height)
        let grams: [Double] = groups.map { column in column.reduce(0) { $0 + nets[$1] } }
        var widths: [CGFloat] = grams.map { max(CGFloat($0) * unit, minimumWidth) }
        // Innerhalb des Budgets darf die Mindestbreite nie dazu führen, dass etwas über den Rand ragt.
        let sum: CGFloat = widths.reduce(0, +)
        let total: Double = grams.reduce(0, +)
        if total <= budget, sum > inner.width {
            let shrink: CGFloat = inner.width / sum
            widths = widths.map { $0 * shrink }
        }
        var slots: [Slot] = []
        var x: CGFloat = 0
        for (position, column) in groups.enumerated() {
            var y: CGFloat = 0
            for index in column {
                let height: CGFloat = inner.height * CGFloat(nets[index] / grams[position])
                slots.append(Slot(index: index, rect: CGRect(x: x, y: y, width: widths[position], height: height)))
                y += height
            }
            x += widths[position]
        }
        return slots
    }

    /// Breite der Innenfläche: normal bis an den Rand. Liegt der Tag über dem Budget, wird die Dose so weit kleiner, dass auch
    /// der Überstand in `available` passt, aber nie schmaler als `minimum`.
    static func innerWidth(total: Double, budget: Double, available: CGFloat, rim: CGFloat, minimum: CGFloat = 130) -> CGFloat {
        let full: CGFloat = max(available - 2 * rim, 1)
        guard budget > 0, total > budget else { return full }
        let scaled: CGFloat = (available - rim) * CGFloat(budget / total)
        return min(full, max(scaled, min(minimum, full)))
    }
}
