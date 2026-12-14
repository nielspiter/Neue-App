import Foundation

/// Ein Eintrag im Tagebuch: wann, in welchem WLAN, wie lange, geschützt oder nicht. Nur auf dem Gerät.
struct TagebuchEintrag: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var beginn: Date
    var wlanName: String?
    var dauer: TimeInterval
    var geschuetzt: Bool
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
