import CoreGraphics
import Foundation

/// Stelle eines Schritts im Raumfoto, in Prozent der Breite und Höhe (0 bis 100). Die KI schätzt sie, der Nutzer kann sie verschieben.
/// Außerhalb von 0 bis 100 heißt: im Foto nicht zu sehen.
struct PhotoSpot: Codable, Equatable, Hashable, Sendable {
    var x: Int
    var y: Int
    var isVisible: Bool { (0...100).contains(x) && (0...100).contains(y) }
}

/// Rechnet zwischen der Stelle im Foto und dem Punkt auf dem Bildschirm um (Foto füllt den Rahmen, Überstand ist abgeschnitten).
enum SpotMap {
    /// `anchor`: welcher Teil des senkrechten Überstands oben wegfällt (0 = nichts, 0,5 = mittig).
    private static func fill(_ image: CGSize, _ frame: CGSize, _ anchor: CGFloat) -> CGRect {
        let scale = max(frame.width / max(image.width, 1), frame.height / max(image.height, 1))
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        return CGRect(x: (frame.width - size.width) / 2, y: (frame.height - size.height) * anchor, width: size.width, height: size.height)
    }

    static func position(_ spot: PhotoSpot, image: CGSize, frame: CGSize, anchor: CGFloat = 0.5) -> CGPoint {
        let area = fill(image, frame, anchor)
        return CGPoint(x: area.minX + area.width * CGFloat(spot.x) / 100, y: area.minY + area.height * CGFloat(spot.y) / 100)
    }

    static func spot(at point: CGPoint, image: CGSize, frame: CGSize) -> PhotoSpot {
        let area = fill(image, frame, 0.5)
        func percent(_ value: CGFloat, _ length: CGFloat) -> Int { min(max(Int((value / max(length, 1) * 100).rounded()), 0), 100) }
        return PhotoSpot(x: percent(point.x - area.minX, area.width), y: percent(point.y - area.minY, area.height))
    }

    /// Quadratischer Ausschnitt um die Stelle, ganz im Bild. `share`: Seitenlänge als Anteil der kurzen Bildseite.
    static func crop(around spot: PhotoSpot, image: CGSize, share: CGFloat = 0.5) -> CGRect {
        let side = min(image.width, image.height) * min(max(share, 0.05), 1)
        let x = image.width * CGFloat(spot.x) / 100 - side / 2
        let y = image.height * CGFloat(spot.y) / 100 - side / 2
        return CGRect(x: min(max(x, 0), image.width - side), y: min(max(y, 0), image.height - side), width: side, height: side)
    }

    /// Schiebt Marken auseinander, die zu dicht liegen, und hält alle mit Abstand zum Rand im Rahmen.
    static func spread(_ points: [CGPoint], distance: CGFloat, frame: CGSize, inset: CGFloat) -> [CGPoint] {
        func inside(_ point: CGPoint) -> CGPoint {
            CGPoint(x: min(max(point.x, inset), max(frame.width - inset, inset)), y: min(max(point.y, inset), max(frame.height - inset, inset)))
        }
        var result = points.map(inside)
        guard result.count > 1 else { return result }
        for _ in 0..<24 {
            var moved = false
            for first in 0..<(result.count - 1) {
                for second in (first + 1)..<result.count {
                    var dx = result[second].x - result[first].x
                    var dy = result[second].y - result[first].y
                    var gap = (dx * dx + dy * dy).squareRoot()
                    guard gap < distance - 0.5 else { continue }
                    if gap < 0.5 {
                        // Genau aufeinander: nebeneinander legen.
                        dx = 1
                        dy = 0
                        gap = 1
                    }
                    let push = (distance - gap) / 2 + 0.5
                    result[first] = inside(CGPoint(x: result[first].x - dx / gap * push, y: result[first].y - dy / gap * push))
                    result[second] = inside(CGPoint(x: result[second].x + dx / gap * push, y: result[second].y + dy / gap * push))
                    moved = true
                }
            }
            if !moved { break }
        }
        return result
    }
}

/// Aufteilung der Budgetstrecke: Die volle Breite ist das Budget, jedes Feld ein Schritt, der Rest bleibt übrig.
struct BandLayout: Equatable {
    /// Breite je Schritt.
    var widths: [CGFloat]
    /// Breite des grauen Rests; 0, wenn nichts übrig ist oder das Budget frei ist.
    var rest: CGFloat
    /// Stelle des Budgets, wenn die Schritte zusammen teurer sind.
    var budgetMark: CGFloat?

