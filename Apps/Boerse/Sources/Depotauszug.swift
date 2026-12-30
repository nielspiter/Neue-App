import Foundation
import SwiftData

/// Was ein Depotauszug über den Bestand sagt: je Wertpapier Stück und Kurs an einem Tag. Einen Kaufpreis nennt er nicht verlässlich, darum
/// wird daraus nie ein Kauf.
struct Depotauszug: Equatable {
    struct Zeile: Equatable {
        var isin: String
        var name: String
        /// `nil`: nicht sicher zu lesen. Die Prüfung lässt das Feld dann leer.
        var stueck: Double?
        /// Kurs je Stück in der Währung des Depots; `nil`, wenn er fehlt, in fremder Währung dasteht oder mehrere passen.
        var kurs: Double?
        /// Die gedruckten Zeilen dazu, gekürzt wie bei jedem Beleg (nie Name, Adresse oder IBAN des Kunden).
        var beleg: String = ""

        var vollstaendig: Bool { stueck != nil && kurs != nil }
    }

    /// `nil`, wenn kein Tag oder mehrere dastehen: Dann wählt ihn der Nutzer.
    var tag: Date?
    var zeilen: [Zeile]
}

extension DokumentLeser {
    private static let auszugTitel = "(?:^|\\n)[^\\n]{0,40}(?:depotauszug|depotübersicht|depotaufstellung|depotbestand|bestandsübersicht|vermögensübersicht|vermögensaufstellung|wertpapierbestand)"
    /// Auch hier stehen viele Kennungen, aber Erträge oder Umsätze statt eines Bestands.
    private static let keinBestand = "steuerbescheinigung|erträgnisaufstellung|ertragsaufstellung|umsatzübersicht|umsatzliste|kostenausweis"

    /// Der ganze Auszug, auch über mehrere Seiten. Liegt eine vollständige Abrechnung dabei, bleibt es beim einzelnen Lesen.
    static func auszug(in dokument: GelesenesDokument) -> Depotauszug? {
        guard !dokument.seitentexte.contains(where: { parse(text: $0).istGanzerBeleg }) else { return nil }
        return auszug(dokument.text)
    }

