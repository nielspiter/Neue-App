import Foundation

/// Ein Eintrag im Tagebuch: wann, in welchem WLAN, wie lange, geschützt oder nicht. Nur auf dem Gerät.
struct TagebuchEintrag: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var beginn: Date
    var wlanName: String?
    var dauer: TimeInterval
    var geschuetzt: Bool
    /// Name des Zuhauses, zu dem der Tunnel ging (ältere Einträge: nil).
    var zuhauseName: String? = nil
    /// true = vom Auto-Schutz gestartet, false = von Hand, nil = unbekannt (ältere Einträge, Start aus den iOS-Einstellungen).
    var automatisch: Bool? = nil
    /// true = das Ende hat niemand gesehen (App war zu): `dauer` ist dann 0 und die Ansicht sagt „Dauer unbekannt“.
    var dauerUnbekannt: Bool? = nil
    /// true = nur das Heimnetz lief durch den Tunnel, das Internet direkt.
    var nurHeimnetz: Bool? = nil
}

extension TagebuchEintrag {
    /// Teilt an jeder Mitternacht. Ohne bekannte Dauer gehört der Eintrag nur zu seinem Tag. Ein Rest unter einer Minute nach Mitternacht
    /// macht keinen eigenen Tag auf.
    func jeTag(kalender: Calendar = .app) -> [TagebuchEintrag] {
        guard dauer > 0, dauerUnbekannt != true else { return [self] }
        let ende = beginn.addingTimeInterval(dauer)
        var stuecke: [TagebuchEintrag] = []
        var ab = beginn
        while ab < ende {
            let nr = stuecke.count
            if nr > 0, ende.timeIntervalSince(ab) < 60 { break }
            let mitternacht = TagesGruppe.grenzen(kalender.startOfDay(for: ab), kalender).ende
            let bis = Swift.min(ende, mitternacht > ab ? mitternacht : ende)
            var stueck = self
            stueck.id = Self.stueckID(id, nr)
            stueck.beginn = ab
            stueck.dauer = bis.timeIntervalSince(ab)
            stuecke.append(stueck)
            ab = bis
        }
        return stuecke
    }

    /// Jedes Stück braucht eine eigene, bei jedem Zeichnen gleiche Kennung: das erste die des Eintrags, die weiteren davon abgeleitet.
    static func stueckID(_ id: UUID, _ nr: Int) -> UUID {
        guard nr > 0 else { return id }
        var b = id.uuid
        b.14 ^= UInt8(truncatingIfNeeded: nr >> 8)
        b.15 ^= UInt8(truncatingIfNeeded: nr)
        return UUID(uuid: b)
    }
}

extension TagebuchEintrag {
    /// Dauer, wie sie in der Zeile steht, in ganzen Minuten. Tagessummen addieren genau diese Zahlen, damit jeder nachrechnen kann.
    var minuten: Int { dauer > 0 && dauerUnbekannt != true ? Swift.max(1, Int((dauer / 60).rounded(.down))) : 0 }
}

/// Tagebuch mit fester Obergrenze; neueste Einträge zuerst.
struct Tagebuch: Codable, Equatable {
    static let maximum = 500

    private(set) var eintraege: [TagebuchEintrag] = []

    init(eintraege: [TagebuchEintrag] = []) {
        self.eintraege = []
        for e in eintraege.sorted(by: { $0.beginn < $1.beginn }) { hinzufuegen(e) }
    }

    mutating func hinzufuegen(_ e: TagebuchEintrag) {
        let index = eintraege.firstIndex(where: { $0.beginn <= e.beginn }) ?? eintraege.endIndex
        eintraege.insert(e, at: index)
        if eintraege.count > Self.maximum {
            eintraege.removeLast(eintraege.count - Self.maximum)
        }
    }

