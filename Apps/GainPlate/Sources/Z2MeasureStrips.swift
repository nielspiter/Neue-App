import Foundation

/// GP-0336 (Vorschau „Fortschritt Platz 3: Fünf Messstreifen“, Satz B): fünf gleich gebaute Streifen in einer Karte,
/// je ein Messpunkt mit Zahl und Marke. Rein rechnend; Zahlen nur, wo die Seite sie ohnehin zeigt (Schutzfall: keine
/// Karte, Wochenzahlen nur mit `showsWeekNumbers`). Keine Wertung („zu wenig“ o. ä.), nur Lage zum Band.
enum Z2MeasureStrips {
    /// Lage auf einem Streifen, alles als Anteil 0…1 der Streifenbreite.
    struct Scale: Equatable {
        /// Messpunkt (Marke) oder Füllung bis hierher.
        var point: Double
        /// Grünes Band (Sollbereich, üblicher BMI-Bereich).
        var band: ClosedRange<Double>?
        /// Strich (Ziel ohne Sollbereich, gegessen beim Verbrauch).
        var tick: Double?
        /// Füllung statt Marke (Gewichtsveränderung: geschaffter Teil des Wegs).
        var fills: Bool = false
    }

    static func clamp(_ value: Double) -> Double { min(max(value, 0), 1) }

    /// Gewicht bis zum Ziel: Marke auf dem Weg von Start bis Ziel.
    static func weight(_ journey: Z2ProgressBoard.Journey) -> Scale {
        Scale(point: clamp(journey.progress))
    }

    /// Ziel erreicht oder überschritten (in Richtung des Wegs): dann kein „noch x bis zum Ziel“.
    static func goalReached(_ journey: Z2ProgressBoard.Journey) -> Bool {
        journey.goalKg >= journey.startKg ? journey.currentKg >= journey.goalKg : journey.currentKg <= journey.goalKg
    }

    /// Gewichtsveränderung: Füllung, so weit der Weg geschafft ist.
    static func change(_ journey: Z2ProgressBoard.Journey) -> Scale {
        Scale(point: clamp(journey.progress), fills: true)
    }

    /// Tageskalorien im Schnitt: Marke gegen das Band (Sollbereich) oder den Strich (Tagesziel).
    /// Die Skala reicht bis 25 % über das obere Ende, mindestens bis knapp über den Schnitt.
    static func kcal(average: Double, low: Double?, high: Double?, target: Double?) -> Scale? {
        guard average > 0, average.isFinite else { return nil }
        let top: Double = max((high ?? target ?? average) * 1.25, average * 1.1)
        guard top > 0 else { return nil }
        var band: ClosedRange<Double>?
        if let low, let high, low > 0, high >= low { band = clamp(low / top)...clamp(high / top) }
        let tick: Double? = band == nil ? target.flatMap { $0 > 0 ? clamp($0 / top) : nil } : nil
        return Scale(point: clamp(average / top), band: band, tick: tick)
    }

    /// Verbrauch im Schnitt: Marke beim Verbrauch, Strich beim Gegessenen.
    static func spent(_ balance: Z2ProgressBoard.Balance) -> Scale {
        let top: Double = max(balance.intake, balance.expenditure) * 1.2
        return Scale(point: clamp(balance.expenditure / top), tick: clamp(balance.intake / top))
    }

    /// BMI-Skala von 15 bis 35; Band 18,5 bis 25 (üblicher Bereich), Striche bei 25 und 30 zeigt die Beschriftung.
    static let bmiLow: Double = 15
    static let bmiHigh: Double = 35

    static func bmi(_ value: Double) -> Scale? {
        guard value > 0, value.isFinite else { return nil }
        let span: Double = bmiHigh - bmiLow
        return Scale(point: clamp((value - bmiLow) / span),
                     band: clamp((18.5 - bmiLow) / span)...clamp((25 - bmiLow) / span))
    }

    // MARK: GP-0356 (Auswahl des Inhabers 13.12., Punkt 5)

    /// Abweichung vom Zielgewicht in kg: positiv = über dem Ziel, negativ = darunter (statt „x von y kg geschafft“).
    static func goalDeviation(_ journey: Z2ProgressBoard.Journey) -> Double {
        journey.currentKg - journey.goalKg
    }

    /// Unter 0,05 kg gilt das Zielgewicht als erreicht (eine Nachkommastelle in der Anzeige).
    static func atGoal(_ deviationKg: Double) -> Bool { abs(deviationKg) < 0.05 }

    /// Streifen um das Zielgewicht: Mitte (Strich) = Ziel, links darunter, rechts darüber. Die Spanne reicht mindestens
    /// vom Start bis zum Ziel, damit der Punkt am Anfang am Rand steht und zur Mitte wandert.
    static func goalDeviationScale(_ journey: Z2ProgressBoard.Journey) -> Scale {
        let deviation: Double = goalDeviation(journey)
        let span: Double = max(abs(journey.startKg - journey.goalKg), abs(deviation), 1)
        return Scale(point: clamp(0.5 + deviation / (2 * span)), tick: 0.5)
    }

    /// Gewichtsveränderung seit dem Start: Mitte (Strich) = Start, links weniger, rechts mehr.
    static func changeScale(_ journey: Z2ProgressBoard.Journey) -> Scale {
        let span: Double = max(abs(journey.startKg - journey.goalKg), abs(journey.changeKg), 1)
        return Scale(point: clamp(0.5 + journey.changeKg / (2 * span)), tick: 0.5)
    }

    /// Wie viele kcal der Schnitt über (+) oder unter (−) dem Sollbereich liegt; 0 = im Sollbereich. Gemessen am Rand
    /// des Bereichs, nicht am Tagesbedarf (Wunsch des Inhabers).
    static func rangeDeviation(average: Double, low: Double, high: Double) -> Double {
        if average < low { return average - low }
        if average > high { return average - high }
        return 0
    }

    static let auswahlKeys: [String] = ["gp356.strip.goal.title", "gp356.strip.goal.under", "gp356.strip.goal.over",
                                        "gp356.strip.goal.at", "gp356.strip.change.caption", "gp356.strip.kcal.title",
                                        "gp356.strip.kcal.under", "gp356.strip.kcal.over", "gp356.strip.kcal.inside"]
}
