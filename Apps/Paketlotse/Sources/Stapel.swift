import Foundation
import PhotoCore

// Neue Gestaltung des Starts (`LookVariant.bold`): ein großes Paket ist zuerst dran, darunter liegen flache.
// Hier steht nur, was wo liegt; gezeichnet wird in `Views/StapelStart.swift`.

/// Ein Paket im Stapel. Was keine eigene Schicht hat, steckt in `weitere`; die Liste dahinter (`OffeneView`) zeigt alle.
struct StapelPaket: Equatable, Identifiable {
    enum Rolle: Equatable {
        /// Zuerst dran: groß, mit dem einen Knopf.
        case oben
        /// Eine Abholung mit ihrem Klebeband.
        case abholung
        case zeile
        /// Mehrere in einer Schicht: „3 weitere Pakete“.
        case weitere([Shipment])
    }

    let rolle: Rolle
    let sendung: Shipment?

    var id: String { sendung?.uuid.uuidString ?? "weitere" }
}

enum Stapel {
    /// Alle offenen Sendungen, das Thema des Kopfs zuerst, danach wie auf dem bisherigen Start: heute, abholen, klären, nach Tag, ohne Tag, neu.
    static func reihenfolge(_ offen: [Shipment], now: Date = .now) -> [Shipment] {
        let inhalt = StartInhalt.make(open: offen, now: now)
        var alle: [Shipment] = []
        switch inhalt.kopf {
        case .heute(let liste): alle = liste
        case .abholen(let s), .ausnahme(let s): alle = [s]
        case .offen, .leer: break
        }
        // `StartInhalt` zählt weitere Abholungen nur, hier braucht es sie selbst.
        alle += Ledger.abholfolge(offen.filter { Ledger.group(of: $0, now: now) == .pickup }, now: now)
        alle += inhalt.ausnahmen
        for gruppe in inhalt.gruppen(now: now) where ![Wann.heute, .abholen, .klaeren].contains(gruppe.wann) { alle += gruppe.sendungen }
        var gesehen: Set<UUID> = []
        return alle.filter { gesehen.insert($0.uuid).inserted }
    }

    /// Das oberste Paket und höchstens `plaetze` Schichten darunter, unter einer großen Abholung eine weniger. Eigene Schichten bekommen
    /// zuerst die nächste Abholung und das erste zu Klärende, dann was heute noch kommt. Der Rest liegt in einer; ein einzelner steht selbst da.
    static func pakete(_ offen: [Shipment], plaetze: Int = 4, now: Date = .now) -> [StapelPaket] {
        let alle = reihenfolge(offen, now: now)
        guard let erste = alle.first else { return [] }
        func gruppe(_ s: Shipment) -> Ledger.Group { Ledger.group(of: s, now: now) }
        let rest = Array(alle.dropFirst())
        let einzeln: Int = max(1, plaetze - (gruppe(erste) == .pickup ? 1 : 0)) - 1
        let abholung = rest.first { gruppe($0) == .pickup }
        let klaeren = rest.first { gruppe($0) == .problem || gruppe($0) == .overdue }
        let wichtig: [Shipment] = [abholung, klaeren].compactMap { $0 } + rest.filter { gruppe($0) == .today }
        let gezeigt = Set(wichtig.prefix(einzeln).map(\.uuid))
        let verdeckt = rest.filter { !gezeigt.contains($0.uuid) }
        let schichten = verdeckt.count > 1 ? rest.filter { gezeigt.contains($0.uuid) } : rest

        var fertig: [StapelPaket] = [StapelPaket(rolle: .oben, sendung: erste)]
        for s in schichten { fertig.append(StapelPaket(rolle: gruppe(s) == .pickup ? .abholung : .zeile, sendung: s)) }
        if verdeckt.count > 1 { fertig.append(StapelPaket(rolle: .weitere(verdeckt), sendung: nil)) }
        return fertig
    }

