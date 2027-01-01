import Foundation
import SwiftData

/// Reine Werte einer Position (ohne SwiftData), damit der Rechner leicht zu prüfen ist.
struct PositionsDaten: Equatable {
    var isin: String
    var name: String
    var art: PapierArt
    var stueck: Double
    var einstand: Double
    var kurs: Double
    var kursStand: Date
    var ter: Double? = nil
    var land: String? = nil
    var branche: String? = nil
    var anbieter: String? = nil
    /// `false`: Der Bestand kommt aus einem Depotauszug, der Kaufpreis ist unbekannt. Dann ist `einstand` 0 und zählt nirgends mit.
    var einstandBekannt = true

    var wert: Double { stueck * kurs }
    /// Ohne bekannten Kaufpreis gibt es keinen Gewinn.
    var gewinn: Double { einstandBekannt ? wert - einstand : 0 }
}

/// Reine Werte einer Buchung.
struct BuchungsDaten: Equatable {
    var datum: Date
    var art: BuchungsArt
    var isin: String
    var stueck: Double = 0
    var kurs: Double = 0
    var betrag: Double = 0
    var gebuehren: Double = 0
    var steuern: Double = 0
    /// Im Ausland einbehaltene Quellensteuer (getrennt von der heimischen Steuer).
    var quellensteuer: Double = 0
    /// Uhrzeit ausdrücklich vom Nutzer gesetzt (Belege nennen oft nur den Tag).
    var mitUhrzeit = false
    /// Die gespeicherte Buchung dahinter; `nil`, solange nichts gespeichert ist.
    var kennung: PersistentIdentifier? = nil
}

/// Land für Steuer-Übersicht und Währung (Fragebogen und Profil).
enum Steuerland: String, CaseIterable, Identifiable {
    case de, at, ch

    static let key = "depot.land"
    var id: String { rawValue }

    static var aktuell: Steuerland {
        Steuerland(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? .de
    }

    var waehrung: String { self == .ch ? "CHF" : "EUR" }

    var titel: String {
        switch self {
        case .de: return T("land.de")
        case .at: return T("land.at")
        case .ch: return T("land.ch")
        }
    }
}

/// Einstellungen des Depots (Profil).
enum DepotEinstellung {
    /// Zusammen veranlagt (DE: 2.000 € statt 1.000 €).
    static let gemeinsamKey = "depot.gemeinsam"
    /// Betrag des Freistellungsauftrags bei dieser Bank.
    static let freistellungKey = "depot.freistellung"
    /// Freistellungsauftrag nach dem Umschalten auf gemeinsame oder getrennte Veranlagung. Eigene Beträge bleiben stehen.
    static func freistellung(nachUmschalten gemeinsam: Bool, bisher: Double) -> Double {
        if gemeinsam, bisher == Rechner.pauschbetragDE { return Rechner.pauschbetragDEGemeinsam }
        if !gemeinsam, bisher > Rechner.pauschbetragDE { return Rechner.pauschbetragDE }
        return bisher
    }
    /// Depotgebühr im Jahr.
    static let depotgebuehrKey = "depot.depotgebuehr"
    static let berichtigtKey = "depot.freistellung.berichtigt"

    /// Frühere Fassungen lasen auf Englisch „1,000“ als 1 € und speicherten das. Einmal beim Start: genau 1 wird 1.000, genau 2 wird 2.000.
    static func berichtigeFreistellung(_ defaults: UserDefaults = .standard) {
        guard !defaults.bool(forKey: berichtigtKey) else { return }
        defaults.set(true, forKey: berichtigtKey)
        let bisher = defaults.double(forKey: freistellungKey)
        if bisher == 1 || bisher == 2 { defaults.set(bisher * 1000, forKey: freistellungKey) }
    }

    /// Alle Einstellungen, die „Alle Daten löschen“ mit entfernt, dazu die zwei Merker des Kerns für die Bewertungsfrage. Es bleiben der Zähler
    /// der Gratis-Auslesungen im Schlüsselbund und `berichtigtKey` (sonst würde ein selbst eingetragener Freistellungsauftrag von 1 € geändert).
    static let alleKeys = [Steuerland.key, gemeinsamKey, freistellungKey, depotgebuehrKey, AppSprache.key, AppSperre.key, BetraegeAusblenden.key, LookVariant.storageKey,
                           "core.positiveMoments", "core.reviewAskedVersion"]

    /// Betrag aus einem Feld in „Ich“: leer heißt 0; `nil`, wenn es sich nicht lesen lässt (dann gilt der bisherige weiter).
    static func betrag(ausFeld text: String, locale: Locale = AppSprache.locale, tastatur: Locale = .autoupdatingCurrent) -> Double? {
        text.trimmingCharacters(in: .whitespaces).isEmpty ? 0 : Eingabe.zahl(text, stellen: 2, locale: locale, tastatur: tastatur)
    }

    static func loesche(_ defaults: UserDefaults = .standard) {
        for key in alleKeys { defaults.removeObject(forKey: key) }
    }
}

/// Alle Rechnungen der App. Rein und ohne Seiteneffekte. Ergebnisse sind Feststellungen, keine Empfehlungen.
enum Rechner {
    // MARK: Wert und Gewinn

    static func depotwert(_ positionen: [PositionsDaten]) -> Double {
        positionen.reduce(0.0) { $0 + $1.wert }
    }

    static func einstand(_ positionen: [PositionsDaten]) -> Double {
        positionen.reduce(0.0) { $0 + ($1.einstandBekannt ? $1.einstand : 0) }
    }

