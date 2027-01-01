import CoreGraphics
import Foundation
import PhotoCore

/// Der Balken unter dem Fangfoto (neue Gestaltung): bis wohin das Schonmaß reicht und wo der Fisch endet. Reine Rechnung, getestet.
/// Er zählt nur Zentimeter und ist kein Urteil. Dafür gilt weiter `RuleCheck`, die Worte kommen aus `VerdictText`.
struct CatchGauge: Equatable {
    enum State: Equatable {
        /// Keine Länge bekannt: Es steht nur das Schonmaß da.
        case none
        /// Der ganze Fisch, auch das obere Ende einer Schätzung, liegt unter dem Schonmaß.
        case below
        /// Die Schätzung berührt das Schonmaß: Er kann darunter liegen.
        case touches
        case within
        /// Die Schätzung berührt die Obergrenze eines Entnahmefensters.
        case touchesMost
        /// Sicher über der Obergrenze.
        case over
    }

    enum Kind: Equatable { case zone, sure, guess, missing }

    /// Ein Stück des Balkens. `from` = `nil` beginnt am Bildrand vor dem Maul.
    struct Piece: Equatable {
        let kind: Kind
        let from: Double?
        let to: Double
    }

    let least: Double
    let most: Double?
    /// Sicheres und mögliches Ende des Fischs; gemessen beide gleich.
    let low: Double
    let high: Double
    let state: State
    /// Das Maß stammt aus der eigenen Regel des Nutzers.
    let isOwnRule: Bool

    /// `nil` ohne Schonmaß: Dann gibt es nichts zu vergleichen und keinen Balken.
    init?(outcome: RuleOutcome, club: ClubRule? = nil, length: LengthInfo) {
        let table: Double = outcome.rule?.minSizeCm ?? 0
        // Die eigene Regel gilt für die bestimmte Art, nicht für eine Verwechslungsart.
        let own: Double = outcome.lookalike == nil ? club?.minSize ?? 0 : 0
        guard max(table, own) > 0 else { return nil }
        least = max(table, own)
        isOwnRule = own > table
        let upper: Double? = outcome.rule?.maxSizeCm.flatMap { $0 > max(table, own) ? $0 : nil }
        most = upper
        let best: Double = length.best ?? 0
        guard best > 0 else {
            (low, high, state) = (0, 0, .none)
            return
        }
        let start: Double = length.span?.lowerBound ?? best
        let end: Double = length.span?.upperBound ?? best
        (low, high) = (start, end)
        if end < least {
            state = .below
        } else if start < least {
            state = .touches
        } else if let upper, start > upper {
            state = .over
        } else if let upper, end > upper {
            state = .touchesMost
        } else {
            state = .within
        }
    }

    /// So viel liegt der Fisch mindestens darüber oder darunter. Geschätzte Enden zählen so, wie sie dastehen (halbe Zentimeter, unten ab-,
    /// oben aufgerundet): Der Unterschied sieht nie größer aus, als die Zahlen daneben hergeben.
    var gap: Double {
        let isGuess: Bool = high > low
        let lower: Double = isGuess ? (low * 2).rounded(.down) / 2 : low
        let upper: Double = isGuess ? (high * 2).rounded(.up) / 2 : high
        switch state {
        case .below: return max(least - upper, 0)
        case .within: return most == nil ? max(lower - least, 0) : 0
        case .over: return max(lower - (most ?? lower), 0)
        case .none, .touches, .touchesMost: return 0
        }
    }

    /// „23 cm darüber“, „3 cm zu kurz“ oder „Kann zu kurz sein“. `nil`, wo es nichts zu sagen gibt.
    var gapText: String? {
        switch state {
        case .none: return nil
        case .touches: return T("result.bar.maybeShort")
        case .touchesMost: return T("result.bar.maybeLong")
        case .below: return gap > 0 ? T("result.bar.short", CatchInsights.cm(gap).glued) : nil
        case .within: return gap > 0 ? T("result.bar.above", CatchInsights.cm(gap).glued) : nil
        case .over: return gap > 0 ? T("result.bar.long", CatchInsights.cm(gap).glued) : nil
        }
    }

    /// Was das Maß ist: „Schonmaß“, „Entnahmefenster“ oder „Deine Regel“.
    var title: String {
        if isOwnRule { return T("result.bar.club") }
        return T(most == nil ? "result.rules.min" : "result.bar.window")
    }

    /// Immer mit der Art, für die es gilt: „Bachforelle 26 cm“. Ohne sie läse sich der Balken wie eine Erlaubnis für jeden Fisch.
    func sizeText(species: String) -> String {
        let least = CatchInsights.cm(self.least)
        guard let most else { return species + " " + least.glued }
        let window = T("measure.span", CatchInsights.exact(self.least), CatchInsights.cm(most))
        return species + " " + window.glued
    }

    /// Fehlt etwas oder ist etwas zu viel? Dann warnt der Unterschied.
    var isOutside: Bool { state == .below || state == .over }
    var isUnclear: Bool { state == .touches || state == .touchesMost }