    /// Rechts neben „3 weitere Pakete“: was darin zu klären ist, sonst was abzuholen ist, sonst wann das nächste kommt.
    /// Gibt es beides, steht die Zahl der Abholungen darunter. `nil`: Es ist kein Tag bekannt.
    static func hinweis(_ liste: [Shipment], now: Date = .now) -> (rechts: Lage?, unter: String) {
        let worte: [Wann] = liste.map { $0.wann(now: now) }
        let klaeren = worte.filter { $0 == .klaeren }.count, abholen = worte.filter { $0 == .abholen }.count
        let bereit: String = abholen > 0 ? T("start.rest.pickup", abholen) : ""
        if klaeren > 0 { return (Lage(text: T("start.rest.check", klaeren), ton: .warnt), bereit) }
        if abholen > 0 { return (Lage(text: bereit), "") }
        for wann in worte {
            switch wann {
            case .heute: return (Lage(text: T("start.next", T("day.today"))), "")
            case .morgen: return (Lage(text: T("start.next", T("day.tomorrow"))), "")
            case .tag(let tag): return (Lage(text: T("start.next", tag.shortDay)), "")
            default: continue
            }
        }
        return (nil, "")
    }
}

/// Überschrift über dem Stapel: was heute ist. Den Namen nennt das oberste Paket, nur bei einer Abholung steht dort groß der Code.
struct StapelTitel: Equatable {
    let text: String
    /// Rot nur, wenn etwas zu klären ist.
    var ton = Lage.Ton.normal
    /// Bei einer Abholung, die eilt.
    var zweite: Lage?
    var vorlesen: String

    init(_ kopf: StartKopf, now: Date = .now) {
        // Die Zahl bleibt bei ihrem Wort: „1 Paket“ steht nie getrennt.
        func fest(_ t: String) -> String { t.replacingOccurrences(of: "([0-9]+) ", with: "$1\u{00A0}", options: .regularExpression) }
        var ganz: String
        switch kopf {
        case .heute(let liste):
            // „Kommt“ heißt es nur, wenn alle im Wagen sind. Ein eingetragener Tag ist bloß eine Erwartung.
            let imWagen = liste.allSatisfy { $0.heuteImWagen(now: now) }
            ganz = imWagen ? Mehrzahl("start.coming", liste.count) : liste.count == 1 ? T("start.today.count") : Mehrzahl("start.today", liste.count)
            text = fest(ganz)
        case .abholen(let s):
            ganz = T("start.pickup", s.displayTitle)
            text = ganz.zahlMitWort.zahlBleibt
            zweite = s.stapelEile(now: now)
        case .ausnahme(let s):
            let lage = s.lage(now: now)
            ganz = lage.text
            text = lage.mitUmbruch()
            ton = lage.ton
        case .offen(let n):
            ganz = Mehrzahl("start.open", n)
            text = fest(ganz)
        case .leer:
            ganz = T("head.none")
            text = ganz
        }
        if let zweite { ganz += ", " + zweite.text }
        vorlesen = ganz
    }
}

extension Shipment {
    /// Zweite Zeile der Überschrift bei einer Abholung: nur bei höchstens zwei Tagen Rest und nach Ablauf.
    func stapelEile(now: Date = .now) -> Lage? {
        guard let tag = pickupDeadline else { return nil }
        switch Frist(tag, now: now) {
        case .keine: return nil
        case .laeuft(let tage):
            guard tage <= 2 else { return nil }
            return Lage(text: tage == 1 ? T("row.tomorrow").grossAmAnfang : T("slip.days", tage), ton: .knapp)
        case .letzterTag: return Lage(text: T("slip.today"), ton: .knapp)
        case .vorbei: return Lage(text: T("pickup.overdue", tag.shortDay), ton: .warnt)
        }
    }

    /// Beschriftung des Klebebands auf dem obersten Paket. Sagt die Überschrift schon, wie viel bleibt, steht hier nur der Tag.
    func stapelFrist(oben: Bool, now: Date = .now) -> FristZeile? {
        guard let tag = pickupDeadline, let zeile = FristZeile.make(tag, now: now) else { return nil }
        if oben, stapelEile(now: now) != nil { return FristZeile(stark: T("ticket.until", tag.shortDay)) }
        return zeile
    }

    /// Heute im Wagen, nicht nur für heute erwartet.
    func heuteImWagen(now: Date = .now) -> Bool { kommtHeute(now: now) && status == .outForDelivery && !canRepeatDelivery(now: now) }