    /// Dieselbe Verbindung kann zweimal gemeldet werden (App und Tunnel-Erweiterung): dann ergänzen statt doppelt eintragen.
    mutating func eintragenOderErgaenzen(_ e: TagebuchEintrag) {
        guard e.geschuetzt, let i = eintraege.firstIndex(where: { $0.geschuetzt && Self.istDieselbe($0, e) }) else {
            hinzufuegen(e)
            return
        }
        var alt = eintraege[i]
        if alt.dauerUnbekannt == true, e.dauerUnbekannt != true {
            alt.dauer = e.dauer
            alt.dauerUnbekannt = nil
        } else if alt.dauerUnbekannt != true, e.dauerUnbekannt != true {
            // Das frühere Ende ist das echte: Die App erfährt es höchstens später.
            alt.dauer = Swift.min(alt.dauer, e.dauer)
        }
        alt.wlanName = alt.wlanName ?? e.wlanName
        alt.zuhauseName = alt.zuhauseName ?? e.zuhauseName
        alt.automatisch = alt.automatisch == false || e.automatisch == false ? false : (alt.automatisch ?? e.automatisch)
        alt.nurHeimnetz = alt.nurHeimnetz ?? e.nurHeimnetz
        eintraege[i] = alt
    }

    /// Zwei Meldungen derselben Verbindung: fast gleicher Beginn, oder eine kennt die Dauer nicht und liegt in der Zeit der anderen.
    /// Zwei bekannte, nacheinander liegende Verbindungen bleiben zwei, auch wenn sie nur Sekunden auseinander liegen.
    static func istDieselbe(_ a: TagebuchEintrag, _ b: TagebuchEintrag) -> Bool {
        let spiel: TimeInterval = 5
        if abs(a.beginn.timeIntervalSince(b.beginn)) <= spiel { return true }
        guard (a.dauerUnbekannt == true) != (b.dauerUnbekannt == true) else { return false }
        let (ohne, mit) = a.dauerUnbekannt == true ? (a, b) : (b, a)
        let zeit = mit.beginn.addingTimeInterval(-spiel)...mit.beginn.addingTimeInterval(mit.dauer + spiel)
        return zeit.contains(ohne.beginn)
    }

    mutating func leeren() { eintraege = [] }

    /// Ein ungeschütztes WLAN nur einmal je Stunde vermerken (sonst füllt jede Prüfung das Tagebuch).
    static func sollUngeschuetztVermerken(name: String, letzter: TagebuchEintrag?, jetzt: Date) -> Bool {
        guard let letzter else { return true }
        if letzter.wlanName == name && !letzter.geschuetzt && jetzt.timeIntervalSince(letzter.beginn) < 3_600 { return false }
        return true
    }

    /// Summe der geschützten Zeit.
    var geschuetzteDauer: TimeInterval {
        eintraege.filter(\.geschuetzt).reduce(0) { $0 + $1.dauer }
    }

    /// Anzahl verschiedener WLANs mit geschütztem Eintrag.
    var geschuetzteWLANs: Int {
        Set(eintraege.filter(\.geschuetzt).compactMap(\.wlanName)).count
    }
}

/// Ein Stück eines Tagesbands: Anteil des Tages von/bis (0…1), mit oder ohne Tunnel.
struct TagesAbschnitt: Equatable {
    let von: Double
    let bis: Double
    let geschuetzt: Bool
}

/// Zählwerk „geschützt / gesamt“ der fremden WLANs eines Zeitraums.
struct Zaehlwerk: Equatable {
    let geschuetzt: Int
    let gesamt: Int
}

/// Ein Ort (WLAN) im Tagebuch: wie oft, wie oft mit Tunnel und wie lange geschützt.
struct OrtZusammenfassung: Equatable, Identifiable {
    let name: String
    var besuche: Int
    var geschuetzt: Int
    var dauer: TimeInterval
    var id: String { name }
    var immerGeschuetzt: Bool { geschuetzt == besuche }
}

/// Wie oft ein WLAN im Tagebuch steht und wie oft davon mit Tunnel.
struct Besuche: Equatable {
    let gesamt: Int
    let geschuetzt: Int
}

extension Tagebuch {
    /// Abschnitte eines Kalendertags, aus denselben Stücken wie Liste und Tagessumme (`nachTagen`).
    func abschnitte(am tag: Date, kalender: Calendar = .app, mindestens: TimeInterval = 1_800) -> [TagesAbschnitt] {
        let beginn = kalender.startOfDay(for: tag)
        let gruppe = nachTagen(kalender: kalender).first { $0.tag == beginn }
        return gruppe?.abschnitte(kalender: kalender, mindestens: mindestens) ?? []
    }

