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
    /// Zeile eines Depotauszugs: `stueck` ist der Bestand an diesem Tag. Kein Kauf, der Kaufpreis ist unbekannt (`betrag` bleibt 0).
    case bestand

    var id: String { rawValue }

    /// Was sich von Hand wählen lässt; einen Bestand trägt nur der Auszug ein.
    static var waehlbar: [BuchungsArt] { allCases.filter { $0 != .bestand } }

    var titel: String {
        switch self {
        case .kauf: return T("booking.buy")
        case .verkauf: return T("booking.sell")
        case .ausschuettung: return T("booking.payout")
        case .gebuehr: return T("booking.fee")
        case .steuer: return T("booking.tax")
        case .kapitalmassnahme: return T("booking.corporate")
        case .bestand: return T("booking.statement")
        }
    }

    /// Ändert die Buchung die Stückzahl einer Position?
    var bewegtStuecke: Bool { self == .kauf || self == .verkauf || nenntBestand }

    /// `stueck` ist der Bestand danach, keine Menge, die dazukommt.
    var nenntBestand: Bool { self == .kapitalmassnahme || self == .bestand }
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
    /// Kurs vom Nutzer nachgetragen: bleibt beim Neurechnen erhalten, solange kein neuerer Beleg kommt.
    var kursVonHand: Bool = false
    /// Teil des Beispieldepots (gekennzeichnet, mit einem Tipp entfernbar).
    var beispiel: Bool = false
    /// Der Bestand stammt aus einem Depotauszug, die Käufe dazu fehlen. `einstand` ist dann 0 und zählt nirgends mit.
    var einstandUnbekannt: Bool = false
    /// Welche Angaben die App nur vorgeschlagen hat (Kennungen aus `Rechner.Merkmal`, mit Komma). Wer eine ändert, macht sie zu seiner.
    var vorschlaege: String = ""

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
                       ter: laufendeKostenProzent, land: land, branche: branche, anbieter: anbieter, einstandBekannt: !einstandUnbekannt)
    }

    func istVorschlag(_ merkmal: Rechner.Merkmal) -> Bool { vorschlaege.components(separatedBy: ",").contains(merkmal.rawValue) }

    /// Der Nutzer hat die Angabe selbst gesetzt.
    func bestaetige(_ merkmal: Rechner.Merkmal) {
        guard istVorschlag(merkmal) else { return }
        vorschlaege = vorschlaege.components(separatedBy: ",").filter { $0 != merkmal.rawValue }.joined(separator: ",")
    }

    /// Werte aus dem Rechner übernehmen (nach einer Buchung).
    func uebernehme(_ daten: PositionsDaten) {
        name = daten.name
        artRaw = daten.art.rawValue
        stueck = daten.stueck
        einstand = daten.einstand
        einstandUnbekannt = !daten.einstandBekannt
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
    var quellensteuer: Double = 0
    var beispiel: Bool = false
    /// Uhrzeit ausdrücklich gesetzt.
    var mitUhrzeit: Bool = false
    /// Die Zeilen des Belegs, aus denen die Zahlen stammen (nur diese, nie Name, Adresse oder IBAN). Leer bei Handeingabe.
    var belegZeilen: String = ""
    /// Angaben zum Wertpapier (`PapierAngaben`), solange es keinen Bestand dazu gibt; sonst leer.
    var angaben: String = ""

    init(datum: Date, art: BuchungsArt, isin: String, name: String, stueck: Double = 0, kurs: Double = 0, betrag: Double = 0,
         gebuehren: Double = 0, steuern: Double = 0, quellensteuer: Double = 0, quelle: Erfassung = .hand) {
        self.datum = datum
        self.artRaw = art.rawValue
        self.isin = isin
        self.name = name
        self.stueck = stueck
        self.kurs = kurs
        self.betrag = betrag
        self.gebuehren = gebuehren
        self.steuern = steuern
        self.quellensteuer = quellensteuer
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
        BuchungsDaten(datum: datum, art: art, isin: isin, stueck: stueck, kurs: kurs, betrag: betrag, gebuehren: gebuehren, steuern: steuern,
                      quellensteuer: quellensteuer, mitUhrzeit: mitUhrzeit, kennung: modelContext == nil ? nil : persistentModelID)
    }

    /// Alle Werte aus einer korrigierten Buchung übernehmen (die Quelle bleibt).
    func uebernehme(_ neu: BuchungsDaten, name neuerName: String) {
        datum = neu.datum
        art = neu.art
        isin = neu.isin.uppercased()
        name = neuerName
        stueck = neu.stueck
        kurs = neu.kurs
        betrag = neu.betrag
        gebuehren = neu.gebuehren
        steuern = neu.steuern
        quellensteuer = neu.quellensteuer
        mitUhrzeit = neu.mitUhrzeit
    }
}