    /// Gewinn oder Verlust seit Kauf (laut letztem bekannten Kurs), nur für Positionen mit bekanntem Kaufpreis.
    static func gewinn(_ positionen: [PositionsDaten]) -> Double {
        positionen.reduce(0.0) { $0 + $1.gewinn }
    }

    /// So weit dürfen Auszug und Belege bei den Stücken auseinanderliegen: Auszüge drucken Bruchstücke gerundet.
    static let stueckGleich = 0.001

    /// Gewinn seit Kauf in Prozent des Einstands; `nil` ohne Einstand.
    static func gewinnProzent(_ positionen: [PositionsDaten]) -> Double? {
        let basis = einstand(positionen)
        guard basis > 0 else { return nil }
        return gewinn(positionen) / basis * 100
    }

    /// Ältestes Kursdatum: So alt ist der Gesamtwert höchstens.
    static func stand(_ positionen: [PositionsDaten]) -> Date? {
        positionen.map(\.kursStand).min()
    }

    // MARK: Kosten im Jahr

    /// Kosten des Depots. „Kostet mich im Jahr“ sind nur die laufenden Kosten (Depotgebühr + Fondskosten);
    /// Ordergebühren der letzten 12 Monate stehen getrennt als einmalige Gebühren.
    struct Kosten: Equatable {
        /// Einmalige Gebühren der letzten 12 Monate (Order, Börse, fremde Spesen, eigene Gebühren-Buchungen).
        var ordergebuehren: Double
        var depotgebuehr: Double
        var fondskosten: Double

        /// Laufende Kosten im Jahr: Depotgebühr + Summe(Wert × TER). Ohne Ordergebühren.
        var laufend: Double { depotgebuehr + fondskosten }

        /// Laufende Kosten im Jahr als Anteil am Depotwert in Prozent; `nil` bei leerem Depot.
        func anteil(am depotwert: Double) -> Double? {
            depotwert > 0 ? laufend * 100 / depotwert : nil
        }
    }

    /// Liegt der Tag in den zwölf Monaten bis zum Stichtag? Verglichen werden Kalendertage: Belege ohne Uhrzeit stehen auf 12 Uhr
    /// und gehören auch am Vormittag schon dazu.
    static func inLetzten12Monaten(_ datum: Date, stichtag: Date, calendar: Calendar = .app) -> Bool {
        let heute = calendar.startOfDay(for: stichtag), tag = calendar.startOfDay(for: datum)
        let beginn = calendar.date(byAdding: .month, value: -12, to: heute) ?? heute
        return tag > beginn && tag <= heute
    }

    /// Kosten: laufend (Depotgebühr + Summe(Wert × laufende Kosten)) und getrennt die einmaligen Gebühren
    /// der letzten 12 Monate (Gebühren aller Buchungen und eigene Gebühren-Buchungen).
    static func kostenImJahr(positionen: [PositionsDaten], buchungen: [BuchungsDaten], depotgebuehr: Double,
                             stichtag: Date, calendar: Calendar = .app) -> Kosten {
        let order = buchungen
            .filter { inLetzten12Monaten($0.datum, stichtag: stichtag, calendar: calendar) }
            .reduce(0.0) { summe, buchung in
                summe + max(0, buchung.gebuehren) + (buchung.art == .gebuehr ? abs(buchung.betrag) : 0)
            }
        return Kosten(ordergebuehren: Rechner.runde(order), depotgebuehr: max(0, depotgebuehr), fondskosten: fondskosten(positionen))
    }

    /// Bei wie vielen Fonds und ETFs die laufenden Kosten (TER) fehlen. Fehlt etwas, darf die App keine fertige Summe behaupten.
    static func terFehlt(_ positionen: [PositionsDaten]) -> (fehlt: Int, fonds: Int) {
        let fonds = positionen.filter { $0.art == .etf || $0.art == .fonds }
        return (fonds.filter { $0.ter == nil }.count, fonds.count)
    }

    /// Laufende Fondskosten im Jahr: Summe(Wert × TER).
    static func fondskosten(_ positionen: [PositionsDaten]) -> Double {
        positionen.reduce(0.0) { $0 + $1.wert * max(0, $1.ter ?? 0) / 100 }
    }

    // MARK: Freibetrag

    static let pauschbetragDE = 1000.0
    static let pauschbetragDEGemeinsam = 2000.0
    /// AT: Kapitalertragsteuer 27,5 % (kein Freibetrag). CH: Verrechnungssteuer 35 %. Nur zur Erklärung angezeigt.
    static let kestAT = 0.275
    static let verrechnungssteuerCH = 0.35

    /// Hauptanzeige je Land: DE Pauschbetrag-Zähler, AT einbehaltene KESt, CH einbehaltene Verrechnungssteuer.
    struct Freibetrag: Equatable {
        var land: Steuerland
        /// Sparer-Pauschbetrag (nur DE).
        var grenze: Double?
        /// Steuerpflichtige Erträge im Kalenderjahr.
        var verbraucht: Double
        /// Dieses Jahr einbehaltene Steuern auf Ausschüttungen (AT: KESt, CH: Verrechnungssteuer, DE: KapESt/Soli/KiSt).
        var einbehalten: Double
        /// Davon: Ausschüttungen und realisierte Gewinne (nach Verrechnung mit Verlusten, nicht unter 0).
        var ausAusschuettungen: Double = 0
        var ausVerkaeufen: Double = 0
        /// Nur AT: alle einbehaltene KESt und davon durch Verlustausgleich gutgeschriebene; `einbehalten` ist der Rest, nie unter null.
        var einbehaltenVorGutschrift: Double = 0
        var gutgeschrieben: Double = 0

        var rest: Double? { grenze.map { max(0, $0 - verbraucht) } }