    var pieces: [Piece] {
        var list: [Piece] = []
        switch state {
        case .none:
            return []
        case .below:
            list = [Piece(kind: .zone, from: nil, to: low), Piece(kind: .guess, from: low, to: high), Piece(kind: .missing, from: high, to: least)]
        case .touches:
            list = [Piece(kind: .zone, from: nil, to: low), Piece(kind: .guess, from: low, to: high)]
        case .within, .touchesMost:
            list = [Piece(kind: .zone, from: nil, to: least), Piece(kind: .sure, from: least, to: low), Piece(kind: .guess, from: low, to: high)]
        case .over:
            let top: Double = most ?? low
            list = [Piece(kind: .zone, from: nil, to: least), Piece(kind: .sure, from: least, to: top),
                    Piece(kind: .missing, from: top, to: low), Piece(kind: .guess, from: low, to: high)]
        }
        return list.filter { $0.to > ($0.from ?? 0) }
    }

    /// Striche im Balken, wo keine Farbe die Grenze zeigt.
    var ticks: [Double] {
        var list: [Double] = []
        if state == .touches { list.append(least) }
        if let most, state != .none { list.append(most) }
        return list
    }

    /// Linien im Foto: nur, wo der Fisch sicher darüber oder darunter liegt. Berührt die Schätzung das Maß, wäre eine Linie genauer als das Wissen.
    var photoLines: [Double] {
        switch state {
        case .none, .touches: return []
        case .over: return [least, most ?? least]
        case .below, .within, .touchesMost: return [least]
        }
    }

    /// Das längste, was der Balken zeigen muss.
    var reach: Double { max(least, most ?? 0, high) }
}

/// Zentimeter in Punkte. Im Maßstab des Fotos, wenn Maul und Schwanzende bekannt sind, sonst ein eigener ohne Bezug zum Foto.
/// Schaut der Fisch nach rechts, läuft er von rechts nach links. Reine Rechnung, getestet.
struct GaugeScale: Equatable {
    let zero: CGFloat
    let perCm: CGFloat
    let width: CGFloat

    /// Maßstab des Fotos: das Maul bei 0, das Schwanzende bei der Länge des Fischs.
    init?(ends: FishEnds, frame: CGRect, length: Double, width: CGFloat) {
        guard length > 0 else { return nil }
        let mouth: CGFloat = BoldPhotoMath.point(ends, 0, in: frame).x
        let tail: CGFloat = BoldPhotoMath.point(ends, 1, in: frame).x
        guard abs(tail - mouth) > 1 else { return nil }
        zero = mouth
        perCm = (tail - mouth) / CGFloat(length)
        self.width = width
    }

    /// Eigener Maßstab: alles passt hinein, dahinter bleibt etwas frei.
    init(reach: Double, width: CGFloat) {
        zero = 0
        perCm = width / CGFloat(max(reach, 1) * 1.08)
        self.width = width
    }

    func x(_ cm: Double) -> CGFloat { zero + CGFloat(cm) * perCm }

    /// Das Stück des Balkens, am Rand abgeschnitten.
    func span(_ piece: CatchGauge.Piece) -> ClosedRange<CGFloat> {
        func inside(_ value: CGFloat) -> CGFloat { min(max(value, 0), width) }
        let edge: CGFloat = perCm >= 0 ? 0 : width
        let start: CGFloat = piece.from.map { inside(x($0)) } ?? edge
        let end: CGFloat = inside(x(piece.to))
        return min(start, end)...max(start, end)
    }

    /// Liegt die Stelle sichtbar auf der Breite?
    func shows(_ cm: Double) -> Bool { (2...(width - 2)).contains(x(cm)) }
}

/// Die Schonzeit als eigene Zeile: „Schonzeit | 1. Oktober bis 15. März“ oder ein ganzer Satz. Reine Logik, getestet.
struct CatchSeasonLine: Equatable {
    /// Zeitraum für die rechte Spalte; `nil` = `sentence` steht allein.
    let dates: String?
    let sentence: String
    /// Am Fangtag läuft sie.
    let isRunning: Bool

    init?(outcome: RuleOutcome, text: VerdictText) {
        guard let rule = outcome.rule, outcome.areaNote != "club.applied" else { return nil }
        let general: [String] = rule.seasons.filter { $0.area == nil }.map(\.text)
        let whole: String = VerdictText.seasonText(rule)
        isRunning = outcome.verdict == .closedSeason || outcome.verdict == .protected
        if let season = text.season, general.isEmpty || season != whole {
            // „Heute keine Schonzeit (…)“ oder „Schonzeit nur in bestimmten Gewässern“: Der ganze Satz sagt mehr als der Zeitraum.
            (dates, sentence) = (nil, season)
        } else if !general.isEmpty {
            (dates, sentence) = (general.joined(separator: ", "), whole)
        } else {
            return nil
        }
    }
}