/// Speichert, ändert und löscht Buchungen. Der Bestand wird danach immer neu aus allen Buchungen gerechnet,
/// darum ist die Reihenfolge des Erfassens egal und Löschen wirkt wirklich.
@MainActor
enum Verbuchung {
    private static func alle(_ context: ModelContext) -> [Buchung] { ((try? context.fetch(FetchDescriptor<Buchung>())) ?? []).filter { !$0.isDeleted } }
    private static func positionen(_ context: ModelContext) -> [Position] {
        ((try? context.fetch(FetchDescriptor<Position>())) ?? []).filter { !$0.isDeleted }
    }

    /// Gibt `false` zurück, wenn ohne Plus eine elfte Position entstehen würde oder das Sichern misslang. Dann ist nichts gespeichert; der Aufrufer
    /// sagt es. `sichern`: nur für Tests.
    @discardableResult
    static func speichere(_ buchung: BuchungsDaten, name: String, papierArt: PapierArt, quelle: Erfassung,
                          belegZeilen: String = "", darfNeuePosition: Bool, in context: ModelContext,
                          sichern: ((ModelContext) throws -> Void)? = nil) -> Bool {
        let isin = buchung.isin.uppercased()
        let vorhanden = positionen(context).contains { !$0.beispiel && $0.isin.uppercased() == isin && !isin.isEmpty }
        if !vorhanden, buchung.art == .kauf || buchung.art.nenntBestand, !darfNeuePosition { return false }
        // Mit dem ersten eigenen Beleg verschwindet das Beispieldepot.
        DemoDaten.nimmWeg(aus: context)
        trageEin(buchung, name: name, papierArt: papierArt, quelle: quelle, belegZeilen: belegZeilen, in: context)
        return context.sichere(meldet: false, mit: sichern)
    }

    /// Noch nicht gesichert: Das tut der Aufrufer, damit mehrere Zeilen eines Auszugs ganz oder gar nicht dazukommen.
    static func trageEin(_ buchung: BuchungsDaten, name: String, papierArt: PapierArt, quelle: Erfassung, belegZeilen: String, in context: ModelContext) {
        let isin = buchung.isin.uppercased()
        let gebucht = Buchung(datum: buchung.datum, art: buchung.art, isin: isin, name: name, stueck: buchung.stueck, kurs: buchung.kurs,
                              betrag: buchung.betrag, gebuehren: buchung.gebuehren, steuern: buchung.steuern,
                              quellensteuer: buchung.quellensteuer, quelle: quelle)
        gebucht.mitUhrzeit = buchung.mitUhrzeit
        gebucht.belegZeilen = belegZeilen
        context.insert(gebucht)
        if buchung.art.bewegtStuecke { rechneNeu(isin, papierArt: papierArt, in: context) }
    }

    static let gekuerztKey = "depot.belegzeilen.gekuerzt"

    /// Frühere Fassungen behielten ganze Zeilen, bei manchen Banken steht darin der Name („… Auftraggeber Max Mustermann“). Einmal beim Start:
    /// Von jeder gespeicherten Zeile bleiben Beschriftung, Zahl, Währung und Tag. Sonst ändert sich nichts.
    static func kuerzeBelegzeilen(in context: ModelContext, defaults: UserDefaults = .standard) {
        guard !defaults.bool(forKey: gekuerztKey) else { return }
        do {
            for buchung in try context.fetch(FetchDescriptor<Buchung>()) where !buchung.belegZeilen.isEmpty {
                let kurz = DokumentLeser.kuerze(gespeichert: buchung.belegZeilen, isin: buchung.isin.uppercased())
                if kurz != buchung.belegZeilen { buchung.belegZeilen = kurz }
            }
            try context.save()
            defaults.set(true, forKey: gekuerztKey)
        } catch {
            // Nicht gespeichert: beim nächsten Start noch einmal.
        }
    }

    /// Ist genau dieser Beleg schon erfasst (gleiches Papier, gleiche Art, gleicher Tag, gleiche Stückzahl und gleicher Betrag)?
    static func istDublette(_ neu: BuchungsDaten, in context: ModelContext, calendar: Calendar = .app) -> Bool {
        alle(context).contains { alt in
            !alt.beispiel && alt.isin.uppercased() == neu.isin.uppercased() && alt.art == neu.art
                && calendar.isDate(alt.datum, inSameDayAs: neu.datum)
                && abs(alt.stueck - neu.stueck) < 0.000_01 && abs(alt.betrag - neu.betrag) < 0.005
        }
    }