        /// Verbrauchter Anteil 0…1 (nur DE).
        var anteil: Double? {
            guard let grenze, grenze > 0 else { return nil }
            return min(1, verbraucht / grenze)
        }

        /// Betrag, den das Zählwerk zeigt.
        var zaehlerWert: Double { land == .de ? verbraucht : einbehalten }
    }

    /// Ausschüttungen eines Kalenderjahrs (Bruttobeträge). Für den Freibetrag kommen realisierte Gewinne dazu (`freibetrag`).
    /// Die Vorabpauschale folgt in einem späteren Schritt.
    static func steuerpflichtigeErtraege(_ buchungen: [BuchungsDaten], jahr: Int, calendar: Calendar = .app) -> Double {
        buchungen
            .filter { $0.art == .ausschuettung && calendar.component(.year, from: $0.datum) == jahr }
            .reduce(0.0) { $0 + max(0, $1.betrag) }
    }

    /// Ein Verkauf mit Ergebnis (Erlös abzüglich Gebühren und anteiligem Einstand nach Durchschnittskosten).
    struct Verkauf: Equatable {
        var datum: Date
        var isin: String
        var erloes: Double
        var ergebnis: Double
        /// Die Buchung des Verkaufs.
        var kennung: PersistentIdentifier? = nil
    }

    /// Spielt alle Käufe und Verkäufe je Wertpapier in zeitlicher Reihenfolge nach und liefert die Verkäufe mit Ergebnis.
    /// Verkäufe ohne erfassten Kauf haben unbekannten Einstand und werden ausgelassen (die App sagt das dazu).
    /// Dasselbe gilt für Stücke aus einem Depotauszug: Ihr Kaufpreis ist unbekannt, sie ergeben weder Gewinn noch Verlust.
    static func verkaeufe(_ buchungen: [BuchungsDaten]) -> [Verkauf] {
        var bestand: [String: (stueck: Double, einstand: Double)] = [:]
        var ohneKaufpreis: Set<String> = []
        var ergebnis: [Verkauf] = []
        let sortiert = zeitlich(buchungen)
        for buchung in sortiert {
            let isin = buchung.isin.uppercased()
            switch buchung.art {
            case .kauf:
                var b = bestand[isin] ?? (0, 0)
                b.stueck += buchung.stueck
                b.einstand += buchung.betrag + buchung.gebuehren
                bestand[isin] = b
            case .verkauf:
                guard var b = bestand[isin], b.stueck > 0 else { continue }
                if ohneKaufpreis.contains(isin) {
                    b.stueck = max(0, b.stueck - buchung.stueck)
                    bestand[isin] = b.stueck > 0.000_001 ? b : nil
                    if bestand[isin] == nil { ohneKaufpreis.remove(isin) }
                    continue
                }
                let anteil = min(1, buchung.stueck / b.stueck)
                let einstand = b.einstand * anteil
                // Mehr verkauft als erfasst: nur für den Teil mit bekanntem Kauf gibt es ein Ergebnis.
                let gedeckt = buchung.stueck > b.stueck ? b.stueck / buchung.stueck : 1
                let erloes = (buchung.betrag - buchung.gebuehren) * gedeckt
                ergebnis.append(Verkauf(datum: buchung.datum, isin: isin, erloes: runde(erloes), ergebnis: runde(erloes - einstand), kennung: buchung.kennung))
                b.einstand -= einstand
                b.stueck = max(0, b.stueck - buchung.stueck)
                bestand[isin] = b.stueck > 0.000_001 ? b : nil
            case .kapitalmassnahme:
                // Bestand danach; der Einstand bleibt (Split/Zusammenlegung), Einbuchung neuer Papiere mit erfasstem Betrag.
                if buchung.stueck <= 0.000_001 {
                    bestand[isin] = nil
                    ohneKaufpreis.remove(isin)
                } else if var b = bestand[isin] {
                    b.stueck = buchung.stueck
                    bestand[isin] = b
                } else {
                    bestand[isin] = (buchung.stueck, max(0, buchung.betrag))
                }
            case .bestand:
                // Ergeben die Käufe genau diese Stücke, bleibt ihr Kaufpreis bekannt.
                if abs((bestand[isin]?.stueck ?? 0) - buchung.stueck) <= stueckGleich { continue }
                bestand[isin] = (buchung.stueck, 0)
                ohneKaufpreis.insert(isin)
            case .ausschuettung, .gebuehr, .steuer:
                continue
            }
        }
        return ergebnis
    }

    /// Realisierte Gewinne minus Verluste eines Kalenderjahrs (kann negativ sein).
    static func realisierteGewinne(_ buchungen: [BuchungsDaten], jahr: Int, calendar: Calendar = .app) -> Double {
        runde(verkaeufe(buchungen).filter { calendar.component(.year, from: $0.datum) == jahr }.reduce(0.0) { $0 + $1.ergebnis })
    }

    static func freibetrag(land: Steuerland, gemeinsam: Bool, buchungen: [BuchungsDaten], jahr: Int,
                           calendar: Calendar = .app) -> Freibetrag {
        let ausschuettungen = steuerpflichtigeErtraege(buchungen, jahr: jahr, calendar: calendar)
        let gewinne = max(0, realisierteGewinne(buchungen, jahr: jahr, calendar: calendar))
        // Österreich: KESt fällt auch beim Verkauf an und wird bei Verlusten gutgeschrieben. Deutschland und die Schweiz unverändert.
        let steuer = kest(buchungen, jahr: jahr, calendar: calendar)
        let einbehalten = land == .at ? max(0, runde(steuer.einbehalten - steuer.gutgeschrieben))
                                      : max(0, runde(steuernAufAusschuettungen(buchungen, jahr: jahr, calendar: calendar)))
        let grenze: Double? = land == .de ? (gemeinsam ? pauschbetragDEGemeinsam : pauschbetragDE) : nil
        return Freibetrag(land: land, grenze: grenze, verbraucht: runde(ausschuettungen + gewinne), einbehalten: einbehalten,
                          ausAusschuettungen: ausschuettungen, ausVerkaeufen: gewinne, einbehaltenVorGutschrift: land == .at ? steuer.einbehalten : einbehalten,
                          gutgeschrieben: land == .at ? steuer.gutgeschrieben : 0)
    }

