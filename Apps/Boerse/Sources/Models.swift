import Foundation
import SwiftData

/// Art des Wertpapiers.
enum PapierArt: String, CaseIterable, Codable, Identifiable {
    case etf, fonds, aktie, anleihe

    var id: String { rawValue }

    var titel: String {
        switch self {
        case .etf: return T("art.etf")
        case .fonds: return T("art.fonds")
        case .aktie: return T("art.aktie")
        case .anleihe: return T("art.anleihe")
        }
    }

    /// „Was ist das?“ in einfachen Worten.
    var erklaerung: String {
        switch self {
        case .etf: return T("art.etf.what")
        case .fonds: return T("art.fonds.what")
        case .aktie: return T("art.aktie.what")
        case .anleihe: return T("art.anleihe.what")
        }
    }
}

/// Art einer Buchung im Depot.
enum BuchungsArt: String, CaseIterable, Codable, Identifiable {
    case kauf, verkauf, ausschuettung, gebuehr, steuer
    /// Split, Zusammenlegung, Einbuchung oder Ausbuchung: `stueck` ist der Bestand DANACH, der Einstand bleibt.
    case kapitalmassnahme

    var id: String { rawValue }

    var titel: String {
        switch self {
        case .kauf: return T("booking.buy")
        case .verkauf: return T("booking.sell")
        case .ausschuettung: return T("booking.payout")
        case .gebuehr: return T("booking.fee")
        case .steuer: return T("booking.tax")
        case .kapitalmassnahme: return T("booking.corporate")
        }
    }

    /// Ändert die Buchung die Stückzahl einer Position?
    var bewegtStuecke: Bool { self == .kauf || self == .verkauf || self == .kapitalmassnahme }
}

/// Woher eine Buchung stammt.
enum Erfassung: String, Codable {
    case dokument, hand
}

/// Branche einer Position (gespeichert als Kennung, angezeigt übersetzt).
enum Branche: String, CaseIterable, Identifiable {
    case breit, finanzen, versicherung, industrie, technik, gesundheit, konsum, energie, sonstige

    var id: String { rawValue }

    var titel: String {
        switch self {
        case .breit: return T("sector.broad")
        case .finanzen: return T("sector.finance")
        case .versicherung: return T("sector.insurance")
        case .industrie: return T("sector.industry")
        case .technik: return T("sector.tech")
        case .gesundheit: return T("sector.health")
        case .konsum: return T("sector.consumer")
        case .energie: return T("sector.energy")
        case .sonstige: return T("sector.other")
        }
    }

    static func titel(_ kennung: String) -> String {
        Branche(rawValue: kennung)?.titel ?? kennung
    }
}

/// Länder-Anzeige: Positionen speichern einen Ländercode („DE“, „US“) oder „001“ für weltweit gestreut.
enum LandName {
    static let welt = "001"

    static func titel(_ code: String) -> String {
        if code == welt { return T("country.world") }
        return AppSprache.locale.localizedString(forRegionCode: code) ?? code
    }
}

/// Ein Wertpapier im Depot. Alle Daten bleiben auf dem Gerät.
@Model
final class Position {
    var isin: String
    var name: String
    var artRaw: String
    var stueck: Double
    /// Einstandswert gesamt: Kurswert aller Käufe plus Kaufgebühren, abzüglich verkaufter Anteile.
    var einstand: Double
    /// Letzter bekannter Kurs je Stück (aus dem letzten Dokument oder von Hand nachgetragen).
    var letzterKurs: Double
    /// Datum dieses Kurses (wird immer angezeigt, Fassung 1 hat keine laufenden Kurse).
    var kursStand: Date
    /// Laufende Kosten (TER) in Prozent pro Jahr, z. B. 0,22.
    var laufendeKostenProzent: Double?
    /// Ländercode („DE“) oder „001“ für weltweit.
    var land: String?
    /// Kennung aus `Branche`.
    var branche: String?
    /// Anbieter oder Emittent, z. B. „Vanguard“ oder „Allianz“.
    var anbieter: String?

    init(isin: String, name: String, art: PapierArt, stueck: Double, einstand: Double, letzterKurs: Double, kursStand: Date,
         laufendeKostenProzent: Double? = nil, land: String? = nil, branche: String? = nil, anbieter: String? = nil) {
        self.isin = isin
        self.name = name
        self.artRaw = art.rawValue
        self.stueck = stueck
        self.einstand = einstand
        self.letzterKurs = letzterKurs
        self.kursStand = kursStand
        self.laufendeKostenProzent = laufendeKostenProzent
        self.land = land
        self.branche = branche
        self.anbieter = anbieter
    }