    /// Was ein Schritt auf der Strecke zählt: der bezahlte Betrag, sonst die Mitte der Schätzung.
    static func value(_ change: InteriorProposal.Change) -> Double {
        if let paid = change.paid { return Double(max(paid, 0)) }
        return Double(change.low + change.high) / 2
    }

    init(_ values: [Double], budget: Int, total: CGFloat, gap: CGFloat = 3, minimum: CGFloat = 26) {
        let count = values.count
        guard count > 0, total > 0 else {
            widths = []
            rest = max(total, 0)
            return
        }
        let sum = values.reduce(0) { $0 + max($1, 0) }
        let whole = max(Double(budget), sum)
        let hasRest = budget > 0 && Double(budget) > sum
        let leastRest: CGFloat = hasRest ? 8 : 0
        // Platz für Felder ohne die Lücken dazwischen.
        let room = max(total - gap * CGFloat(hasRest ? count : count - 1) - leastRest, 0)
        let least = min(minimum, room / CGFloat(count))
        var result: [CGFloat] = values.map { value in
            guard whole > 0 else { return least }
            return max(least, total * CGFloat(max(value, 0) / whole) - gap)
        }
        let taken = result.reduce(0, +)
        let spare = taken - least * CGFloat(count)
        if !hasRest || taken > room {
            // Ohne Rest füllen die Felder die Strecke genau; sind sie zu breit, werden alle über dem Mindestmaß anteilig kürzer.
            if spare > 0.01 {
                let factor = (room - least * CGFloat(count)) / spare
                result = result.map { least + ($0 - least) * factor }
            } else {
                result = result.map { _ in room / CGFloat(count) }
            }
        }
        widths = result
        rest = hasRest ? max(total - result.reduce(0, +) - gap * CGFloat(count), 0) : 0
        budgetMark = budget > 0 && sum > Double(budget) ? total * CGFloat(Double(budget) / sum) : nil
    }
}

/// Bezahlt, geplant und übrig: dieselbe Rechnung für Strecke, VoiceOver und Tests.
struct BudgetStand: Equatable {
    var paid: Int
    var openLow: Int
    var openHigh: Int
    /// 0 = frei.
    var budget: Int

    init(changes: [InteriorProposal.Change], done: Set<Int>, budget: Int) {
        paid = changes.reduce(0) { $0 + max(0, $1.paid ?? 0) }
        openLow = 0
        openHigh = 0
        for (index, change) in changes.enumerated() where !change.isBought && change.paid == nil && !done.contains(index) {
            openLow += change.low
            openHigh += change.high
        }
        self.budget = budget
    }

    /// Bleibt mindestens übrig, auch wenn alles Offene den oberen Preis kostet; `nil`, wenn es nicht reicht oder kein Budget gilt.
    var left: Int? {
        let value = budget - paid - openHigh
        return budget > 0 && value >= 0 ? value : nil
    }

    var paidText: String? { paid > 0 ? paid.euro : nil }
    var openText: String? { openHigh > 0 ? InteriorProposal.rangeText(openLow, openHigh) : nil }
    /// „mind. 180 €“, solange noch etwas offen ist, sonst der genaue Betrag.
    var leftText: String? {
        guard let left, left > 0 else { return nil }
        return openHigh > openLow ? T("money.atLeast", left.euro) : left.euro
    }
    /// Betrag über dem Budget: „120 €“; bei einer Spanne „bis zu …“ oder „mind. …“.
    var overText: String? {
        guard budget > 0, left == nil else { return nil }
        let high = paid + openHigh - budget
        let low = paid + openLow - budget
        if high == low { return high.euro }
        return low > 0 ? T("money.atLeast", low.euro) : T("money.upTo", high.euro)
    }

    /// Alle Angaben in einem Satz für VoiceOver.
    var spoken: String {
        var parts: [String] = []
        if let paidText { parts.append(paidText + " " + T("money.paid")) }
        if let openText { parts.append(openText + " " + T("money.planned")) }
        if let leftText { parts.append(leftText + " " + T("money.left")) }
        if let overText { parts.append(overText + " " + T("money.over")) }
        return parts.joined(separator: ", ")
    }
}
