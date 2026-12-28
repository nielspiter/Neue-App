import Foundation

/// Marke bzw. Steuer-Protokoll eines Fernsehers. Herstellernamen nur beschreibend (Hürde H3), keine Logos.
enum TVBrand: String, Codable, CaseIterable, Identifiable {
    case samsung, lg, roku, sony, philips, androidTV, demo
    var id: String { rawValue }

    /// Anzeigename (Firmennamen bleiben in allen Sprachen gleich).
    var name: String {
        switch self {
        case .samsung: "Samsung"
        case .lg: "LG"
        case .roku: "Roku"
        case .sony: "Sony"
        case .philips: "Philips"
        case .androidTV: "Google TV / Android TV"
        case .demo: "Demo"
        }
    }

    /// Port, über den die Marke im eigenen WLAN gesteuert wird.
    var controlPort: UInt16 {
        switch self {
        case .samsung: 8002
        case .lg: 3001
        case .roku: 8060
        case .sony: 80
        case .philips: 1925
        case .androidTV: 6466
        case .demo: 0
        }
    }

    /// Port, an dem die Suche die Marke erkennt (unverschlüsselte Abfrage).
    var probePort: UInt16 {
        switch self {
        case .samsung: 8001
        default: controlPort
        }
    }

    /// Braucht die Kopplung eine Bestätigung am Fernseher („Zulassen“) oder eine PIN?
    var pairing: Pairing {
        switch self {
        case .samsung, .lg: .allowOnTV
        case .sony, .androidTV: .pin
        case .roku, .philips, .demo: .none
        }
    }

    enum Pairing: String, Codable { case none, allowOnTV, pin }

    /// Verrät oder startet die Marke Apps? Sonst entfällt der Bereich „Apps“.
    var hasApps: Bool { [.samsung, .lg, .roku, .androidTV, .demo].contains(self) }
    /// Nimmt die Marke Text vom iPhone an?
    var canType: Bool { self != .sony && self != .philips }
    /// Kann ein Fernseher im Bereitschafts-WLAN wieder eingeschaltet werden? Bei LG und Philips nur ausschalten.
    var canPowerOn: Bool { powerKind != .offOnly }

    /// Schaltet EIN Befehl zwischen Abspielen und Anhalten um? Samsung, LG und Sony kennen dafür zwei getrennte Befehle;
    /// Zapuno weiß nie, was gerade läuft, und zeigt dort darum zwei Tasten.
    var playToggles: Bool { [.roku, .philips, .androidTV, .demo].contains(self) }
    /// Kennt die Marke Befehle zum Zurück- und Vorspulen? Sonst gibt es die beiden Tasten dort nicht.
    var canWind: Bool { TVKey.winds.allSatisfy(knows) }
    private func knows(_ key: TVKey) -> Bool {
        switch self {
        case .samsung: Keymap.samsung(key) != nil
        case .lg: Keymap.lgButton(key) != nil
        case .roku: Keymap.roku(key) != nil
        case .sony: Keymap.sony(key) != nil
        case .philips: Keymap.philips(key) != nil
        case .androidTV: Keymap.androidTV(key) != nil
        case .demo: true
        }
    }
    /// Nennt er auf Nachfrage den laufenden Sender?
    var tellsStation: Bool { [.lg, .sony, .philips, .demo].contains(self) }
    /// Meldet er seine Lautstärke? Dann hält die Ton-Säule den Platz für den Pegel immer frei.
    var tellsVolume: Bool { [.lg, .sony, .philips, .demo].contains(self) }
    /// Farbtasten gibt es überall außer bei Roku.
    var hasColors: Bool { self != .roku }
    /// Nimmt die Marke Ziffern als Sendernummer an? Roku kennt sie nur als Buchstaben für Textfelder:
    /// Dort gibt es weder Ziffern noch Lieblingssender.
    var hasDigits: Bool { self != .roku }

    /// Hilft nach dieser Antwort nur ein neues Koppeln? Samsung und Sony lehnen damit immer die ganze Verbindung ab,
    /// LG nur den einen Befehl.
    func asksPairing(after e: TVError) -> Bool {
        e == .needsPairing || (e == .denied && (self == .samsung || self == .sony))
    }

    /// Steuerbar (Google/Android TV seit Teil 3 über Protokoll v2).
    var supported: Bool { true }
}

/// Taste der Fernbedienung, unabhängig von der Marke.
enum TVKey: String, Codable, CaseIterable, Identifiable {
    case power, up, down, left, right, ok, back, home, menu
    case volumeUp, volumeDown, mute, channelUp, channelDown, source, info
    case play, pause, rewind, forward
    case red, green, yellow, blue
    case digit0, digit1, digit2, digit3, digit4, digit5, digit6, digit7, digit8, digit9
    var id: String { rawValue }

    static let winds: [TVKey] = [.rewind, .forward]
    /// Farbtasten (Videotext, Mediatheken/HbbTV). Roku hat keine.
    static let colors: [TVKey] = [.red, .green, .yellow, .blue]
    static let digits: [TVKey] = [.digit0, .digit1, .digit2, .digit3, .digit4, .digit5, .digit6, .digit7, .digit8, .digit9]
    static func digit(_ n: Int) -> TVKey { digits[max(0, min(9, n))] }

    /// Wird die Taste beim Festhalten wiederholt (Lautstärke, Pfeile)?
    var repeats: Bool { [.volumeUp, .volumeDown, .up, .down, .left, .right, .channelUp, .channelDown].contains(self) }
}

/// Ein gekoppelter oder gefundener Fernseher. Nur auf dem Gerät gespeichert; der Kopplungs-Schlüssel liegt im Schlüsselbund.
struct TVDevice: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String            // vom Nutzer, z. B. „Wohnzimmer“
    var brand: TVBrand
    var host: String            // IP im eigenen WLAN
    var model: String = ""      // z. B. „OLED65C3“
    var year: Int? = nil
    var lastSeen: Date? = nil
    /// Wie sich der Fernseher selbst meldet: feste Kennung (falls er eine verrät) und sein eigener Name.
    /// Daran erkennt Zapuno ihn wieder, wenn der Router ihm eine neue Adresse gegeben hat.
    var serial: String? = nil
    var ownName: String? = nil

    /// Marke, Modell, Baujahr.
    var details: [String] { [brand.name, model, year.map(String.init) ?? ""].filter { !$0.isEmpty } }
    /// Größte Schrift: ohne die Modellnummer, sie steht dann im Menü.
    var brief: [String] { [brand.name, year.map(String.init) ?? ""].filter { !$0.isEmpty } }
}

/// Fehler beim Steuern, immer mit Klartext-Schritt (SOLL V2).
enum TVError: Error, Equatable {
    case noTV                  // noch kein Fernseher gespeichert
    case notReachable          // Fernseher antwortet nicht (aus, Tiefschlaf, anderes WLAN)
    case denied                // am Fernseher abgelehnt
    case needsPairing          // noch nicht gekoppelt / Schlüssel abgelaufen
    case unsupportedKey        // Marke kennt die Taste nicht
    case unsupportedModel      // Marke ja, aber dieses Gerät verlangt eine Kopplung, die Zapuno nicht kann
    case noField               // Google TV: am Fernseher ist kein Eingabefeld offen
    case powerOff              // ausgeschaltet und nicht erreichbar: Einschalten geht nicht
    case timeout
    case protocolError(String)
}