    /// Gespeicherte Buchung korrigieren und beide betroffenen Bestände neu rechnen. `false`: nicht gesichert, alles steht wie davor.
    @discardableResult
    static func aendere(_ buchung: Buchung, auf neu: BuchungsDaten, name: String, papierArt: PapierArt, in context: ModelContext,
                        meldet: Bool = true, sichern: ((ModelContext) throws -> Void)? = nil) -> Bool {
        let alt = buchung.isin
        let altName = buchung.name
        buchung.uebernehme(neu, name: name)
        // Falsch gelesener Name oder falsche Art: Die Korrektur gilt für das ganze Wertpapier, nicht nur für diese Buchung.
        if alt.uppercased() == buchung.isin, let position = positionen(context).first(where: { $0.isin.uppercased() == buchung.isin }) {
            let sauber = name.trimmingCharacters(in: .whitespaces)
            if !sauber.isEmpty, sauber != altName || position.name.isEmpty { nenne(position, sauber, in: context) }
            position.art = papierArt
        }
        rechneNeu(alt, papierArt: papierArt, in: context)
        if alt.uppercased() != buchung.isin { rechneNeu(buchung.isin, papierArt: papierArt, in: context) }
        return context.sichere(meldet: meldet, mit: sichern)
    }

    /// Antwort auf „Was war zuerst?“: Käufe und Verkäufe dieses Tages bekommen eine Uhrzeit in der genannten Reihenfolge.
    static func ordne(_ offen: Rechner.OffeneReihenfolge, verkaufZuerst: Bool, in context: ModelContext, calendar: Calendar = .app) {
        for b in alle(context) where b.isin.uppercased() == offen.isin && b.art.bewegtStuecke && b.art != .bestand && calendar.isDate(b.datum, inSameDayAs: offen.tag) {
            let stunde = b.art == .kapitalmassnahme ? 12 : (b.art == .verkauf) == verkaufZuerst ? 9 : 15
            b.datum = calendar.date(bySettingHour: stunde, minute: 0, second: 0, of: offen.tag) ?? b.datum
            b.mitUhrzeit = true
        }
        rechneNeu(offen.isin, papierArt: nil, in: context)
        context.sichere()
    }

    static func benenne(_ position: Position, _ name: String, in context: ModelContext) {
        nenne(position, name, in: context)
        context.sichere()
    }

    /// Neuer Name für das Wertpapier und alle seine Buchungen. Sichern muss der Aufrufer.
    static func nenne(_ position: Position, _ name: String, in context: ModelContext) {
        let sauber = name.trimmingCharacters(in: .whitespaces)
        guard !sauber.isEmpty else { return }
        position.name = sauber
        for buchung in alle(context) where buchung.isin.uppercased() == position.isin.uppercased() { buchung.name = sauber }
    }

    /// Löschen und neu rechnen in einem Zug: Misslingt das Sichern, steht beides wieder wie davor. Zurück kommt, was „Rückgängig“ braucht.
    @discardableResult
    static func loesche(_ buchungen: [Buchung], in context: ModelContext, sichern: ((ModelContext) throws -> Void)? = nil) -> [BuchungsKopie] {
        // Doppelt getippt: Was schon gelöscht ist, lässt sich nicht mehr lesen.
        let buchungen = buchungen.filter { !$0.isDeleted && $0.modelContext != nil }
        guard !buchungen.isEmpty else { return [] }
        let kopien = Self.kopien(buchungen, in: context)
        let weg = Set(buchungen.map(\.persistentModelID)), kennungen = Set(buchungen.map(\.isin))
        buchungen.forEach { context.delete($0) }
        for isin in kennungen { rechneNeu(isin, papierArt: nil, ohne: weg, in: context) }
        return context.sichere(mit: sichern) ? kopien : []
    }

    /// Mit den Angaben des Nutzers zum Wertpapier, falls der Bestand gleich mit verschwindet.
    private static func kopien(_ buchungen: [Buchung], in context: ModelContext) -> [BuchungsKopie] {
        var angaben: [String: String] = [:]
        for p in positionen(context) { angaben[p.isin.uppercased()] = PapierAngaben(p).text }
        return buchungen.map { BuchungsKopie($0, angaben: angaben[$0.isin.uppercased()]) }
    }

    /// „Rückgängig“: Die Buchungen stehen wieder da wie vor dem Löschen, der Bestand wird neu gerechnet.
    static func stelleWiederHer(_ kopien: [BuchungsKopie], in context: ModelContext) -> Bool {
        kopien.forEach { context.insert($0.neu()) }
        for isin in Set(kopien.map { $0.daten.isin.uppercased() }) { rechneNeu(isin, papierArt: nil, in: context) }
        return context.sichere()
    }

    /// Gibt es zu dieser Buchung noch einen Bestand? Sonst lässt sie sich nur am Beleg selbst korrigieren.
    static func hatBestand(_ isin: String, in context: ModelContext) -> Bool {
        positionen(context).contains { $0.isin.uppercased() == isin.uppercased() }
    }