    /// Verschiedene WLANs der letzten `tage` Kalendertage (heute eingeschlossen): wie viele davon mindestens einmal geschützt.
    func zaehlwerk(bis jetzt: Date, tage: Int = 7, kalender: Calendar = .app) -> Zaehlwerk {
        let heute = kalender.startOfDay(for: jetzt)
        let ab = kalender.date(byAdding: .day, value: -(Swift.max(tage, 1) - 1), to: heute) ?? heute
        var alle = Set<String>()
        var geschuetzt = Set<String>()
        for e in eintraege where e.beginn >= ab && e.beginn <= jetzt {
            guard let name = e.wlanName else { continue }
            alle.insert(name)
            if e.geschuetzt { geschuetzt.insert(name) }
        }
        return Zaehlwerk(geschuetzt: geschuetzt.count, gesamt: alle.count)
    }

    /// Einträge ohne Tunnel in fremden WLANs der letzten `tage` Kalendertage, neueste zuerst („Ausreißer“ für den Kopf des Tagebuchs).
    func ausreisser(bis jetzt: Date, tage: Int = 7, kalender: Calendar = .app) -> [TagebuchEintrag] {
        let heute = kalender.startOfDay(for: jetzt)
        let ab = kalender.date(byAdding: .day, value: -(Swift.max(tage, 1) - 1), to: heute) ?? heute
        return eintraege
            .filter { !$0.geschuetzt && $0.wlanName != nil && $0.beginn >= ab && $0.beginn <= jetzt }
            .sorted { $0.beginn > $1.beginn }
    }

    /// Tagebuch nach Orten (WLAN-Namen): Besuche, davon geschützt, geschützte Zeit. Häufigste zuerst, bei Gleichstand nach Name.
    func nachOrten() -> [OrtZusammenfassung] {
        var tabelle: [String: OrtZusammenfassung] = [:]
        for e in eintraege {
            guard let name = e.wlanName else { continue }
            var o = tabelle[name] ?? OrtZusammenfassung(name: name, besuche: 0, geschuetzt: 0, dauer: 0)
            o.besuche += 1
            if e.geschuetzt {
                o.geschuetzt += 1
                o.dauer += e.dauer
            }
            tabelle[name] = o
        }
        return tabelle.values.sorted { a, b in
            a.besuche != b.besuche ? a.besuche > b.besuche : a.name.localizedStandardCompare(b.name) == .orderedAscending
        }
    }

    /// Einträge zu einem WLAN-Namen.
    func besuche(wlan: String) -> Besuche {
        let passend = eintraege.filter { $0.wlanName == wlan }
        return Besuche(gesamt: passend.count, geschuetzt: passend.filter(\.geschuetzt).count)
    }

    /// Tagebuch als Tabelle (CSV mit Semikolon, ISO-Zeit), zum Teilen. Texte für Kopf und Werte kommen von außen.
    func tabelle(kopf: [String], ja: String, nein: String, ohneWLAN: String) -> String {
        let f = ISO8601DateFormatter()
        var zeilen = [kopf.map(Self.zelle).joined(separator: ";")]
        for e in eintraege {
            let minuten = e.dauerUnbekannt == true ? "" : String(e.minuten)
            zeilen.append([f.string(from: e.beginn), e.wlanName ?? ohneWLAN, minuten, e.geschuetzt ? ja : nein]
                .map(Self.zelle).joined(separator: ";"))
        }
        return zeilen.joined(separator: "\n") + "\n"
    }

    /// Ein WLAN darf jeder nennen, wie er will: Was wie eine Formel beginnt, bleibt in der Tabelle Text.
    private static func zelle(_ roh: String) -> String {
        let formel = roh.first.map { "=+-@".contains($0) } ?? false
        let s = formel ? "'" + roh : roh
        if s.contains(";") || s.contains("\"") || s.contains("\n") {
            return "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return s
    }
}

/// Einträge eines Kalendertags (Tagebuch nach Astra 5-a), neueste zuerst; Verbindungen über Mitternacht nur mit ihrem Stück dieses Tages.
struct TagesGruppe: Equatable, Identifiable {
    let tag: Date
    let eintraege: [TagebuchEintrag]
    /// Stücke, deren Verbindung schon am Vortag begann oder am nächsten Tag weiterging.
    var seitGestern: Set<UUID> = []
    var ueberMitternacht: Set<UUID> = []
    var id: Date { tag }

    /// Beginn und Ende des Kalendertags: bei der Zeitumstellung 23 oder 25 Stunden auseinander.
    static func grenzen(_ tag: Date, _ kalender: Calendar) -> (beginn: Date, ende: Date) {
        let beginn = kalender.startOfDay(for: tag)
        let naechster = kalender.date(byAdding: .day, value: 1, to: beginn) ?? beginn.addingTimeInterval(86_400)
        return (beginn, kalender.startOfDay(for: naechster))
    }

