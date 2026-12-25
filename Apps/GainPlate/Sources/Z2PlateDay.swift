import Foundation
import CoreGraphics

/// GP-0370 (D1/D2, Markenzeichen „Teller“): Der Tag als Teller. Rundum steht das Ende des Zielbereichs (ohne Bereich das
/// Tagesziel); jede Mahlzeit ist ein Stück, so groß wie ihr Anteil. Ein grüner Bogen am Rand zeigt den Zielbereich.
/// Reine Rechnung, damit Tests sie ohne Oberfläche prüfen; gezeichnet in `Z2PlateRing` (GP-0371: ohne Eiweiß-Teilung).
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
    /// GP-0374: Geplantes hinter dem Gegessenen, nur als Strichlinie gezeichnet. Zählt nie mit.
    var planned: [Segment] = []

    /// Lage des Tages zum Zielbereich (für Rand und Farbe); ohne Bereich `nil`.
    enum Level: Equatable { case below, inside, over }

    var eatenEnd: Double { segments.last?.end ?? 0 }

    /// Lage aus der einen Zählung (`Z2OneCount`), wenn der Teller für einen vergangenen Tag steht.
    var countedLevel: Level? = nil
    /// `false`: der Tag wird nicht gewertet (Schutz, unvollständig); dann nur ein grauer Rand.
    var isRated: Bool = true
    /// kcal über dem Ende des Zielbereichs, aus derselben gezeigten Summe wie die Zahl über dem Teller; `nil` = nichts darüber.
    var overKcal: Double? = nil

    /// Was der große Teller zeichnet: über dem Zielbereich enden die Mahlzeiten an dessen Ende, der Überschuss dahinter ist ein
    /// eigenes Stück (`excess`). Antippen und Vorlesen gehen weiter über alle `segments`.
    var drawnSegments: [Segment] {
        guard let cut = excess?.start else { return segments }
        return segments.filter { $0.start < cut }.map { segment in
            var out: Segment = segment
            out.end = min(segment.end, cut)
            out.proteinEnd = min(segment.proteinEnd, out.end)
            return out
        }
    }

    /// GP-0376: Was der kleine Teller zeichnet: höchstens die drei größten Mahlzeiten in ihrer Reihenfolge, zusammen so groß
    /// wie alles Gegessene. Mehr Stücke wären auf 46 pt nur Splitter.
    var miniSegments: [Segment] {
        guard segments.count > Self.miniLimit else { return segments }
        let largest: [Segment] = Array(segments.sorted { $0.length > $1.length }.prefix(Self.miniLimit))
        let kept: Set<UUID> = Set(largest.map(\.id))
        let whole: Double = largest.reduce(0) { $0 + $1.length }
        guard whole > 0 else { return segments }
        let stretch: Double = segments.reduce(0) { $0 + $1.length } / whole
        var at: Double = segments.first?.start ?? 0
        return segments.filter { kept.contains($0.id) }.map { segment in
            var out: Segment = segment
            out.start = at
            out.end = min(at + segment.length * stretch, 1)
            out.proteinEnd = min(at + (segment.proteinEnd - segment.start) * stretch, out.end)
            at = out.end
            return out
        }
    }

    static let miniLimit = 3

    /// Das Stück hinter dem Zielbereich.
    var excess: Segment? {
        guard level == .over, overKcal != nil, let bandEnd, eatenEnd > bandEnd else { return nil }
        return Segment(id: Self.excessID, name: "", start: bandEnd, end: eatenEnd, proteinEnd: bandEnd)
    }

    private static let excessID = UUID()

    var level: Level? {
        guard isRated else { return nil }
        if let countedLevel { return countedLevel }
        guard let bandStart, let bandEnd else { return nil }
        // Rundung: 2.740 von 3.000 soll sicher „im Bereich“ sein.
        let slack: Double = 0.000_001
        if eatenEnd < bandStart - slack { return .below }
        return eatenEnd > bandEnd + slack ? .over : .inside
    }

    /// Energie je Gramm Eiweiß.
    static let proteinKcal: Double = 4

    /// `shownEaten`: die auf der Karte gezeigte (gerundete) Summe; die Stücke zusammen ergeben genau sie.
    /// Der volle Umfang ist das Tagesziel, bei Sollbereich dessen Ende, und bei einem Tag darüber das Gegessene selbst
    /// (der Teller läuft nie über).
    static func make(portions: [Portion], shownEaten: Double, goal: Double, low: Double? = nil, high: Double? = nil,
                     planned: [Portion] = []) -> Z2PlateDay? {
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
        // Geplantes schließt an das Gegessene an; was nicht mehr auf den Teller passt, endet am vollen Kreis.
        var later: [Segment] = []
        var from: Double = segments.last?.end ?? 0
        for portion in planned where portion.kcal > 0 && portion.kcal.isFinite && from < 1 {
            let end: Double = min(from + portion.kcal / scale, 1)
            later.append(Segment(id: portion.id, name: portion.name, start: from, end: end, proteinEnd: from))
            from = end
        }
        var out = Z2PlateDay(segments: segments, bandStart: bandStart, bandEnd: bandEnd, planned: later)
        if let high, bandEnd != nil, shownEaten > high { out.overKcal = shownEaten - high }
        return out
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

    /// GP-0374: Ausschnitt eines Fotos für ein Stück mit diesem Winkel (Grad), alles als Anteil des Radius: Abstand der Bildmitte
    /// von der Tellermitte (auf der Winkelhalbierenden) und halbe Seitenlänge des Quadrats. Das Bild deckt das Stück immer ganz.
    static func fit(degrees: Double) -> (distance: Double, half: Double) {
        guard degrees < 180 else { return (0, 1) }
        let h: Double = max(degrees, 0) / 2 * .pi / 180
        let c: Double = cos(h)
        if degrees <= 90 {
            let d: Double = 1 / (2 * c)
            if d <= 1 { return (d, d) }
        }
        func reach(_ x: Double) -> Double { (1 + x * x - 2 * x * c).squareRoot() }
        if degrees < 120 {
            let x: Double = 0.62 * c + 0.25
            return (x, max(x, reach(x)))
        }
        let x: Double = 0.35 * c + 0.2
        return (x, max(x, reach(x)))
    }
}
