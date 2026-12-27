import Foundation

/// Eine beendete Verbindung fürs Tagebuch. `dauer` nil = Ende nicht miterlebt, also „Dauer unbekannt“ statt einer erfundenen Zahl.
struct VerbindungsEnde: Equatable {
    var beginn: Date
    var dauer: TimeInterval?
    var wlan: String?
    var zuhauseID: UUID?
    var vonHand: Bool?

    init(beginn: Date, dauer: TimeInterval?, wlan: String? = nil, zuhauseID: UUID? = nil, vonHand: Bool? = nil) {
        self.beginn = beginn; self.dauer = dauer; self.wlan = wlan; self.zuhauseID = zuhauseID; self.vonHand = vonHand
    }

    /// Aus dem Protokoll der Erweiterung (kennt das echte Ende, aber keinen WLAN-Namen).
    init(_ e: ProtokollEintrag) {
        self.init(beginn: e.beginn, dauer: e.ende.map { max(0, $0.timeIntervalSince(e.beginn)) },
                  zuhauseID: e.zuhauseID.flatMap(UUID.init(uuidString:)), vonHand: e.vonHand ? true : nil)
    }
}

/// Merkt sich die laufende Verbindung über das Beenden der App hinweg und entscheidet, ob ihre Dauer bekannt ist.
struct VerbindungsUhr: Codable, Equatable {
    struct Offen: Codable, Equatable {
        var beginn: Date
        var wlan: String?
        var zuhauseID: UUID?
        var vonHand: Bool?

        /// Derselbe Tunnel: iOS nennt denselben Beginn.
        func begann(_ seit: Date) -> Bool { abs(beginn.timeIntervalSince(seit)) < 2 }
    }

    private(set) var offen: Offen?

    /// iOS meldet „verbunden seit“. Gibt die vorige Verbindung zurück, falls iOS inzwischen neu verbunden hat (Ende unbekannt).
    mutating func verbunden(seit: Date, zuhauseID: UUID?) -> (neu: Bool, vorige: VerbindungsEnde?) {
        if let o = offen, o.begann(seit) { return (false, nil) }
        let vorige = offen.map { Self.ende($0, dauer: nil) }
        offen = Offen(beginn: seit, wlan: nil, zuhauseID: zuhauseID, vonHand: nil)
        return (true, vorige)
    }

    mutating func ergaenzen(wlan: String?, vonHand: Bool?) {
        if let wlan { offen?.wlan = wlan }
        if let vonHand { offen?.vonHand = vonHand }
    }

    /// Der Tunnel stand schon, bevor die App gelesen hatte, wohin er führt.
    mutating func zuhauseErgaenzen(_ id: UUID?) {
        if offen != nil, offen?.zuhauseID == nil { offen?.zuhauseID = id }
    }

    /// `gesehen`: Die App war offen, als die Verbindung endete. Sonst liegt das Ende irgendwann davor.
    mutating func beendet(jetzt: Date, gesehen: Bool) -> VerbindungsEnde? {
        guard let o = offen else { return nil }
        offen = nil
        return Self.ende(o, dauer: gesehen ? max(0, jetzt.timeIntervalSince(o.beginn)) : nil)
    }

    private static func ende(_ o: Offen, dauer: TimeInterval?) -> VerbindungsEnde {
        VerbindungsEnde(beginn: o.beginn, dauer: dauer, wlan: o.wlan, zuhauseID: o.zuhauseID, vonHand: o.vonHand)
    }

    // MARK: Ablage

    static let schluessel = "heimtunnel.verbindungsUhr"

    static func laden(_ d: UserDefaults = .standard) -> VerbindungsUhr {
        d.data(forKey: schluessel).flatMap { try? JSONDecoder().decode(VerbindungsUhr.self, from: $0) } ?? VerbindungsUhr()
    }

    static func loeschen(_ d: UserDefaults = .standard) { d.removeObject(forKey: schluessel) }

    func sichern(_ d: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { d.set(data, forKey: Self.schluessel) }
    }
}