    /// Lage eines Eintrags im Tag (0…1). Einträge ohne Dauer werden mit `mindestens` Sekunden gezeigt, damit sie sichtbar sind.
    func abschnitt(_ e: TagebuchEintrag, kalender: Calendar = .app, mindestens: TimeInterval = 60) -> TagesAbschnitt {
        let (beginn, ende) = Self.grenzen(tag, kalender)
        let laenge = Swift.max(ende.timeIntervalSince(beginn), 1)
        let schluss = Swift.min(e.beginn.addingTimeInterval(Swift.max(e.dauer, mindestens)), ende)
        return TagesAbschnitt(von: Swift.max(e.beginn.timeIntervalSince(beginn), 0) / laenge, bis: schluss.timeIntervalSince(beginn) / laenge,
                              geschuetzt: e.geschuetzt)
    }

    func abschnitte(kalender: Calendar = .app, mindestens: TimeInterval = 60) -> [TagesAbschnitt] {
        eintraege.map { abschnitt($0, kalender: kalender, mindestens: mindestens) }.sorted { $0.von < $1.von }
    }

    /// Wo eine volle Stunde im Tag liegt (0…1). Am Tag der Zeitumstellung ist 6 Uhr nicht nach einem Viertel.
    func stelle(stunde: Int, kalender: Calendar = .app) -> Double {
        let (beginn, ende) = Self.grenzen(tag, kalender)
        guard stunde < 24 else { return 1 }
        guard stunde > 0, let zeit = kalender.date(bySettingHour: stunde, minute: 0, second: 0, of: beginn) else { return 0 }
        return zeit.timeIntervalSince(beginn) / Swift.max(ende.timeIntervalSince(beginn), 1)
    }

    /// Summe der aufgezeichneten Tunnel-Zeit an diesem Tag (keine Datenmengen: iOS liefert sie nicht).
    var geschuetzteDauer: TimeInterval {
        eintraege.filter(\.geschuetzt).reduce(0) { $0 + $1.dauer }
    }

    /// Dieselbe Summe aus den ganzen Minuten der Zeilen.
    var summe: TimeInterval {
        TimeInterval(eintraege.filter(\.geschuetzt).reduce(0) { $0 + $1.minuten } * 60)
    }

    /// Verschiedene Zuhause der geschützten Einträge, in der Reihenfolge des ersten Auftretens.
    var zuhauseNamen: [String] {
        var out: [String] = []
        for e in eintraege where e.geschuetzt {
            if let n = e.zuhauseName, !out.contains(n) { out.append(n) }
        }
        return out
    }
}

extension Tagebuch {
    /// Einträge nach Kalendertagen, neuester Tag und neuester Eintrag zuerst. Eine Verbindung über Mitternacht steht an jedem Tag mit ihrem
    /// Stück dieses Tages; Balken, Summe, Liste und Tipp nehmen alle diese Stücke.
    func nachTagen(kalender: Calendar = .app) -> [TagesGruppe] {
        var tage: [Date: [TagebuchEintrag]] = [:]
        var seit: Set<UUID> = [], weiter: Set<UUID> = []
        for e in eintraege {
            let stuecke = e.jeTag(kalender: kalender)
            for (nr, stueck) in stuecke.enumerated() {
                tage[kalender.startOfDay(for: stueck.beginn), default: []].append(stueck)
                if nr > 0 { seit.insert(stueck.id) }
                if nr < stuecke.count - 1 { weiter.insert(stueck.id) }
            }
        }
        return tage.keys.sorted(by: >).map { tag in
            let liste = (tage[tag] ?? []).sorted { $0.beginn > $1.beginn }, ids = Set(liste.map(\.id))
            return TagesGruppe(tag: tag, eintraege: liste, seitGestern: seit.intersection(ids), ueberMitternacht: weiter.intersection(ids))
        }
    }

    /// Wie eine Verbindung gestartet wurde: von Hand in der App → false; sonst mit eingeschaltetem Auto-Schutz → true;
    /// sonst unbekannt (nil, z. B. Start aus den iOS-Einstellungen).
    static func automatisch(vonHand: Bool, autoSchutzAn: Bool) -> Bool? {
        if vonHand { return false }
        return autoSchutzAn ? true : nil
    }
}