    /// `nil`, wenn es kein Auszug ist oder sich keine einzige Zeile beweist: Stück × Kurs muss den gedruckten Wert ergeben.
    static func auszug(_ text: String, heim: String = Steuerland.aktuell.waehrung, heute: Date = Date()) -> Depotauszug? {
        let ganz = text.lowercased()
        guard istAuszug(text), !treffer(auszugTitel, in: ganz).isEmpty, treffer(keinBestand, in: ganz).isEmpty else { return nil }
        let roh = rohZeilen(text), zeilen = einheitlich(zeilen: roh)
        var stellen: [(isin: String, zeile: Int)] = []
        var mehrfach: Set<String> = []
        for (nummer, zeile) in zeilen.enumerated() {
            let hier = Set(gueltigeKennungen(zeile))
            // Zwei Papiere in einer Zeile: Welche Zahl zu welchem gehört, ist nicht zu sagen.
            guard hier.count < 2 else { return nil }
            guard let isin = hier.first else { continue }
            if stellen.contains(where: { $0.isin == isin }) { mehrfach.insert(isin) }
            stellen.append((isin, nummer))
        }
        // Die Zahlen stehen neben, unter oder über der Kennung, auf einem Auszug immer gleich. Es gilt die Lage, in der sich die meisten beweisen.
        let ende = zeilen.count
        let neben = stellen.map { $0.zeile..<($0.zeile + 1) }
        let unter = stellen.indices.map { stellen[$0].zeile..<($0 + 1 < stellen.count ? stellen[$0 + 1].zeile : ende) }
        let ueber = stellen.indices.map { ($0 > 0 ? stellen[$0 - 1].zeile + 1 : 0)..<(stellen[$0].zeile + 1) }
        let lagen = [neben, unter, ueber].map { bereiche in bereiche.map { bestandswerte(Array(zeilen[$0]), heim: heim, ganz: ganz) } }
        let belegt = lagen.map { $0.filter { $0.stueck != nil && $0.kurs != nil }.count }
        guard let beste = belegt.max(), beste > 0, let lage = belegt.firstIndex(of: beste) else { return nil }
        // Unter und über der Kennung gleich gut, aber mit anderen Zahlen: nichts davon ist sicher.
        if lage == 1, belegt[2] == beste, lagen[1] != lagen[2] { return nil }
        let bereiche = [neben, unter, ueber][lage]
        var liste: [Depotauszug.Zeile] = []
        for (i, stelle) in stellen.enumerated() where !liste.contains(where: { $0.isin == stelle.isin }) {
            // Dasselbe Papier zweimal (zwei Lagerstellen): Die Summe kennt nur der Nutzer.
            let werte = mehrfach.contains(stelle.isin) ? Bestandswerte() : lagen[lage][i]
            let davor = i > 0 ? stellen[i - 1].zeile + 1 : 0, danach = i + 1 < stellen.count ? stellen[i + 1].zeile : ende
            let umfeld = Array(roh[max(davor, stelle.zeile - 1)..<min(danach, stelle.zeile + 2)])
            let titel = name(zeilen: umfeld, isin: stelle.isin).map { nurName($0.text, stueck: werte.stueck) } ?? ""
            liste.append(.init(isin: stelle.isin, name: titel.isEmpty ? stelle.isin : titel, stueck: werte.stueck, kurs: werte.kurs,
                               beleg: kuerze(gespeichert: roh[bereiche[i]].joined(separator: "\n"), isin: stelle.isin)))
        }
        return Depotauszug(tag: auszugTag(zeilen, heute: heute), zeilen: liste)
    }

    private struct Bestandswerte: Equatable {
        var stueck: Double?
        var kurs: Double?
    }

    /// Stück und Kurs eines Papiers. Bewiesen ist beides nur, wenn genau ein Paar einen dritten gedruckten Betrag ergibt.
    private static func bestandswerte(_ block: [String], heim: String, ganz: String) -> Bestandswerte {
        let menge = "(\\d{1,3}(?:\\.\\d{3})+(?:,\\d+)?|\\d+(?:[.,]\\d+)?)"
        // „Kurs je Stück 110,20“ nennt keine Stückzahl.
        let klein = block.map { ersetze("\\b(?:je|pro|per)\\s+(?:stück|stk\\.?|anteil)", in: ersetze(isinMuster, in: $0, mit: " ").lowercased(), mit: " ") }
        func mengen(_ muster: String) -> Set<Double> {
            var funde: Set<Double> = []
            for zeile in klein {
                for t in treffer(muster, in: zeile) { if let z = gruppe(t, 1, in: zeile).flatMap(zahl), z > 0 { funde.insert(z) } }
            }
            return funde
        }
        // „85 Stk. 110,20 EUR“: Die Zahl vor dem Wort gilt. Nur wenn es keine gibt, die dahinter: „Stück 85“.
        var genannt = mengen("(?<![\\d.,])" + menge + "\\s*(?:stücke?|stk\\.?|anteile?)(?=\\s|$)")
        if genannt.isEmpty { genannt = mengen("(?:^|\\s)(?:stücke?|stk\\.?|anteile?|anzahl)\\s*:?\\s*" + menge + "(?![\\d.,]*\\d)") }
        let fest = genannt.count == 1 ? genannt.first : nil
        // Ohne das Wort an der Zahl muss wenigstens der Spaltenkopf sagen, dass vorn die Stückzahl steht.
        let kopf = !treffer("stück|\\bstk\\b|\\banteile\\b|\\banzahl\\b", in: ganz).isEmpty
        guard genannt.count < 2, fest != nil || kopf else { return Bestandswerte() }
        let z = block.flatMap { zahlen(in: $0) }
        guard z.count <= 40 else { return Bestandswerte(stueck: fest) }
        var paare: [(stueck: Double, kurs: Double)] = []
        for i in z.indices where z[i] > 0 && (fest == nil || z[i] == fest) {
            for j in z.indices where j != i && z[j] > 0 && (fest != nil || (i < j && z[j] != 1)) {
                let produkt = z[i] * z[j], spiel = min(0.011 + 0.005 * z[i], 0.011 + 0.002 * produkt)
                guard z.indices.contains(where: { $0 != i && $0 != j && abs(z[$0] - produkt) <= spiel }) else { continue }
                if !paare.contains(where: { $0.stueck == z[i] && $0.kurs == z[j] }) { paare.append((z[i], z[j])) }
            }
        }
        guard let erstes = paare.first else { return Bestandswerte(stueck: fest) }
        guard paare.count == 1 else { return Bestandswerte(stueck: paare.allSatisfy { $0.stueck == erstes.stueck } ? erstes.stueck : nil) }
        return Bestandswerte(stueck: erstes.stueck, kurs: nenntFremdeWaehrung(block, heim: heim) ? nil : erstes.kurs)
    }

