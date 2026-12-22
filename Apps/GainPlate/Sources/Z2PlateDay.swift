import Foundation
import CoreGraphics

/// GP-0370 (D1/D2, Markenzeichen „Teller“): Der Tag als Teller. Rundum steht das Tagesziel; jede Mahlzeit ist ein Stück des
/// Tellerrands, so groß wie ihr Anteil, der kräftige Anfang des Stücks ist ihr Eiweiß. Liegt ein Sollbereich vor, zeigt ein
/// schmaler grüner Bogen, wo er liegt. Reine Rechnung, damit Tests sie ohne Oberfläche prüfen; gezeichnet in `Z2PlateDayView`.
/// Nur dort, wo „Heute“ Zahlen zeigt (nie im Schutzfall, nie in der zahlenarmen Ansicht).
struct Z2PlateDay: Equatable {
    /// Eine Mahlzeit, wie sie in den Teller geht.
    struct Portion: Equatable {
        var id: UUID
        var name: String
        var kcal: Double
        var protein: Double
    }

    /// Ein Stück des Tellerrands; alle Lagen als Anteil des Umfangs (0 = oben, im Uhrzeigersinn, 1 = einmal herum).
    struct Segment: Equatable, Identifiable {
        var id: UUID
        var name: String
        var start: Double
        var end: Double
        /// Bis hier reicht der Eiweiß-Anteil des Stücks.
        var proteinEnd: Double

        var length: Double { end - start }
        var middle: Double { (start + end) / 2 }
    }

    var segments: [Segment]
    var bandStart: Double?
    var bandEnd: Double?

    /// Energie je Gramm Eiweiß.
    static let proteinKcal: Double = 4

    /// `shownEaten`: die auf der Karte gezeigte (gerundete) Summe; die Stücke zusammen ergeben genau sie.
    /// Der volle Umfang ist das Tagesziel, bei Sollbereich dessen Ende, und bei einem Tag darüber das Gegessene selbst
    /// (der Teller läuft nie über).
    static func make(portions: [Portion], shownEaten: Double, goal: Double, low: Double? = nil, high: Double? = nil) -> Z2PlateDay? {
        guard goal > 0, goal.isFinite, shownEaten.isFinite else { return nil }
        let top: Double = high.map { $0.isFinite ? max($0, 0) : 0 } ?? 0
        let scale: Double = max(goal, top, shownEaten, 1)
        let valid: [Portion] = portions.filter { $0.kcal > 0 && $0.kcal.isFinite }
        let sum: Double = valid.reduce(0) { $0 + $1.kcal }
        var segments: [Segment] = []
        if sum > 0, shownEaten > 0 {
            var at: Double = 0
            for portion in valid {
                let share: Double = portion.kcal / sum * shownEaten / scale
                let proteinPart: Double = portion.protein.isFinite
                    ? min(max(portion.protein * proteinKcal / portion.kcal, 0), 1) : 0
                let end: Double = min(at + share, 1)
                segments.append(Segment(id: portion.id, name: portion.name, start: at, end: end,
                                        proteinEnd: at + (end - at) * proteinPart))
                at = end
            }
        }
        var bandStart: Double?
        var bandEnd: Double?
        if let low, let high, low.isFinite, high.isFinite, low > 0, high > low {
            bandStart = min(low / scale, 1)
            bandEnd = min(high / scale, 1)
        }
        return Z2PlateDay(segments: segments, bandStart: bandStart, bandEnd: bandEnd)
    }

    /// Welche Mahlzeit liegt unter dem Finger? Mitte und leerer Rand gehören zu keiner (dann öffnet die Tagesübersicht).
    /// `slack`: Zugabe nach innen und außen, damit der Rand leicht zu treffen ist.
    func hit(point: CGPoint, side: CGFloat, ringWidth: CGFloat, slack: CGFloat = 12) -> UUID? {
        let dx: Double = Double(point.x - side / 2)
        let dy: Double = Double(point.y - side / 2)
        let distance: Double = (dx * dx + dy * dy).squareRoot()
        let outer: Double = Double(side / 2 + slack)
        let inner: Double = Double(side / 2 - ringWidth - slack)
        guard distance >= inner, distance <= outer else { return nil }
        var turn: Double = atan2(dx, -dy) / (2 * .pi)
        if turn < 0 { turn += 1 }
        return segments.first { turn >= $0.start && turn < $0.end }?.id
    }

    /// Mitte eines Bildes auf dem Rand.
    static func position(of turn: Double, side: CGFloat, ringWidth: CGFloat) -> CGPoint {
        let radius: Double = Double(side / 2 - ringWidth / 2)
        let angle: Double = turn * 2 * .pi
        return CGPoint(x: Double(side) / 2 + sin(angle) * radius, y: Double(side) / 2 - cos(angle) * radius)
    }

    /// Bilder nur auf Stücken, auf die sie ganz passen, höchstens vier (die größten).
    func photoSegments(diameter: CGFloat, side: CGFloat, ringWidth: CGFloat, limit: Int = 4) -> [Segment] {
        let circumference: Double = 2 * .pi * Double(side / 2 - ringWidth / 2)
        guard circumference > 0 else { return [] }
        let needed: Double = Double(diameter) * 1.3 / circumference
        return Array(segments.filter { $0.length >= needed }.sorted { $0.length > $1.length }.prefix(limit))
    }
}