    /// Was die Belege eines Jahres an KESt nennen: einbehalten bei Ausschüttungen und Verkäufen und als eigene Steuerbuchung
    /// (etwa für thesaurierende Fonds), gutgeschrieben beim Verlustausgleich. Gerechnet wird nichts, nur zusammengezählt.
    static func kest(_ buchungen: [BuchungsDaten], jahr: Int, calendar: Calendar = .app) -> (einbehalten: Double, gutgeschrieben: Double) {
        let betraege = buchungen.filter { calendar.component(.year, from: $0.datum) == jahr }.map { b -> Double in
            switch b.art {
            case .ausschuettung, .verkauf: return b.steuern
            case .steuer: return b.betrag
            case .kauf, .gebuehr, .kapitalmassnahme, .bestand: return 0
            }
        }
        return (runde(betraege.filter { $0 > 0 }.reduce(0, +)), runde(-betraege.filter { $0 < 0 }.reduce(0, +)))
    }

    // MARK: Streuung und Klumpen

    enum Merkmal: String, CaseIterable, Identifiable {
        case land, branche, anbieter
        var id: String { rawValue }
    }

    struct Anteil: Equatable, Identifiable {
        /// Kennung (Ländercode, Branche, Anbieter); leer = unbekannt.
        var name: String
        var wert: Double
        var prozent: Double
        var id: String { name }
    }

    /// Zu welcher Gruppe eine Position zählt; leer = unbekannt.
    static func gruppe(_ position: PositionsDaten, nach merkmal: Merkmal) -> String {
        let schluessel: String?
        switch merkmal {
        case .land: schluessel = position.land
        case .branche: schluessel = position.branche
        case .anbieter:
            // Eine Einzelaktie hat keinen Anbieter: Da steht ihr Name, geschrieben wie im Depot.
            let name = Kurzname.teile(position.name).name
            schluessel = position.art == .aktie && !name.isEmpty ? name : position.anbieter
        }
        return (schluessel ?? "").trimmingCharacters(in: .whitespaces)
    }

    /// Anteile am Depotwert nach Land, Branche oder Anbieter, größter zuerst.
    static func streuung(_ positionen: [PositionsDaten], nach merkmal: Merkmal) -> [Anteil] {
        let gesamt = depotwert(positionen)
        guard gesamt > 0 else { return [] }
        var summen: [String: Double] = [:]
        for position in positionen { summen[gruppe(position, nach: merkmal), default: 0] += position.wert }
        return summen
            .map { Anteil(name: $0.key, wert: $0.value, prozent: $0.value * 100 / gesamt) }
            .sorted { $0.wert == $1.wert ? $0.name < $1.name : $0.wert > $1.wert }
    }

    /// „Von je 100 €“: Anteile als ganze Euro, die zusammen genau 100 ergeben (größter Rest bekommt den Rundungs-Euro).
    /// Unbekannte Angaben (leerer Name) bleiben als eigener Teil „offen“ erhalten.
    static func jeHundert(_ anteile: [Anteil]) -> [(name: String, euro: Int)] {
        let gesamt = anteile.reduce(0.0) { $0 + max(0, $1.prozent) }
        guard gesamt > 0 else { return [] }
        let roh = anteile.map { max(0, $0.prozent) * 100 / gesamt }
        var euro = roh.map { Int($0.rounded(.down)) }
        var rest = 100 - euro.reduce(0, +)
        let nachRest = roh.indices.sorted { (roh[$0] - Double(euro[$0])) > (roh[$1] - Double(euro[$1])) }
        for index in nachRest where rest > 0 {
            euro[index] += 1
            rest -= 1
        }
        return anteile.indices.map { (anteile[$0].name, euro[$0]) }
    }

    /// Anteil (0–100) des Depotwerts ohne Angabe zu diesem Merkmal.
    static func offenProzent(_ positionen: [PositionsDaten], nach merkmal: Merkmal) -> Double {
        streuung(positionen, nach: merkmal).first { $0.name.isEmpty }?.prozent ?? 0
    }

    static let grenzeEinzelwert = 20.0
    static let grenzeLand = 60.0

    /// Eine Feststellung über Gewicht im Depot, kein Rat.
    enum Klumpen: Equatable {
        /// Eine einzelne Aktie oder Anleihe hat mehr als 20 % Anteil.
        case einzelwert(name: String, prozent: Double)
        /// Ein Land hat mehr als 60 % Anteil (weltweit gestreute Fonds zählen nicht als ein Land).
        case land(code: String, prozent: Double)
    }

    static func klumpen(_ positionen: [PositionsDaten]) -> [Klumpen] {
        let gesamt = depotwert(positionen)
        guard gesamt > 0 else { return [] }
        var ergebnis: [Klumpen] = []
        for position in positionen.sorted(by: { $0.wert > $1.wert }) where position.art == .aktie || position.art == .anleihe {
            let prozent = position.wert * 100 / gesamt
            if prozent > grenzeEinzelwert { ergebnis.append(.einzelwert(name: position.name, prozent: prozent)) }
        }
        for anteil in streuung(positionen, nach: .land) where !anteil.name.isEmpty && anteil.name != LandName.welt {
            if anteil.prozent > grenzeLand { ergebnis.append(.land(code: anteil.name, prozent: anteil.prozent)) }
        }
        return ergebnis
    }