    /// Unter dem Namen auf dem obersten Paket: „mit DPD“, wenn die Überschrift den Stand schon nennt, sonst „Erwartet morgen · Hermes“.
    func stapelStand(now: Date = .now) -> String {
        let dienst = hasName ? carrier.displayName : ""
        if heuteImWagen(now: now) || !ausnahmeWort(now: now).isEmpty {
            // „mit Weltweit (17TRACK)“ ist kein Satz.
            return dienst.isEmpty || carrier.id == Carriers.other.id ? dienst : T("start.with", dienst)
        }
        return [lage(now: now).text, dienst].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// Rechnungen für den Stapel, ohne Ansicht prüfbar.
enum StapelRechnung {
    /// Zusätzlicher Abstand vor „Zugestellt“: Läge die Zeile halb unter der Leiste, rückt sie ganz darunter und kommt beim Rollen.
    /// `oben`: wo ihr Text ohne Rollen beginnt, `hoehe`: so hoch ist er, `leiste`: wo die Leiste beginnt.
    static func luft(oben: CGFloat, hoehe: CGFloat, leiste: CGFloat) -> CGFloat {
        guard leiste.isFinite, oben < leiste, oben + hoehe + 6 > leiste else { return 0 }
        return leiste - oben + 4
    }

    /// So hoch sind Stapel und „Zugestellt“ mindestens, damit unter ihnen keine Lücke bleibt. `nil`: noch nicht gemessen oder kein Platz.
    static func fuellung(beginn: CGFloat, leiste: CGFloat) -> CGFloat? {
        let frei: CGFloat = leiste - beginn - 16
        return leiste.isFinite && frei > 0 ? frei : nil
    }

    /// Welche Wörter unter dem Band stehen: immer das letzte am Ende, dann das erste, dann die dazwischen, die keinem Nachbarn zu nahe kommen.
    /// Das erste beginnt links, das letzte endet rechts, die übrigen stehen mittig unter ihrem Feld.
    static func tagWorte(breiten: [CGFloat], feld: CGFloat) -> Set<Int> {
        guard let letzte = breiten.last else { return [] }
        let luecke: CGFloat = 4
        let n: Int = breiten.count
        let grenze: CGFloat = CGFloat(n) * feld - letzte - luecke
        var gezeigt: Set<Int> = [n - 1]
        var ende: CGFloat = 0
        for i in 0..<(n - 1) {
            let breite: CGFloat = breiten[i]
            let links: CGFloat = i == 0 ? 0 : (CGFloat(i) + 0.5) * feld - breite / 2
            guard links >= ende, links + breite <= grenze else { continue }
            gezeigt.insert(i)
            ende = links + breite + luecke
        }
        return gezeigt
    }

    /// Schriftgröße eines Codes in einer Zeile, höchstens `bis`. `nil`: Er wird zu klein und bricht besser um.
    static func codeGroesse(breiteBei100: CGFloat, platz: CGFloat, bis: CGFloat) -> CGFloat? {
        guard breiteBei100 > 0, platz > 0 else { return nil }
        let groesse: CGFloat = min(bis, (platz / breiteBei100 * 100).rounded(.down))
        return groesse >= 30 ? groesse : nil
    }

    /// So viel Platz bleibt beim Messen frei, damit kein Wort im Wort bricht.
    static let luftImWort: CGFloat = 0.94

    struct NamenStufe: Equatable {
        let groesse: CGFloat
        let zeilen: Int
    }

    /// Die erste Stufe, in der der Name mit ganzen Wörtern in seine Zeilen passt. `nil`: Ein Wort muss getrennt werden.
    static func namenStufe(_ name: String, _ stufen: [NamenStufe], platz: CGFloat, breite: (String, CGFloat) -> CGFloat) -> NamenStufe? {
        stufen.first { stufe in
            guard let braucht = Self.zeilen(name, platz: platz, breite: { breite($0, stufe.groesse) }) else { return false }
            return braucht <= stufe.zeilen
        }
    }

    /// So viele Zeilen braucht ein Text, umbrochen nur nach Leerzeichen und Bindestrich. `nil`: Ein Wort ist zu breit.
    static func zeilen(_ text: String, platz: CGFloat, breite: (String) -> CGFloat) -> Int? {
        var fertig = 1, zeile = ""
        for stueck in stuecke(text) {
            guard breite(stueck.trimmingCharacters(in: .whitespaces)) <= platz else { return nil }
            let probe: String = zeile + stueck
            if breite(probe.trimmingCharacters(in: .whitespaces)) <= platz {
                zeile = probe
            } else {
                fertig += 1
                zeile = stueck
            }
        }
        return fertig
    }

    private static func stuecke(_ text: String) -> [String] {
        var alle: [String] = [], jetzt = ""
        for zeichen in text {
            jetzt.append(zeichen)
            if zeichen == " " || zeichen == "-" {
                alle.append(jetzt)
                jetzt = ""
            }
        }
        return jetzt.isEmpty ? alle : alle + [jetzt]
    }
}
