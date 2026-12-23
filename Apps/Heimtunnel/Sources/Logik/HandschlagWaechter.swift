import Foundation

/// Was WireGuard gerade sagt (Antwort auf „get“): Wann hat das Zuhause zuletzt geantwortet, wie viel ging hin und her?
struct WireGuardStand: Equatable {
    /// Letzter gelungener Handschlag. WireGuard zählt ihn erst, wenn die Gegenstelle mit dem richtigen Schlüssel geantwortet hat.
    var handschlag: Date?
    var empfangen: UInt64
    var gesendet: UInt64

    init(handschlag: Date?, empfangen: UInt64, gesendet: UInt64) {
        self.handschlag = handschlag; self.empfangen = empfangen; self.gesendet = gesendet
    }

    /// Liest „schluessel=wert“-Zeilen. Mehrere Gegenstellen: Bytes zusammen, vom Handschlag der jüngste.
    init(_ text: String) {
        var sekunden: Double = 0
        empfangen = 0
        gesendet = 0
        for zeile in text.split(separator: "\n") {
            let teile = zeile.split(separator: "=", maxSplits: 1)
            guard teile.count == 2 else { continue }
            switch teile[0] {
            case "last_handshake_time_sec": sekunden = max(sekunden, Double(teile[1]) ?? 0)
            case "rx_bytes": empfangen += UInt64(teile[1]) ?? 0
            case "tx_bytes": gesendet += UInt64(teile[1]) ?? 0
            default: break
            }
        }
        handschlag = sekunden > 0 ? Date(timeIntervalSince1970: sekunden) : nil
    }
}

/// Entscheidet, ob der WireGuard-Tunnel wirklich steht. WireGuard selbst kennt kein „verbunden“: Es schickt los und schweigt, wenn niemand
/// antwortet. Regeln:
/// - **Aufbau:** „steht“ erst nach einem belegten Handschlag. Kommt in 15 s keiner, ist der Versuch gescheitert.
/// - **Ruhe ist kein Fehler:** Ohne Verkehr schweigt WireGuard, der letzte Handschlag kann Stunden her sein. Das Alter allein zählt deshalb
///   nie. Abgerissen ist der Tunnel erst, wenn mehrere Pakete hinausgingen (mehr als 750 Byte, das sind bei ruhender Leitung mindestens vier
///   Anklopfversuche) und 25 s lang gar nichts zurückkam. Ein lebendes Zuhause bestätigt spätestens nach 10 s.
/// - **Schlaf:** Lag zwischen zwei Blicken eine Pause, beginnt das Warten neu.
/// - **Wieder da:** Sobald etwas zurückkommt, steht der Tunnel wieder.
struct HandschlagWaechter {
    enum Lage: Equatable { case aufbau, steht, abgerissen, gescheitert }

    static let aufbauFrist: TimeInterval = 15
    static let antwortFrist: TimeInterval = 25
    static let genugGesendet: UInt64 = 750
    /// Länger als das zwischen zwei Blicken heißt: Das iPhone hat geschlafen.
    static let schlaf: TimeInterval = 20

    private(set) var lage: Lage = .aufbau
    /// Wann das Zuhause zuletzt etwas geschickt hat, soweit gesehen.
    private(set) var letzteAntwort: Date?
    private let beginn: Date
    private var vorher: WireGuardStand?
    private var letzterBlick: Date?
    /// Seit wann und ab welchem Zählerstand eine Antwort aussteht.
    private var wartet: (seit: Date, ab: UInt64)?
    /// So oft hintereinander ohne Auskunft (kein Netz: WireGuard ist dann angehalten).
    private var stumm = 0

    init(beginn: Date) { self.beginn = beginn }

    /// Ein Blick auf den Tunnel. `stand` nil: WireGuard ist angehalten, weil das iPhone kein Netz hat.
    @discardableResult
    mutating func blick(_ stand: WireGuardStand?, jetzt: Date) -> Lage {
        defer { letzterBlick = jetzt }
        switch lage {
        case .gescheitert:
            break
        case .aufbau:
            if let stand, stand.handschlag != nil {
                vorher = stand
                letzteAntwort = jetzt
                lage = .steht
            } else if jetzt.timeIntervalSince(beginn) >= Self.aufbauFrist {
                lage = .gescheitert
            }
        case .steht, .abgerissen:
            weiter(stand, jetzt: jetzt)
        }
        return lage
    }

    private mutating func weiter(_ stand: WireGuardStand?, jetzt: Date) {
        guard let stand else {
            stumm += 1
            wartet = nil
            if stumm >= 2 { lage = .abgerissen }
            return
        }
        stumm = 0
        var alt = vorher ?? stand
        // Nach einem Netzwechsel startet WireGuard neu und zählt wieder ab null.
        if stand.empfangen < alt.empfangen || stand.gesendet < alt.gesendet { alt = WireGuardStand(handschlag: nil, empfangen: 0, gesendet: 0) }
        vorher = stand
        guard stand.handschlag != nil else {
            // Neu gestartet und noch ohne Antwort: Es gibt gerade keinen Tunnel.
            wartet = nil
            lage = .abgerissen
            return
        }
        if stand.empfangen > alt.empfangen || stand.handschlag != alt.handschlag {
            letzteAntwort = jetzt
            wartet = nil
            lage = .steht
            return
        }
        if let letzterBlick, jetzt.timeIntervalSince(letzterBlick) > Self.schlaf { wartet = nil }
        if wartet == nil, stand.gesendet > alt.gesendet { wartet = (seit: jetzt, ab: alt.gesendet) }
        if let wartet, jetzt.timeIntervalSince(wartet.seit) >= Self.antwortFrist, stand.gesendet - wartet.ab > Self.genugGesendet {
            lage = .abgerissen
        }
    }
}

/// Warum die Erweiterung den Tunnel nicht aufbauen konnte. App und Erweiterung kennen dieselben Nummern.
enum TunnelStartFehler: Int, Error, CustomNSError {
    case keineKonfiguration = 1, schluesselbund, ungueltig, start, keineAntwort, adresse, abgebrochen

    static let errorDomain = "HomeviaTunnel"
    var errorCode: Int { rawValue }

    /// Satz für den Nutzer; nil: selbst abgebrochen, nichts zu melden.
    var textKey: String? {
        switch self {
        case .keineKonfiguration, .schluesselbund, .ungueltig: return "error.config.invalid"
        case .start: return "error.connection.failed"
        case .keineAntwort: return "error.server.noanswer"
        case .adresse: return "error.server.notfound"
        case .abgebrochen: return nil
        }
    }
}

/// Der letzte Startfehler liegt zusätzlich in der gemeinsamen Ablage: iOS reicht Fehler der Erweiterung nicht immer unverändert an die App.
extension TunnelStartFehler {
    private struct Zettel: Codable {
        let nummer: Int
        let zeit: Date
    }
    private static let konto = "letzterstartfehler"

    func merken(jetzt: Date = Date()) {
        guard let data = try? JSONEncoder().encode(Zettel(nummer: rawValue, zeit: jetzt)) else { return }
        VerbindungsProtokoll.ablegen(data, konto: Self.konto)
    }

    /// Der Fehler von eben; ältere gehören zu einem früheren Versuch.
    static func gemerkt(jetzt: Date = Date()) -> TunnelStartFehler? {
        guard let zettel = VerbindungsProtokoll.daten(konto).flatMap({ try? JSONDecoder().decode(Zettel.self, from: $0) }),
              abs(jetzt.timeIntervalSince(zettel.zeit)) < 30 else { return nil }
        return TunnelStartFehler(rawValue: zettel.nummer)
    }
}