    var art: PapierArt {
        get { PapierArt(rawValue: artRaw) ?? .aktie }
        set { artRaw = newValue.rawValue }
    }

    var wert: Double { stueck * letzterKurs }

    /// Reine Werte für den Rechner.
    var daten: PositionsDaten {
        PositionsDaten(isin: isin, name: name, art: art, stueck: stueck, einstand: einstand, kurs: letzterKurs, kursStand: kursStand,
                       ter: laufendeKostenProzent, land: land, branche: branche, anbieter: anbieter)
    }

    /// Werte aus dem Rechner übernehmen (nach einer Buchung).
    func uebernehme(_ daten: PositionsDaten) {
        name = daten.name
        artRaw = daten.art.rawValue
        stueck = daten.stueck
        einstand = daten.einstand
        letzterKurs = daten.kurs
        kursStand = daten.kursStand
    }
}

/// Eine Buchung: Kauf, Verkauf, Ausschüttung, Gebühr, Steuer oder Kapitalmaßnahme.
@Model
final class Buchung {
    var datum: Date
    var artRaw: String
    var isin: String
    var name: String
    var stueck: Double
    /// Kurs je Stück (bei Ausschüttungen: Ausschüttung je Stück).
    var kurs: Double
    /// Kurswert bei Kauf und Verkauf, Bruttobetrag bei Ausschüttungen, Betrag bei Gebühr und Steuer.
    var betrag: Double
    var gebuehren: Double
    var steuern: Double
    var quelleRaw: String

    init(datum: Date, art: BuchungsArt, isin: String, name: String, stueck: Double = 0, kurs: Double = 0, betrag: Double = 0,
         gebuehren: Double = 0, steuern: Double = 0, quelle: Erfassung = .hand) {
        self.datum = datum
        self.artRaw = art.rawValue
        self.isin = isin
        self.name = name
        self.stueck = stueck
        self.kurs = kurs
        self.betrag = betrag
        self.gebuehren = gebuehren
        self.steuern = steuern
        self.quelleRaw = quelle.rawValue
    }

    var art: BuchungsArt {
        get { BuchungsArt(rawValue: artRaw) ?? .kauf }
        set { artRaw = newValue.rawValue }
    }

    var quelle: Erfassung {
        get { Erfassung(rawValue: quelleRaw) ?? .hand }
        set { quelleRaw = newValue.rawValue }
    }

    var daten: BuchungsDaten {
        BuchungsDaten(datum: datum, art: art, isin: isin, stueck: stueck, kurs: kurs, betrag: betrag, gebuehren: gebuehren, steuern: steuern)
    }
}

/// Speichert eine geprüfte Buchung und passt die Position an.
enum Verbuchung {
    /// Gibt `false` zurück, wenn ohne Plus eine elfte Position entstehen würde (dann nichts gespeichert).
    @discardableResult
    static func speichere(_ buchung: BuchungsDaten, name: String, papierArt: PapierArt, quelle: Erfassung,
                          positionen: [Position], darfNeuePosition: Bool, in context: ModelContext) -> Bool {
        let isin = buchung.isin.uppercased()
        let vorhanden = positionen.first { $0.isin.uppercased() == isin && !isin.isEmpty }
        if vorhanden == nil, buchung.art == .kauf || buchung.art == .kapitalmassnahme, !darfNeuePosition { return false }
        context.insert(Buchung(datum: buchung.datum, art: buchung.art, isin: isin, name: name, stueck: buchung.stueck, kurs: buchung.kurs,
                               betrag: buchung.betrag, gebuehren: buchung.gebuehren, steuern: buchung.steuern, quelle: quelle))
        if buchung.art.bewegtStuecke {
            let neu = Rechner.nachBuchung(vorhanden?.daten, buchung, name: name, art: papierArt)
            if let vorhanden {
                if let neu { vorhanden.uebernehme(neu) } else { context.delete(vorhanden) }
            } else if let neu {
                context.insert(Position(isin: neu.isin, name: neu.name, art: neu.art, stueck: neu.stueck, einstand: neu.einstand,
                                        letzterKurs: neu.kurs, kursStand: neu.kursStand))
            }
        }
        try? context.save()
        return true
    }
}
