import Foundation
import PhotoCore

// Neue Gestaltung des Starts (`LookVariant.bold`): Der Stapel ist die Liste, das oberste Paket ist zuerst dran.
// Hier steht nur, was wo liegt; gezeichnet wird in `Views/StapelStart.swift`.

/// Ein Paket im Stapel. Jede offene Sendung liegt genau einmal darin, außer weiteren Abholungen: Die stehen als eine Zeile unter „Abholen“.
struct StapelPaket: Equatable, Identifiable {
    enum Rolle: Equatable {
        /// Zuerst dran: groß, mit dem einen Knopf.
        case oben
        /// Nächste Abholung mit Code und Klebeband, während heute noch etwas kommt.
        case abholung
        case zeile
        /// So viele Abholungen stehen nur unter „Abholen“.
        case weitere(Int)
    }

    let rolle: Rolle
    let sendung: Shipment?

    var id: String { sendung?.uuid.uuidString ?? "weitere" }
}

extension StartInhalt {
    /// Reihenfolge wie auf dem bisherigen Start (`make` und `gruppen`), das Thema des Kopfs zuoberst. Leer ohne offene Sendung.
    func stapel(now: Date = .now) -> [StapelPaket] {
        let alle = gruppen(now: now)
        guard let erste = oberste(alle) else { return [] }
        var fertig: [StapelPaket] = [StapelPaket(rolle: .oben, sendung: erste)]
        for gruppe in alle {
            for s in gruppe.sendungen where s.uuid != erste.uuid {
                let rolle: StapelPaket.Rolle = s.uuid == abholung?.uuid ? .abholung : .zeile
                fertig.append(StapelPaket(rolle: rolle, sendung: s))
            }
            if gruppe.weitere > 0 { fertig.append(StapelPaket(rolle: .weitere(gruppe.weitere), sendung: nil)) }
        }
        return fertig
    }

    private func oberste(_ alle: [StartGruppe]) -> Shipment? {
        switch kopf {
        case .heute(let liste): return liste.first
        case .abholen(let s), .ausnahme(let s): return s
        case .offen: return alle.first?.sendungen.first
        case .leer: return nil
        }
    }
}

/// Überschrift über dem Stapel. Farbe trägt nur die zweite Zeile, und nur, wenn es eilt oder etwas zu klären ist.
struct StapelTitel: Equatable {
    let text: String
    var zweite: Lage?
    /// Nennt die Überschrift das oberste Paket schon, steht sein Name nicht noch einmal darauf.
    var nenntOberstes = true

    init(_ kopf: StartKopf, now: Date = .now) {
        switch kopf {
        case .heute(let liste):
            if liste.count == 1, let s = liste.first {
                text = T("start.today.one", s.displayTitle)
            } else {
                text = Mehrzahl("start.today", liste.count)
                nenntOberstes = false
            }
        case .abholen(let s):
            text = T("start.pickup", s.displayTitle)
            zweite = s.stapelEile(now: now)
        case .ausnahme(let s):
            text = s.displayTitle
            zweite = s.lage(now: now)
        case .offen(let n):
            text = Mehrzahl("start.open", n)
            nenntOberstes = false
        case .leer:
            text = T("head.none")
        }
    }

    var vorlesen: String { [text, zweite?.text ?? ""].filter { !$0.isEmpty }.joined(separator: ", ") }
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

    /// Statuszeile auf dem obersten Paket, wenn nichts abzuholen ist: „Kommt heute“ und dahinter „ · DPD“.
    func stapelStand(now: Date = .now) -> (stark: String, rest: String) {
        let dienst = hasName ? carrier.displayName : ""
        // Die Tatsache steht schon rot in der Überschrift, hier nur noch der Dienst.
        let ausnahme = ausnahmeWort(now: now)
        if !ausnahme.isEmpty { return (dienst.isEmpty ? ausnahme : dienst, "") }
        return (lage(now: now).text, dienst.isEmpty ? "" : " · " + dienst)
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

    /// Schriftgröße eines Codes in einer Zeile, höchstens `bis`. `nil`: Er wird zu klein und bricht besser um.
    static func codeGroesse(breiteBei100: CGFloat, platz: CGFloat, bis: CGFloat) -> CGFloat? {
        guard breiteBei100 > 0, platz > 0 else { return nil }
        let groesse: CGFloat = min(bis, (platz / breiteBei100 * 100).rounded(.down))
        return groesse >= 30 ? groesse : nil
    }
}