    /// Steht eine fremde Währung direkt an einer Zahl, ist der Kurs vielleicht keiner in Euro.
    private static func nenntFremdeWaehrung(_ block: [String], heim: String) -> Bool {
        let code = "(?:EUR|USD|CHF|GBP|DKK|SEK|NOK|JPY|CAD|AUD|HKD|SGD|PLN|CZK|HUF|ZAR|[$€£])"
        return block.contains { zeile in
            treffer("\\d\\s?" + code + "(?![A-Za-z])|(?<![A-Za-z])" + code + "\\s?\\d", in: zeile)
                .contains { t in gruppe(t, 0, in: zeile).map { waehrungen(in: ersetze("\\d", in: $0, mit: " ")).contains { $0 != heim } } ?? false }
        }
    }

    /// „85 Stk. VANGUARD FTSE ALL-WORLD 110,20 EUR 9.367,00 EUR“: Stückzahl davor und Beträge dahinter gehören nicht zum Namen.
    private static func nurName(_ text: String, stueck: Double?) -> String {
        var name = ersetze("(?i)^\\s*\\d[\\d.,]*\\s*(?:stücke?|stk\\.?|anteile?)\\s+", in: text, mit: "")
        // „85,000 VANGUARD …“ ohne das Wort Stück: nur, wenn vorn wirklich die Stückzahl steht („3 Banken …“ bleibt ganz).
        if let t = treffer("^(\\d[\\d.,]*)\\s+(?=\\S)", in: name).first, let stueck, gruppe(t, 1, in: name).flatMap(zahl) == stueck {
            name = ersetze("^\\d[\\d.,]*\\s+", in: name, mit: "")
        }
        return ersetze("(?:\\s+(?:\\d{1,3}(?:\\.\\d{3})*,\\d+|EUR|USD|CHF|GBP|€|%))+\\s*$", in: name, mit: "").trimmingCharacters(in: .whitespaces)
    }

