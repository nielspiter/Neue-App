import Foundation

/// Solange sich jemand in Safari bei einem WLAN anmeldet, ruht der Auto-Schutz in genau diesem WLAN; überall sonst bleibt er an.
/// Eine Notbremse gilt bei iOS nur ganz oder gar nicht: Sie ruht so lange überall.
/// So verschwindet die Ausnahme wieder:
/// - nach jeder fertigen Prüfung, die freies Internet, ein anderes WLAN oder gar kein WLAN findet, spätestens nach 15 Minuten,
/// - ohne die App: Die Regel gilt nur, solange Apples Prüfseite nicht antwortet (`AutoSchutzRegeln.waehrendAnmeldung`). In einem anderen WLAN
///   mit demselben Namen und freiem Internet verbindet iOS also wie sonst.
struct AnmeldeAusnahme: Codable, Equatable {
    static let schluessel = "anmeldeAusnahme"
    /// Nach der Erinnerung wird nur einmal gefragt.
    static let gefragtSchluessel = "anmeldungErinnerungGefragt"
    static let mitteilungsID = "anmeldung-offen"
    static let dauer: TimeInterval = 15 * 60

    /// nil: iOS nennt den Namen nicht, dann gilt sie in jedem fremden WLAN.
    var wlan: String?
    var bis: Date
    /// Die Notbremse war an und kommt mit der Ausnahme zurück.
    var notbremse: Bool

    init(wlan: String?, jetzt: Date, notbremse: Bool) {
        self.wlan = wlan.flatMap { $0.isEmpty ? nil : $0 }
        bis = jetzt.addingTimeInterval(Self.dauer)
        self.notbremse = notbremse
    }

    func istVorbei(_ befund: WLANBefund?, jetzt: Date) -> Bool {
        // Auch wenn die Uhr zurückgestellt wurde: nie länger als vorgesehen.
        if jetzt >= bis || bis.timeIntervalSince(jetzt) > Self.dauer + 60 { return true }
        guard let befund else { return false }
        if befund.anmeldeseite == .keine || befund.sicherheit == .keinWLAN { return true }
        guard let wlan, let name = befund.name else { return false }
        return name != wlan
    }

    // MARK: Ablage

    static func laden(_ d: UserDefaults = .standard) -> AnmeldeAusnahme? {
        d.data(forKey: schluessel).flatMap { try? JSONDecoder().decode(AnmeldeAusnahme.self, from: $0) }
    }

    func sichern(_ d: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { d.set(data, forKey: Self.schluessel) }
    }

    static func loeschen(_ d: UserDefaults = .standard) { d.removeObject(forKey: schluessel) }
}