    /// Art des Wertpapiers, auch wenn es nicht mehr im Depot liegt: gemerkt, sonst aus Name und Kennung.
    static func papierArt(zu buchung: Buchung, in context: ModelContext) -> PapierArt {
        positionen(context).first { $0.isin.uppercased() == buchung.isin.uppercased() }?.art
            ?? PapierAngaben(text: buchung.angaben).flatMap { PapierArt(rawValue: $0.art) } ?? vermutet(isin: buchung.isin, name: buchung.name)
    }

    private static func vermutet(isin: String, name: String) -> PapierArt {
        var e = ErkannteAbrechnung()
        e.isin = isin
        e.name = name
        return e.papierArt
    }

    /// Bliebe nach dem Löschen dieser Buchungen noch ein Bestand übrig?
    /// `dafuer`: korrigierte Fassung, die an ihre Stelle tritt.
    static func bleibtBestand(_ isin: String, ohne buchungen: [Buchung], dafuer: BuchungsDaten? = nil, in context: ModelContext) -> Bool {
        let weg = Set(buchungen.map(\.persistentModelID))
        let rest = alle(context).filter { !weg.contains($0.persistentModelID) }.map(\.daten) + (dafuer.map { [$0] } ?? [])
        return Rechner.position(aus: rest, isin: isin, name: "", art: .aktie) != nil
    }

    /// Position mit allen ihren Buchungen löschen.
    @discardableResult
    static func loesche(_ position: Position, in context: ModelContext) -> [BuchungsKopie] {
        let isin = position.isin.uppercased()
        let eigene = alle(context).filter { $0.isin.uppercased() == isin }, kopien = Self.kopien(eigene, in: context)
        eigene.forEach { context.delete($0) }
        context.delete(position)
        return context.sichere() ? kopien : []
    }

    /// Bestand, Einstand und letzter Belegkurs eines Papiers aus allen Buchungen. Angaben des Nutzers (TER, Land, Name …) bleiben.
    /// `ohne`: gerade gelöschte, noch nicht gesicherte Buchungen.
    static func rechneNeu(_ kennung: String, papierArt: PapierArt?, ohne: Set<PersistentIdentifier> = [], in context: ModelContext) {
        let isin = kennung.uppercased()
        // Lässt sich der Bestand nicht lesen, bleibt alles, wie es ist: Eine leere Antwort löschte sonst die Position.
        guard !isin.isEmpty, let gelesen = try? context.fetch(FetchDescriptor<Buchung>()) else { return }
        let buchungen = gelesen.filter { !$0.isDeleted && !ohne.contains($0.persistentModelID) && $0.isin.uppercased() == isin }
        let vorhanden = positionen(context).first { $0.isin.uppercased() == isin }
        let name = vorhanden?.name ?? buchungen.last { !$0.name.isEmpty }?.name ?? ""
        let gemerkt = vorhanden == nil ? buchungen.compactMap { PapierAngaben(text: $0.angaben) }.first : nil
        let art = vorhanden?.art ?? papierArt ?? gemerkt.flatMap { PapierArt(rawValue: $0.art) } ?? vermutet(isin: isin, name: name)
        guard let neu = Rechner.position(aus: buchungen.map(\.daten), isin: isin, name: name, art: art) else {
            if let vorhanden {
                // Der Bestand ist null (alles verkauft): Was der Nutzer eingetragen hat, wartet an den Buchungen.
                let angaben = PapierAngaben(vorhanden).text
                buchungen.forEach { $0.angaben = angaben }
                context.delete(vorhanden)
            }
            return
        }
        for b in buchungen where !b.angaben.isEmpty { b.angaben = "" }
        if let vorhanden {
            vorhanden.stueck = neu.stueck
            vorhanden.einstand = Rechner.runde(neu.einstand)
            vorhanden.einstandUnbekannt = !neu.einstandBekannt
            if vorhanden.name.isEmpty { vorhanden.name = neu.name }
            if !(vorhanden.kursVonHand && vorhanden.kursStand >= neu.kursStand) {
                vorhanden.letzterKurs = neu.kurs
                vorhanden.kursStand = neu.kursStand
                vorhanden.kursVonHand = false
            }
        } else {
            let angaben = Vorschlag.angaben(isin: isin, name: neu.name, art: neu.art)
            let position = Position(isin: isin, name: neu.name, art: neu.art, stueck: neu.stueck, einstand: Rechner.runde(neu.einstand),
                                    letzterKurs: neu.kurs, kursStand: neu.kursStand,
                                    land: angaben.land, branche: angaben.branche, anbieter: angaben.anbieter)
            position.einstandUnbekannt = !neu.einstandBekannt
            position.vorschlaege = angaben.kennungen
            gemerkt?.trageEin(in: position)
            context.insert(position)
        }
    }
}