    /// „Depotauszug per 30.11.2026“, „Stand: 30. November 2026“. Der Tag im Titel oder hinter „Stand“ gilt vor jedem anderen.
    private static func auszugTag(_ zeilen: [String], heute: Date) -> Date? {
        let monate = ["januar", "februar", "märz", "april", "mai", "juni", "juli", "august", "september", "oktober", "november", "dezember"]
        func tage(_ liste: [String]) -> Set<Date> {
            var funde: Set<Date> = []
            for zeile in liste {
                let muster = "(?<!\\d)(\\d{1,2})\\.\\s*(?:(\\d{1,2})\\.|(" + monate.joined(separator: "|") + ")\\s)\\s*(20\\d{2})(?!\\d)"
                for t in treffer(muster, in: zeile) {
                    guard let tag = gruppe(t, 1, in: zeile).flatMap({ Int($0) }), let jahr = gruppe(t, 4, in: zeile).flatMap({ Int($0) }),
                          let monat = gruppe(t, 2, in: zeile).flatMap({ Int($0) }) ?? gruppe(t, 3, in: zeile).flatMap({ monate.firstIndex(of: $0) }).map({ $0 + 1 }),
                          (1...12).contains(monat), (1...31).contains(tag),
                          let datum = kalender.date(from: DateComponents(year: jahr, month: monat, day: tag, hour: 12)),
                          kalender.component(.day, from: datum) == tag, kalender.startOfDay(for: datum) <= heute else { continue }
                    funde.insert(datum)
                }
            }
            return funde
        }
        let klein = zeilen.map { $0.lowercased() }
        let titel = tage(klein.filter { !treffer("auszug|übersicht|aufstellung|bestand|\\bstand\\b|stichtag", in: $0).isEmpty })
        if !titel.isEmpty { return titel.count == 1 ? titel.first : nil }
        let alle = tage(klein)
        return alle.count == 1 ? alle.first : nil
    }
}

/// Eine geprüfte Zeile, die übernommen wird.
struct Auszugsposten: Equatable {
    var isin: String
    var name: String
    var art: PapierArt
    var stueck: Double
    var kurs: Double
    var beleg: String = ""
}

extension Verbuchung {
    /// Was das Depot über ein Papier des Auszugs schon weiß.
    enum Auszugslage: Equatable {
        /// Noch nichts erfasst, oder alles Erfasste war vor diesem Tag schon verkauft: Der Auszug ändert an keinem Ergebnis etwas.
        case neu
        /// Die Belege ergeben an diesem Tag dieselbe Stückzahl: Übernommen wird nur der Kurs, der Kaufpreis bleibt bekannt.
        case gleich
        /// Die Belege ergeben eine andere Stückzahl.
        case anders(Double)
        /// Ein Auszug von diesem Tag ist schon da.
        case erfasst
    }

    nonisolated static func lage(isin: String, stueck: Double, tag: Date, buchungen: [BuchungsDaten], calendar: Calendar = .app) -> Auszugslage {
        let eigene = buchungen.filter { $0.isin.uppercased() == isin.uppercased() && $0.art.bewegtStuecke }
        if eigene.contains(where: { $0.art == .bestand && calendar.isDate($0.datum, inSameDayAs: tag) }) { return .erfasst }
        let grenze = calendar.startOfDay(for: tag)
        let bisDahin = eigene.filter { calendar.startOfDay(for: $0.datum) <= grenze }
        let bestand = Rechner.position(aus: bisDahin, isin: isin, name: "", art: .aktie)?.stueck ?? 0
        // Ob das Papier heute verkauft ist, zählt nicht: Ein abweichender Bestand vor dem Verkauf nähme dessen Ergebnis aus Gewinn und Freibetrag.
        if bestand <= Rechner.stueckGleich, eigene.allSatisfy({ calendar.startOfDay(for: $0.datum) < grenze }) { return .neu }
        return abs(bestand - stueck) <= Rechner.stueckGleich ? .gleich : .anders(bestand)
    }

    /// Geprüfte Zeilen als Bestand speichern: nie als Kauf, der Kaufpreis bleibt unbekannt.
    /// Ganz oder gar nicht: `false` heißt, dass keine Zeile gespeichert ist.
    @discardableResult
    static func uebernimm(_ posten: [Auszugsposten], tag: Date, in context: ModelContext, sichern: ((ModelContext) throws -> Void)? = nil) -> Bool {
        DemoDaten.nimmWeg(aus: context)
        for p in posten {
            trageEin(BuchungsDaten(datum: tag, art: .bestand, isin: p.isin, stueck: p.stueck, kurs: p.kurs), name: p.name, papierArt: p.art,
                     quelle: .dokument, belegZeilen: p.beleg, in: context)
        }
        return context.sichere(meldet: false, mit: sichern)
    }
}