    // MARK: Ausschüttungen

    /// Bruttobeträge der Ausschüttungen je Monat (Index 0 = Januar).
    static func ausschuettungenProMonat(_ buchungen: [BuchungsDaten], jahr: Int, calendar: Calendar = .app) -> [Double] {
        var monate = Array(repeating: 0.0, count: 12)
        for buchung in buchungen where buchung.art == .ausschuettung && calendar.component(.year, from: buchung.datum) == jahr {
            let monat = calendar.component(.month, from: buchung.datum)
            if (1...12).contains(monat) { monate[monat - 1] += max(0, buchung.betrag) }
        }
        return monate
    }

    /// Erwartete Ausschüttungen „wie im Vorjahr“: für das laufende Jahr die Nettobeträge des Vorjahrs in den noch kommenden Monaten
    /// (ab dem Monat nach `stichtag`), sonst null. Reine Annahme aus den eigenen Gutschriften, keine Marktdaten.
    static func erwartetProMonat(_ buchungen: [BuchungsDaten], jahr: Int, stichtag: Date, calendar: Calendar = .app) -> [Double] {
        guard calendar.component(.year, from: stichtag) == jahr else { return Array(repeating: 0, count: 12) }
        // Netto wie die erhaltenen Zahlungen, sonst wirkte dieselbe Zahlung im Vorjahr höher.
        let vorjahr = ausschuettungsJahr(buchungen, jahr: jahr - 1, calendar: calendar).monate.map { $0.reduce(0.0) { $0 + netto($1) } }
        let monat = calendar.component(.month, from: stichtag)
        return vorjahr.enumerated().map { $0.offset + 1 > monat ? $0.element : 0 }
    }

    /// Ausschüttungs-Kennzahlen in Worten: letzte 12 Monate, im Schnitt pro Monat, Ertrag auf den Einstand.
    struct AusschuettungsKennzahlen: Equatable {
        var letzte12: Double
        var proMonat: Double { letzte12 / 12 }
        /// Prozent (0–100) auf den Einstand des heutigen Depots; nil ohne Einstand.
        var aufEinstand: Double?
    }

    static func ausschuettungsKennzahlen(_ buchungen: [BuchungsDaten], positionen: [PositionsDaten], stichtag: Date,
                                         calendar: Calendar = .app) -> AusschuettungsKennzahlen {
        let summe = buchungen
            .filter { $0.art == .ausschuettung && inLetzten12Monaten($0.datum, stichtag: stichtag, calendar: calendar) }
            .reduce(0.0) { $0 + max(0, $1.betrag) }
        // Fehlt zu einem Papier der Kaufpreis, wäre die Prozentzahl zu hoch.
        let gesamtEinstand = positionen.allSatisfy(\.einstandBekannt) ? Rechner.einstand(positionen) : 0
        return AusschuettungsKennzahlen(letzte12: runde(summe), aufEinstand: gesamtEinstand > 0 ? summe * 100 / gesamtEinstand : nil)
    }

    /// Einbehaltene Steuern auf Ausschüttungen eines Jahres.
    static func steuernAufAusschuettungen(_ buchungen: [BuchungsDaten], jahr: Int, calendar: Calendar = .app) -> Double {
        buchungen
            .filter { $0.art == .ausschuettung && calendar.component(.year, from: $0.datum) == jahr }
            .reduce(0.0) { $0 + $1.steuern }
    }

    /// Ausschüttungen eines Kalenderjahrs Monat für Monat (Ausschüttungen-Ansicht): nur erfasste Gutschriften, keine Schätzung.
    struct AusschuettungsJahr: Equatable {
        /// Gutschriften je Monat (Index 0 = Januar), je Monat nach Datum sortiert.
        var monate: [[BuchungsDaten]]
        var brutto: Double
        var steuer: Double
        var anzahl: Int
        /// Datum der letzten erfassten Gutschrift im Jahr.
        var letzte: Date?
        var gebuehren: Double = 0

        /// Gutgeschrieben nach Steuern und Gebühren.
        var netto: Double { Rechner.runde(max(0, brutto - steuer - gebuehren)) }
    }

    /// Netto einer Gutschrift, wie es auf dem Konto ankam: Bruttobetrag minus einbehaltene Steuern und Gebühren (nicht unter 0). Erstattete
    /// Steuer hat ein Minus und kommt dazu.
    static func netto(_ buchung: BuchungsDaten) -> Double {
        max(0, buchung.betrag - buchung.steuern - max(0, buchung.quellensteuer) - max(0, buchung.gebuehren))
    }

    static func ausschuettungsJahr(_ buchungen: [BuchungsDaten], jahr: Int, calendar: Calendar = .app) -> AusschuettungsJahr {
        let imJahr = buchungen
            .filter { $0.art == .ausschuettung && calendar.component(.year, from: $0.datum) == jahr }
            .sorted { $0.datum < $1.datum }
        var monate: [[BuchungsDaten]] = Array(repeating: [], count: 12)
        for buchung in imJahr {
            let monat = calendar.component(.month, from: buchung.datum)
            if (1...12).contains(monat) { monate[monat - 1].append(buchung) }
        }
        let brutto = imJahr.reduce(0.0) { $0 + max(0, $1.betrag) }
        let steuer = imJahr.reduce(0.0) { $0 + $1.steuern + max(0, $1.quellensteuer) }
        return AusschuettungsJahr(monate: monate, brutto: runde(brutto), steuer: runde(steuer), anzahl: imJahr.count,
                                  letzte: imJahr.last?.datum, gebuehren: runde(imJahr.reduce(0.0) { $0 + max(0, $1.gebuehren) }))
    }

