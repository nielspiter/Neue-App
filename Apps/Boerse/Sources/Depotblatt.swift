import Foundation

/// Was auf dem obersten Blatt steht: Unterschied zum Kaufpreis, Zahl der Belege, Gruppen der Auswertung. Rein, ohne Ansicht.
enum Depotblatt {
    /// Depotwert minus Kaufpreis (Käufe samt Gebühren, nach Verkäufen anteilig), ohne Ausschüttungen. `nil`, sobald etwas davon
    /// nicht belegt ist: Dann steht auf dem Start keine Zahl statt einer falschen.
    static func unterschiedZumKaufpreis(positionen: [Position], buchungen: [Buchung]) -> Double? {
        guard !positionen.isEmpty else { return nil }
        let daten = buchungen.map(\.daten)
        guard Rechner.fehlendeKaeufe(daten).isEmpty, Rechner.offeneReihenfolgen(daten).isEmpty else { return nil }
        for position in positionen {
            let isin = position.isin.uppercased()
            let bewegt = buchungen.filter { $0.art.bewegtStuecke && $0.isin.uppercased() == isin }
            guard !position.einstandUnbekannt, position.einstand > 0, !bewegt.isEmpty, bewegt.allSatisfy({ $0.quelle == .dokument }),
                  abs(Rechner.bestandsEntstehung(daten, isin: isin).bestand - position.stueck) < 0.000_1 else { return nil }
        }
        // Käme jeder Kurs aus dem Kaufbeleg selbst, zeigte die Zeile nur die Gebühr als Verlust.
        guard positionen.contains(where: { kursJuengerAlsKauf($0, buchungen) }) else { return nil }
        return Rechner.runde(Rechner.gewinn(positionen.map(\.daten)))
    }

    private static func kursJuengerAlsKauf(_ position: Position, _ buchungen: [Buchung]) -> Bool {
        let kaeufe = buchungen.filter { $0.art == .kauf && $0.isin.uppercased() == position.isin.uppercased() }
        guard let letzter = kaeufe.map(\.datum).max() else { return false }
        return position.kursStand > letzter
    }

    /// Käufe, Verkäufe und Kapitalmaßnahmen der Papiere, die heute im Depot liegen, neueste zuerst.
    static func bewegungen(positionen: [Position], buchungen: [Buchung]) -> [Buchung] {
        let gehalten = Set(positionen.map { $0.isin.uppercased() })
        return buchungen.filter { $0.art.bewegtStuecke && gehalten.contains($0.isin.uppercased()) }.sorted { $0.datum > $1.datum }
    }

    /// Was laut Beleg vom Konto abging oder gutgeschrieben wurde.
    static func ausmachend(_ b: Buchung) -> Double {
        switch b.art {
        case .kauf: return Rechner.runde(b.betrag + b.gebuehren)
        case .verkauf: return Rechner.runde(b.betrag - b.gebuehren - b.steuern - b.quellensteuer)
        case .ausschuettung: return Rechner.runde(Rechner.netto(b.daten))
        case .gebuehr, .steuer, .kapitalmassnahme, .bestand: return b.betrag
        }
    }

    /// Was unter den Schritten eines Bestands stehen darf.
    struct Bestandsweg: Equatable {
        /// „= 85 Stück“ mit dem Marker-Weg von der Stückzahl oben.
        var summe = false
        /// Anschaffungswert neben der Summe; `nil`, wenn die Beträge darüber ihn nicht ergeben.
        var betrag: Double?
    }

    /// Regel für den Weg: Er steht nur, wenn mindestens zwei Schritte da sind, alle sichtbar, und ihre Stückzahlen genau den Bestand ergeben.
    /// Der Anschaffungswert steht daneben, wenn die Käufe ihn ergeben, nach Verkäufen anteilig gekürzt wie im Rechenkern. Nach einer
    /// Kapitalmaßnahme bleibt er in seiner eigenen Zeile. `schritte`: neuester zuerst, wie auf der Seite. Ist die Liste gekürzt oder fehlt ein Beleg, gibt es weder Summe noch Weg.
    static func bestandsweg(_ schritte: [Rechner.BestandsSchritt], sichtbar: Int, stueck: Double, einstand: Double) -> Bestandsweg {
        guard schritte.count > 1, sichtbar == schritte.count, abs(schritte.reduce(0) { $0 + $1.aenderung } - stueck) < 0.000_1 else { return Bestandsweg() }
        var bezahlt = 0.0, bestand = 0.0
        for schritt in schritte.reversed() {
            if schritt.aenderung < 0, bestand > 0 { bezahlt *= max(0, 1 + schritt.aenderung / bestand) } else { bezahlt += schritt.betrag }
            bestand = schritt.bestand
        }
        let passt = schritte.allSatisfy { $0.art == .kauf || $0.art == .verkauf } && abs(bezahlt - einstand) < 0.005 * Double(schritte.count + 1)
        return Bestandsweg(summe: true, betrag: passt ? einstand : nil)
    }

