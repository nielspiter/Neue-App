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
    /// Mittiger Ausschnitt.
    static let center = CGPoint(x: 0.5, y: 0.5)

    /// Lage des ganzen Bildes im Rahmen. `anchor`: welcher Teil des Überstands links und oben wegfällt (0 = nichts, 0,5 = mittig).
    static func fill(_ image: CGSize, _ frame: CGSize, _ anchor: CGPoint) -> CGRect {
        let scale = max(frame.width / max(image.width, 1), frame.height / max(image.height, 1))
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        return CGRect(x: (frame.width - size.width) * anchor.x, y: (frame.height - size.height) * anchor.y, width: size.width, height: size.height)
    }

    /// Ausschnitt, in dem die Stelle mit Abstand zum Rand zu sehen ist; er weicht nur so weit von der Mitte ab wie nötig.
    static func anchor(showing spot: PhotoSpot?, image: CGSize, frame: CGSize, inset: CGFloat) -> CGPoint {
        guard let spot, spot.isVisible else { return center }
        let area = fill(image, frame, center)
        func share(_ length: CGFloat, _ room: CGFloat, _ percent: Int) -> CGFloat {
            let over = length - room
            guard over > 0.5 else { return 0.5 }
            let place = length * CGFloat(percent) / 100
            let shown = min(max(place - over / 2, inset), max(room - inset, inset))
            return min(max((place - shown) / over, 0), 1)
        }
        return CGPoint(x: share(area.width, frame.width, spot.x), y: share(area.height, frame.height, spot.y))
    }

    /// Mitte der Nummer zu einer Stelle: im oberen Teil darüber, unten darunter. Liegt dort die Uhr, ein Knopf oder der Bildrand,
    /// auf der anderen Seite.
    static func disc(for point: CGPoint, reach: CGFloat, radius: CGFloat, frame: CGSize, blocked: [CGRect] = []) -> CGPoint {
        func place(_ isUp: Bool) -> CGPoint { CGPoint(x: point.x, y: point.y + (isUp ? -reach : reach)) }
        func isFree(_ center: CGPoint) -> Bool {
            let area = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
            return area.minY >= 0 && area.maxY <= frame.height && !blocked.contains { $0.intersects(area) }
        }
        let isUp = point.y < frame.height * 0.6
        return isFree(place(isUp)) || !isFree(place(!isUp)) ? place(isUp) : place(!isUp)
    }

    /// Mitten aller Nummern: jede wie in `disc`, aber so, dass sie weder eine andere Stelle noch eine andere Nummer verdeckt; sonst seitlich.
    /// `isBeside`: gleich zur Seite mit mehr Platz, weil Möbel meist höher als breit neben ihrer Stelle weitergehen; ist dort
    /// etwas im Weg, schräg daneben.
    static func discs(for points: [CGPoint], reach: CGFloat, radius: CGFloat, frame: CGSize, blocked: [CGRect] = [],
                      isBeside: Bool = false) -> [CGPoint] {
        var result: [CGPoint] = []
        for (index, point) in points.enumerated() {
            let usual = disc(for: point, reach: reach, radius: radius, frame: frame, blocked: blocked)
            let inward: CGFloat = point.x < frame.width * 0.6 ? 1 : -1
            let sides = [CGPoint(x: point.x + inward * reach, y: point.y), CGPoint(x: point.x - inward * reach, y: point.y)]
            let other = CGPoint(x: point.x, y: 2 * point.y - usual.y)
            let slant = reach * 0.75
            let corners = [CGPoint(x: point.x + inward * slant, y: point.y - slant), CGPoint(x: point.x + inward * slant, y: point.y + slant)]
            // Ist rundum alles belegt (etwa bei der Lampe unter der Uhr), steht die Nummer weiter weg daneben statt in der Uhr.
            let far = [CGPoint(x: point.x + inward * reach * 1.7, y: point.y), CGPoint(x: point.x - inward * reach * 1.7, y: point.y)]
            let choices = (isBeside ? sides + corners + [usual, other] : [usual] + sides + [other] + corners) + far
            let free = choices.first { center in
                let area = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                guard CGRect(origin: .zero, size: frame).contains(area), !blocked.contains(where: { $0.intersects(area) }) else { return false }
                let coversSpot = points.indices.contains { $0 != index && distance(points[$0], center) < radius + 8 }
                return !coversSpot && !result.contains { distance($0, center) < radius * 2.4 }
            }
            result.append(free ?? usual)
        }
        return result
    }

    private static func distance(_ first: CGPoint, _ second: CGPoint) -> CGFloat {
        ((first.x - second.x) * (first.x - second.x) + (first.y - second.y) * (first.y - second.y)).squareRoot()
    }

    static func position(_ spot: PhotoSpot, image: CGSize, frame: CGSize, anchor: CGPoint = SpotMap.center) -> CGPoint {
        let area = fill(image, frame, anchor)
        return CGPoint(x: area.minX + area.width * CGFloat(spot.x) / 100, y: area.minY + area.height * CGFloat(spot.y) / 100)
    }

    static func spot(at point: CGPoint, image: CGSize, frame: CGSize) -> PhotoSpot {
        let area = fill(image, frame, center)
        func percent(_ value: CGFloat, _ length: CGFloat) -> Int { min(max(Int((value / max(length, 1) * 100).rounded()), 0), 100) }
        return PhotoSpot(x: percent(point.x - area.minX, area.width), y: percent(point.y - area.minY, area.height))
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

    /// Was ein Schritt auf der Strecke zählt: der bezahlte Betrag, sonst der obere Preis. So ist das helle Ende genau das,
    /// was laut Zeile darunter „mind.“ übrig bleibt.
    static func value(_ change: InteriorProposal.Change) -> Double {
        Double(change.paid.map { max($0, 0) } ?? change.high)
    }

    init(_ values: [Double], budget: Int, total: CGFloat, gap: CGFloat = 2, minimum: CGFloat = 26) {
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
    /// Erledigt oder gekauft, aber ohne bezahlten Betrag: Dafür zählt weiter die Schätzung.
    var unknownLow: Int
    var unknownHigh: Int
    /// Farbe ohne eingetragenen Preis: Sie kostet noch etwas, das in keiner Summe steckt.
    var unpriced = 0
    /// 0 = frei.
    var budget: Int

    init(changes: [InteriorProposal.Change], done: Set<Int>, budget: Int) {
        paid = 0
        openLow = 0
        openHigh = 0
        unknownLow = 0
        unknownHigh = 0
        for (index, change) in changes.enumerated() {
            if change.isUnpriced, change.paid == nil { unpriced += 1 }
            switch change.stand(isDone: done.contains(index)) {
            case .bezahlt:
                paid += max(0, change.paid ?? 0)
            case .gekauft:
                unknownLow += change.low
                unknownHigh += change.high
            case .offen:
                openLow += change.low
                openHigh += change.high
            }
        }
        self.budget = budget
    }

    /// Bleibt mindestens übrig, auch wenn alles Offene den oberen Preis kostet; `nil`, wenn es nicht reicht oder kein Budget gilt.
    var left: Int? {
        let value = budget - paid - openHigh - unknownHigh
        return budget > 0 && value >= 0 ? value : nil
    }

    var openText: String? { openHigh > 0 ? InteriorProposal.rangeText(openLow, openHigh) : nil }
    /// „160 € von 800 € bezahlt“; ohne Budget nur der Betrag.
    var paidLine: String { budget > 0 ? T("money.paid.of", paid.euro, budget.euro) : T("money.paid.sum", paid.euro) }
    /// Rechts daneben: was sicher übrig bleibt oder wie weit es darüber liegt; ohne Budget, was noch geplant ist.
    var restLine: String? {
        if let overText { return overText + " " + T("money.over") }
        if let leftText { return T("money.left.sum", leftText) }
        return budget == 0 ? plannedLine : nil
    }
    var plannedLine: String? { openText.map { $0 + " " + T("money.planned") } }
    var isOver: Bool { overText != nil }

    /// „mind. 180 €“, solange ein Preis nur geschätzt ist, „bis zu 180 €“, solange einer fehlt, sonst der genaue Betrag.
    var leftText: String? {
        guard let left, left > 0 else { return nil }
        // Ein Preis fehlt noch: „mindestens“ wäre dann falsch.
        if unpriced > 0 { return T("money.upTo", (budget - paid - openLow - unknownLow).euro) }
        return openHigh + unknownHigh > openLow + unknownLow ? T("money.atLeast", left.euro) : left.euro
    }
    /// Betrag über dem Budget: „120 €“; bei einer Spanne „bis zu …“ oder „mind. …“.
    var overText: String? {
        guard budget > 0, left == nil else { return nil }
        let high = paid + openHigh + unknownHigh - budget
        let low = paid + openLow + unknownLow - budget
        if high == low { return unpriced > 0 ? T("money.atLeast", high.euro) : high.euro }
        return low > 0 ? T("money.atLeast", low.euro) : T("money.upTo", high.euro)
    }

    /// Alle Angaben in einem Satz für VoiceOver.
    var spoken: String {
        var parts: [String] = []
        if paid > 0 || budget > 0 { parts.append(paidLine) }
        if budget > 0, let plannedLine { parts.append(plannedLine) }
        if let restLine { parts.append(restLine) }
        return parts.joined(separator: ", ")
    }
}