    /// Bereits erhaltene Ausschüttungen eines Wertpapiers (alle Jahre).
    struct ErhalteneAusschuettungen: Equatable {
        var brutto: Double
        var netto: Double
        var anzahl: Int
        var von: Date?
        var bis: Date?
    }

    static func erhalteneAusschuettungen(_ buchungen: [BuchungsDaten], isin: String) -> ErhalteneAusschuettungen {
        let schluessel = isin.uppercased()
        let liste = buchungen
            .filter { $0.art == .ausschuettung && $0.isin.uppercased() == schluessel }
            .sorted { $0.datum < $1.datum }
        return ErhalteneAusschuettungen(brutto: runde(liste.reduce(0.0) { $0 + max(0, $1.betrag) }),
                                        netto: runde(liste.reduce(0.0) { $0 + Rechner.netto($1) }),
                                        anzahl: liste.count, von: liste.first?.datum, bis: liste.last?.datum)
    }

    /// Ausschüttender Fonds oder ETF: Gutschriften erfasst oder der Name sagt es („Dist“, „Dis“, „ausschüttend“).
    static func ausschuettend(name: String, art: PapierArt, isin: String, buchungen: [BuchungsDaten]) -> Bool {
        guard art == .etf || art == .fonds else { return false }
        let schluessel = isin.uppercased()
        if buchungen.contains(where: { $0.art == .ausschuettung && $0.isin.uppercased() == schluessel }) { return true }
        let woerter = name.lowercased().components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty }
        let merkmale: Set<String> = ["dist", "dis", "distributing", "ausschüttend", "ausschuettend", "distribution"]
        return woerter.contains { merkmale.contains($0) }
    }

    // MARK: Bestand je Wertpapier

    /// Ein Schritt in der Entstehung eines Bestands (Kauf, Verkauf oder Kapitalmaßnahme).
    struct BestandsSchritt: Equatable {
        var datum: Date
        var art: BuchungsArt
        /// Änderung der Stückzahl (+ Kauf, − Verkauf, Kapitalmaßnahme: neuer Bestand minus alter).
        var aenderung: Double
        /// Bestand nach diesem Schritt.
        var bestand: Double
        var kurs: Double
        /// Kauf: Kurswert plus Gebühr; Verkauf: Erlös nach Gebühr; Kapitalmaßnahme: erfasster Betrag.
        var betrag: Double
        var gebuehr: Double
        /// Die Buchung, aus der dieser Schritt entstand.
        var kennung: PersistentIdentifier? = nil
    }

    struct BestandsEntstehung: Equatable {
        var schritte: [BestandsSchritt]
        /// Kaufgebühren, die im heutigen Anschaffungswert stecken (nach Verkäufen anteilig gekürzt).
        var gebuehrenImEinstand: Double

        var bestand: Double { schritte.last?.bestand ?? 0 }
    }

    /// Spielt Käufe, Verkäufe und Kapitalmaßnahmen eines Wertpapiers in zeitlicher Reihenfolge nach.
    static func bestandsEntstehung(_ buchungen: [BuchungsDaten], isin: String) -> BestandsEntstehung {
        let schluessel = isin.uppercased()
        let sortiert = zeitlich(buchungen.filter { $0.isin.uppercased() == schluessel && $0.art.bewegtStuecke })
        var bestand = 0.0
        var gebuehren = 0.0
        var schritte: [BestandsSchritt] = []
        for buchung in sortiert {
            let gebuehr = max(0, buchung.gebuehren)
            switch buchung.art {
            case .kauf:
                bestand += buchung.stueck
                gebuehren += gebuehr
                schritte.append(BestandsSchritt(datum: buchung.datum, art: .kauf, aenderung: buchung.stueck, bestand: bestand,
                                                kurs: buchung.kurs, betrag: runde(buchung.betrag + gebuehr), gebuehr: gebuehr, kennung: buchung.kennung))
            case .verkauf:
                let menge = min(buchung.stueck, bestand)
                if bestand > 0 { gebuehren *= 1 - menge / bestand }
                bestand = max(0, bestand - buchung.stueck)
                schritte.append(BestandsSchritt(datum: buchung.datum, art: .verkauf, aenderung: -buchung.stueck, bestand: bestand,
                                                kurs: buchung.kurs, betrag: runde(buchung.betrag - gebuehr), gebuehr: gebuehr, kennung: buchung.kennung))
            case .kapitalmassnahme:
                let neu = max(0, buchung.stueck)
                if neu <= 0.000_001 { gebuehren = 0 }
                schritte.append(BestandsSchritt(datum: buchung.datum, art: .kapitalmassnahme, aenderung: neu - bestand, bestand: neu,
                                                kurs: buchung.kurs, betrag: runde(max(0, buchung.betrag)), gebuehr: gebuehr, kennung: buchung.kennung))
                bestand = neu
            case .bestand:
                let neu = max(0, buchung.stueck), passt = abs(neu - bestand) <= stueckGleich
                if !passt { gebuehren = 0 }
                schritte.append(BestandsSchritt(datum: buchung.datum, art: .bestand, aenderung: passt ? 0 : neu - bestand, bestand: passt ? bestand : neu,
                                                kurs: buchung.kurs, betrag: 0, gebuehr: 0, kennung: buchung.kennung))
                if !passt { bestand = neu }
            case .ausschuettung, .gebuehr, .steuer:
                continue
            }
        }
        return BestandsEntstehung(schritte: schritte, gebuehrenImEinstand: runde(gebuehren))
    }