    /// „Nächsten Beleg erfassen“ steht auf dem Depot, bis drei Belege oder Eingaben da sind.
    static func zeigtNaechsten(bewegungen: Int, beispiel: Bool) -> Bool { !beispiel && bewegungen < 3 }

    /// Was unter dem Namen der eben geänderten Position steht. „5 Stück“ entfällt, wenn daneben schon „5 × 126,10 €“ steht.
    static func bestandsZeile(_ rechnung: String?, stueck: Double, betrag: String) -> String? {
        rechnung == Stueckzahl.text(stueck) && betrag.hasPrefix(stueck.eingabe + " × ") ? nil : rechnung
    }

    /// „37 € im Jahr“: die laufenden Kosten des Depots, dieselbe Zahl wie in der Auswertung, auf ganze Euro; unter 10 € mit Cent. `nil`, solange zu
    /// einem Fonds die Kosten fehlen (die Summe wäre zu klein) oder nichts eingetragen ist, was kostet: „0 €“ klänge wie eine Zusage.
    static func kostenImJahr(_ positionen: [PositionsDaten], buchungen: [BuchungsDaten], depotgebuehr: Double, stichtag: Date) -> String? {
        guard !positionen.isEmpty, Rechner.terFehlt(positionen).fehlt == 0 else { return nil }
        let laufend = Rechner.kostenImJahr(positionen: positionen, buchungen: buchungen, depotgebuehr: depotgebuehr, stichtag: stichtag).laufend
        guard laufend >= 0.005 else { return nil }
        return T("depot.costs.year", laufend >= 9.995 ? laufend.geldGanz : laufend.geld)
    }

    /// Rang jeder Gruppe der Auswertung nach ihrer größten Position im Depot: Dasselbe Papier hat auf allen Seiten dieselbe Farbe.
    static func raenge(_ positionen: [PositionsDaten], gruppe: (PositionsDaten) -> String) -> [String: Int] {
        var raenge: [String: Int] = [:]
        let sortiert = positionen.sorted { $0.wert == $1.wert ? $0.name < $1.name : $0.wert > $1.wert }
        for (rang, p) in sortiert.enumerated() where raenge[gruppe(p)] == nil { raenge[gruppe(p)] = rang }
        return raenge
    }

    /// Kurze Namen je ISIN. Zwei Anteilsklassen desselben Fonds behalten ihren Zusatz, sonst stünde derselbe Name zweimal da.
    static func namen(_ positionen: [Position], _ buchungen: [Buchung] = []) -> [String: String] {
        var voll: [String: String] = [:]
        for b in buchungen where !b.name.isEmpty { voll[b.isin.uppercased()] = b.name }
        for p in positionen where !p.name.isEmpty { voll[p.isin.uppercased()] = p.name }
        let oft = Dictionary(grouping: voll.values) { Kurzname.teile($0).name }
        return voll.mapValues { name in
            let teile = Kurzname.teile(name)
            guard (oft[teile.name]?.count ?? 0) > 1 else { return teile.name }
            return teile.klasse.map { teile.name + " (" + $0 + ")" } ?? name
        }
    }
}

extension Rechner {
    /// Reiter „Land“: Art und Land zusammen, damit sich die Gruppen nie überschneiden.
    enum Landgruppe: Hashable {
        case fonds(String), aktien(String), anleihen(String), offen

        var titel: String {
            switch self {
            case .fonds(LandName.welt): return T("analysis.group.world")
            case let .fonds(land): return T("analysis.group.funds", LandName.titel(land))
            case let .aktien(land): return T("analysis.group.stocks", LandName.titel(land))
            case let .anleihen(land): return T("analysis.group.bonds", LandName.titel(land))
            case .offen: return T("analysis.hundred.open")
            }
        }

        static func von(_ p: PositionsDaten) -> Landgruppe {
            let land = (p.land ?? "").trimmingCharacters(in: .whitespaces)
            guard !land.isEmpty else { return .offen }
            switch p.art {
            case .etf, .fonds: return .fonds(land)
            case .aktie: return .aktien(land)
            case .anleihe: return .anleihen(land)
            }
        }
    }

    /// Anteile je Landgruppe, größte zuerst; der Name ist fertig beschriftet, leer heißt „ohne Angabe“.
    static func landgruppen(_ positionen: [PositionsDaten]) -> [Anteil] {
        let gesamt = depotwert(positionen)
        guard gesamt > 0 else { return [] }
        return Dictionary(grouping: positionen, by: Landgruppe.von)
            .map { gruppe, liste in
                let wert = depotwert(liste)
                return Anteil(name: gruppe == .offen ? "" : gruppe.titel, wert: wert, prozent: wert * 100 / gesamt)
            }
            .sorted { $0.wert == $1.wert ? $0.name < $1.name : $0.wert > $1.wert }
    }
}
