import Foundation
import SwiftData

/// Beispiel-Depot mit echten Wertpapieren für die leere Ansicht, Vorschauen und Bildschirmfotos (`-seedDemo YES`).
/// Kurse sind Beispielwerte, Stand ist immer sichtbar.
enum DemoDaten {
    struct Eintrag {
        var isin: String
        var name: String
        var art: PapierArt
        var stueck: Double
        var einstand: Double
        var kurs: Double
        var ter: Double?
        var land: String
        var branche: Branche
        var anbieter: String
    }

    static let positionen: [Eintrag] = [
        Eintrag(isin: "IE00BK5BQT80", name: "Vanguard FTSE All-World UCITS ETF (Dist)", art: .etf, stueck: 85, einstand: 9180,
                kurs: 128.40, ter: 0.22, land: LandName.welt, branche: .breit, anbieter: "Vanguard"),
        Eintrag(isin: "IE00B4L5Y983", name: "iShares Core MSCI World UCITS ETF (Acc)", art: .etf, stueck: 60, einstand: 5640,
                kurs: 108.90, ter: 0.20, land: LandName.welt, branche: .breit, anbieter: "iShares"),
        Eintrag(isin: "DE0008404005", name: "Allianz SE", art: .aktie, stueck: 15, einstand: 3735,
                kurs: 368.50, ter: nil, land: "DE", branche: .versicherung, anbieter: "Allianz"),
        Eintrag(isin: "DE0007236101", name: "Siemens AG", art: .aktie, stueck: 10, einstand: 1720,
                kurs: 221.30, ter: nil, land: "DE", branche: .industrie, anbieter: "Siemens"),
        Eintrag(isin: "DE0008430026", name: "Münchener Rück AG", art: .aktie, stueck: 4, einstand: 1880,
                kurs: 548.00, ter: nil, land: "DE", branche: .versicherung, anbieter: "Munich Re")
    ]

    /// Buchungen: (Tage zurück, Art, ISIN, Stück, Kurs, Betrag, Gebühren, Steuern)
    /// Die ersten Käufe liegen über ein Jahr zurück; zusammen ergeben alle Buchungen genau den Bestand oben.
    static let buchungen: [(Int, BuchungsArt, String, Double, Double, Double, Double, Double)] = [
        (520, .kauf, "IE00BK5BQT80", 60, 102.83, 6169.80, 4.90, 0),
        (510, .kauf, "IE00B4L5Y983", 50, 92.344, 4617.20, 4.90, 0),
        (500, .kauf, "DE0008404005", 15, 248.6733, 3730.10, 4.90, 0),
        (490, .kauf, "DE0007236101", 10, 171.51, 1715.10, 4.90, 0),
        (480, .kauf, "DE0008430026", 3, 466.7333, 1400.20, 4.90, 0),
        (300, .kauf, "IE00BK5BQT80", 20, 118.42, 2368.40, 4.90, 0),
        (240, .ausschuettung, "IE00BK5BQT80", 85, 0.21, 17.85, 0, 0),
        (215, .ausschuettung, "DE0007236101", 10, 5.20, 52.00, 0, 0),
        (190, .kauf, "DE0008430026", 1, 470.00, 470.00, 4.90, 0),
        (160, .ausschuettung, "DE0008404005", 15, 15.40, 231.00, 0, 0),
        (150, .ausschuettung, "IE00BK5BQT80", 85, 0.68, 57.80, 0, 0),
        (148, .ausschuettung, "DE0008430026", 4, 20.00, 80.00, 0, 0),
        (120, .kauf, "IE00B4L5Y983", 10, 101.30, 1013.00, 4.90, 0),
        (60, .ausschuettung, "IE00BK5BQT80", 85, 0.37, 31.45, 0, 0),
        (35, .kauf, "IE00BK5BQT80", 5, 126.10, 630.50, 1.50, 0),
        (8, .ausschuettung, "IE00BK5BQT80", 85, 0.19, 16.15, 0, 0)
    ]

    /// Stand der Beispielkurse: drei Tage vor heute.
    static func stand(_ heute: Date = .now) -> Date {
        Calendar.current.date(byAdding: .day, value: -3, to: heute) ?? heute
    }

    static var positionsDaten: [PositionsDaten] {
        positionen.map {
            PositionsDaten(isin: $0.isin, name: $0.name, art: $0.art, stueck: $0.stueck, einstand: $0.einstand, kurs: $0.kurs,
                           kursStand: stand(), ter: $0.ter, land: $0.land, branche: $0.branche.rawValue, anbieter: $0.anbieter)
        }
    }

    /// Beispieldepot entfernen (Knopf oder erster eigener Beleg).
    static func entferne(aus context: ModelContext) {
        ((try? context.fetch(FetchDescriptor<Position>())) ?? []).filter(\.beispiel).forEach { context.delete($0) }
        ((try? context.fetch(FetchDescriptor<Buchung>())) ?? []).filter(\.beispiel).forEach { context.delete($0) }
        try? context.save()
    }

    /// `alsBeispiel: false` nur für automatische Bildschirmfotos.
    static func insert(into context: ModelContext, heute: Date = .now, alsBeispiel: Bool = true) {
        let standDatum = stand(heute)
        for e in positionen {
            let position = Position(isin: e.isin, name: e.name, art: e.art, stueck: e.stueck, einstand: e.einstand, letzterKurs: e.kurs,
                                    kursStand: standDatum, laufendeKostenProzent: e.ter, land: e.land, branche: e.branche.rawValue,
                                    anbieter: e.anbieter)
            position.kursVonHand = true
            position.beispiel = alsBeispiel
            context.insert(position)
        }
        let namen = Dictionary(uniqueKeysWithValues: positionen.map { ($0.isin, $0.name) })
        for b in buchungen {
            let datum = Calendar.current.date(byAdding: .day, value: -b.0, to: heute) ?? heute
            let buchung = Buchung(datum: datum, art: b.1, isin: b.2, name: namen[b.2] ?? "", stueck: b.3, kurs: b.4, betrag: b.5,
                                  gebuehren: b.6, steuern: b.7, quelle: .dokument)
            buchung.beispiel = alsBeispiel
            context.insert(buchung)
        }
        try? context.save()
    }
}