    /// Wertpapiere, von denen mehr verkauft als gekauft erfasst ist: Es fehlt ein Kaufbeleg. Wert = fehlende Stücke.
    static func fehlendeKaeufe(_ buchungen: [BuchungsDaten]) -> [String: Double] {
        var bestand: [String: Double] = [:]
        var fehlt: [String: Double] = [:]
        var ohneKaufpreis: Set<String> = []
        for buchung in zeitlich(buchungen) {
            let isin = buchung.isin.uppercased()
            switch buchung.art {
            case .kauf: bestand[isin, default: 0] += buchung.stueck
            case .kapitalmassnahme:
                bestand[isin] = max(0, buchung.stueck)
                // Ausgebucht: Was danach gekauft wird, hat wieder einen bekannten Kaufpreis.
                if buchung.stueck <= 0.000_001 { ohneKaufpreis.remove(isin) }
            case .bestand:
                if abs(bestand[isin, default: 0] - buchung.stueck) <= stueckGleich { continue }
                bestand[isin] = buchung.stueck
                ohneKaufpreis.insert(isin)
            case .verkauf:
                let rest = bestand[isin, default: 0] - buchung.stueck
                // Verkauft aus einem Depotauszug: Zu diesen Stücken fehlt der Kauf, ihr Ergebnis kennt die App nicht.
                if ohneKaufpreis.contains(isin) { fehlt[isin, default: 0] += buchung.stueck } else if rest < -0.000_001 { fehlt[isin, default: 0] -= rest }
                bestand[isin] = max(0, rest)
                if rest <= 0.000_001 { ohneKaufpreis.remove(isin) }
            case .ausschuettung, .gebuehr, .steuer: continue
            }
        }
        return fehlt
    }

    // MARK: Buchen

    /// Buchungen in zeitlicher Reihenfolge nach Kalendertag, je Tag Wertpapier für Wertpapier. Am selben Tag zählt der Kauf vor der
    /// Kapitalmaßnahme und dem Verkauf, denn Belege nennen meist nur das Datum. Uhrzeiten zählen, sobald alle Käufe und Verkäufe
    /// dieses einen Wertpapiers an dem Tag eine haben; Ausschüttungen und andere Papiere spielen dafür keine Rolle.
    static func zeitlich(_ buchungen: [BuchungsDaten], calendar: Calendar = .app) -> [BuchungsDaten] {
        func rang(_ art: BuchungsArt) -> Int { art == .kauf ? 0 : art == .kapitalmassnahme ? 1 : 2 }
        typealias Eintrag = EnumeratedSequence<[BuchungsDaten]>.Element
        let tage = Dictionary(grouping: Array(buchungen.enumerated())) { calendar.startOfDay(for: $0.element.datum) }
        return tage.keys.sorted().flatMap { tag -> [BuchungsDaten] in
            let papiere = Dictionary(grouping: tage[tag] ?? []) { $0.element.isin.uppercased() }
            return papiere.keys.sorted().flatMap { isin -> [BuchungsDaten] in
                let liste: [Eintrag] = papiere[isin] ?? []
                let bewegt = liste.filter { $0.element.art.bewegtStuecke && $0.element.art != .bestand }
                // Der Auszug nennt den Bestand am Ende des Tages.
                let auszug = liste.filter { $0.element.art == .bestand }
                let nachUhrzeit = bewegt.allSatisfy { $0.element.mitUhrzeit }
                let sortiert = bewegt.sorted { a, b in
                    if nachUhrzeit, a.element.datum != b.element.datum { return a.element.datum < b.element.datum }
                    return (rang(a.element.art), a.offset) < (rang(b.element.art), b.offset)
                }
                return (sortiert + auszug + liste.filter { !$0.element.art.bewegtStuecke }).map { $0.element }
            }
        }
    }

    /// Kauf und Verkauf desselben Wertpapiers an einem Tag, an dem schon Bestand da war, ohne Uhrzeiten: Die Reihenfolge ändert das
    /// Ergebnis, die App muss fragen. Ohne früheren Bestand kann nur der Kauf zuerst gewesen sein.
    struct OffeneReihenfolge: Equatable, Identifiable {
        let isin: String
        let tag: Date
        var id: String { isin + String(tag.timeIntervalSince1970) }
    }

    static func offeneReihenfolgen(_ buchungen: [BuchungsDaten], calendar: Calendar = .app) -> [OffeneReihenfolge] {
        var ergebnis: [OffeneReihenfolge] = []
        for (isin, liste) in Dictionary(grouping: buchungen.filter { $0.art.bewegtStuecke && !$0.isin.isEmpty }, by: { $0.isin.uppercased() }) {
            for (tag, amTag) in Dictionary(grouping: liste, by: { calendar.startOfDay(for: $0.datum) }) {
                guard amTag.contains(where: { $0.art == .kauf }), amTag.contains(where: { $0.art == .verkauf }),
                      !amTag.filter({ $0.art != .bestand }).allSatisfy({ $0.mitUhrzeit }),
                      let vorher = position(aus: liste.filter { calendar.startOfDay(for: $0.datum) < tag }, isin: isin, name: "", art: .aktie),
                      vorher.stueck > 0.000_001 else { continue }
                ergebnis.append(OffeneReihenfolge(isin: isin, tag: tag))
            }
        }
        return ergebnis.sorted { ($0.tag, $0.isin) < ($1.tag, $1.isin) }
    }

