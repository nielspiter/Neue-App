import Foundation

/// Alle Beträge eines Autos aus einer Rechnung: Spielraum, Angebot, Preis danach. Garage, Bericht, Vergleich, Bezahlseite und
/// PDF zeigen nur diese Werte und nur diese Schreibweise, damit nie zwei Zahlen gegeneinanderstehen.
struct CarSums: Equatable, Sendable {
    let low: Double
    let high: Double
    let asking: Double?
    let afterLow: Double?
    let afterHigh: Double?
    /// So viele Schäden mit Betrag stecken in der Spanne.
    let damages: Int

    init(findings: [Finding], asking price: Double?, answers: [String: Bool] = [:]) {
        let range = Rules.negotiation(findings, askingPrice: price, answers: answers)
        let after = Rules.realisticPrice(askingPrice: price, range: range)
        damages = Damage.groups(findings, answers: answers).filter { Damage.range($0).high > 0 }.count
        low = range.low
        high = range.high
        asking = after == nil ? nil : price
        afterLow = after?.low
        afterHigh = after?.high
    }

    init(_ inspection: Inspection, _ car: Car) {
        self.init(findings: inspection.findings, asking: car.askingPrice, answers: inspection.sameDamage ?? [:])
    }

    /// Gibt es überhaupt etwas zu verhandeln?
    var hasRange: Bool { high > 0 }
    /// „450–850 €“
    var rangeText: String { Fmt.euroRange(low, high) }
    /// „Für 3 Schäden zusammen“; bei nur einem Schaden `nil`.
    var togetherText: String? { damages > 1 ? T("garage.room.together", damages) : nil }
    /// „12.900 €“
    var askingText: String? { asking.map { Fmt.euro($0) } }
    /// „12.050–12.450 €“
    var afterText: String? {
        guard let afterLow, let afterHigh else { return nil }
        return Fmt.euroRange(afterLow, afterHigh)
    }

    /// Dieselbe Spanne für die schmale Spalte: „12.050 –“ und „12.450 €“, beide Enden gleich groß. Ohne Spanne nur der Preis.
    var afterLines: [String] {
        guard let afterLow, let afterHigh else { return ["–"] }
        return afterHigh > afterLow ? [Fmt.int(afterLow) + " –", Fmt.euro(afterHigh)] : [Fmt.euro(afterHigh)]
    }
}