    /// Bestand eines Wertpapiers allein aus seinen Buchungen, zeitlich nachgespielt. Die Reihenfolge des Erfassens spielt keine Rolle.
    static func position(aus buchungen: [BuchungsDaten], isin: String, name: String, art: PapierArt) -> PositionsDaten? {
        let schluessel = isin.uppercased()
        return zeitlich(buchungen.filter { $0.isin.uppercased() == schluessel && $0.art.bewegtStuecke })
            .reduce(nil as PositionsDaten?) { stand, buchung in nachBuchung(stand, buchung, name: name, art: art) }
    }

    /// Position nach einem Kauf oder Verkauf. `nil`, wenn nach einem Verkauf nichts mehr übrig ist.
    static func nachBuchung(_ position: PositionsDaten?, _ buchung: BuchungsDaten, name: String, art: PapierArt) -> PositionsDaten? {
        let kurs = buchung.kurs > 0 ? buchung.kurs : (buchung.stueck > 0 ? buchung.betrag / buchung.stueck : 0)
        switch buchung.art {
        case .kauf:
            var neu = position ?? PositionsDaten(isin: buchung.isin.uppercased(), name: name, art: art, stueck: 0, einstand: 0,
                                                 kurs: kurs, kursStand: buchung.datum)
            neu.stueck += buchung.stueck
            if neu.einstandBekannt { neu.einstand += buchung.betrag + buchung.gebuehren }
            if position == nil || buchung.datum >= neu.kursStand {
                neu.kurs = kurs
                neu.kursStand = buchung.datum
            }
            if neu.name.isEmpty { neu.name = name }
            return neu
        case .verkauf:
            guard var neu = position else { return nil }
            let anteil = neu.stueck > 0 ? min(1, buchung.stueck / neu.stueck) : 1
            neu.einstand = runde(neu.einstand * (1 - anteil))
            neu.stueck = max(0, neu.stueck - buchung.stueck)
            if buchung.datum >= neu.kursStand, kurs > 0 {
                neu.kurs = kurs
                neu.kursStand = buchung.datum
            }
            return neu.stueck > 0.000_001 ? neu : nil
        case .kapitalmassnahme:
            // `stueck` = Bestand nach der Maßnahme. Der Wert bleibt gleich, darum passt sich der Kurs je Stück an.
            guard buchung.stueck > 0.000_001 else { return nil }
            guard var neu = position else {
                return PositionsDaten(isin: buchung.isin.uppercased(), name: name, art: art, stueck: buchung.stueck,
                                      einstand: max(0, buchung.betrag), kurs: kurs, kursStand: buchung.datum)
            }
            if buchung.kurs > 0 {
                neu.kurs = buchung.kurs
                neu.kursStand = max(neu.kursStand, buchung.datum)
            } else if neu.stueck > 0 {
                neu.kurs = neu.stueck * neu.kurs / buchung.stueck
            }
            neu.stueck = buchung.stueck
            if neu.name.isEmpty { neu.name = name }
            return neu
        case .bestand:
            guard buchung.stueck > 0.000_001 else { return position }
            var neu = position ?? PositionsDaten(isin: buchung.isin.uppercased(), name: name, art: art, stueck: 0, einstand: 0,
                                                 kurs: buchung.kurs, kursStand: buchung.datum)
            // Ergeben die Käufe genau diese Stücke, bestätigt der Auszug sie nur. Sonst fehlen Belege, und der Kaufpreis ist unbekannt.
            if position == nil || abs(neu.stueck - buchung.stueck) > stueckGleich {
                neu.stueck = buchung.stueck
                neu.einstand = 0
                neu.einstandBekannt = false
            }
            if buchung.kurs > 0, buchung.datum >= neu.kursStand {
                neu.kurs = buchung.kurs
                neu.kursStand = buchung.datum
            }
            if neu.name.isEmpty { neu.name = name }
            return neu
        case .ausschuettung, .gebuehr, .steuer:
            return position
        }
    }

    // MARK: Export

    /// CSV mit Semikolon (öffnet sich in deutschem Excel und Numbers richtig).
    static func csv(positionen: [PositionsDaten], buchungen: [BuchungsDaten], namen: [String: String] = [:]) -> String {
        func zahl(_ wert: Double) -> String { String(format: "%.2f", wert).replacingOccurrences(of: ".", with: ",") }
        // Stückzahl und Kurs ungerundet: 0,5873 Anteile bleiben 0,5873.
        func genau(_ wert: Double) -> String {
            var t = String(format: "%.8f", wert)
            while t.hasSuffix("0") { t.removeLast() }
            if t.hasSuffix(".") { t.removeLast() }
            return t.replacingOccurrences(of: ".", with: ",")
        }
        func feld(_ text: String) -> String { "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        let datum = DateFormatter()
        datum.calendar = .app
        datum.locale = Locale(identifier: "en_US_POSIX")
        datum.dateFormat = "yyyy-MM-dd"
        var zeilen = ["Typ;Datum;ISIN;Name;Art;Stueck;Kurs;Betrag;Gebuehren;Steuern;Quellensteuer"]
        for p in positionen {
            zeilen.append(["Position", datum.string(from: p.kursStand), p.isin, feld(p.name), p.art.rawValue,
                           genau(p.stueck), genau(p.kurs), zahl(p.wert), "", "", ""].joined(separator: ";"))
        }
        for b in buchungen.sorted(by: { $0.datum < $1.datum }) {
            zeilen.append(["Buchung", datum.string(from: b.datum), b.isin, feld(namen[b.isin] ?? ""), b.art.rawValue,
                           genau(b.stueck), genau(b.kurs), zahl(b.betrag), zahl(b.gebuehren), zahl(b.steuern), zahl(b.quellensteuer)].joined(separator: ";"))
        }
        return zeilen.joined(separator: "\n") + "\n"
    }

    static func runde(_ wert: Double) -> Double {
        (wert * 100).rounded() / 100
    }
}
