import Foundation
import Network
import NetworkExtension

/// Misst auf dem Gerät, was die reine `WLANBewertung` braucht: WLAN-Name und Verschlüsselung, Anmeldeseite, Zuhause.
/// Es werden keine Daten gesammelt oder an uns geschickt; die Anfragen gehen nur an Apples Prüfseite und an das eigene Zuhause.
enum WLANPruefung {
    struct AktuellesWLAN: Equatable {
        let name: String
        let sicherheit: WLANSicherheit
    }

    /// Name und Verschlüsselung des verbundenen WLANs. iOS gibt sie nur heraus, wenn die App ein VPN eingerichtet hat
    /// (oder Standortzugriff hätte, den Heimtunnel nicht anfragt). Sonst `nil`.
    static func aktuellesWLAN() async -> AktuellesWLAN? {
        await withCheckedContinuation { (fortsetzung: CheckedContinuation<AktuellesWLAN?, Never>) in
            NEHotspotNetwork.fetchCurrent { netz in
                guard let netz else {
                    fortsetzung.resume(returning: nil)
                    return
                }
                let art = WLANPruefung.sicherheit(rohwert: netz.securityType.rawValue)
                fortsetzung.resume(returning: AktuellesWLAN(name: netz.ssid, sicherheit: art))
            }
        }
    }

    /// Rohwerte von `NEHotspotNetworkSecurityType` (iOS 15): 0 offen, 1 WEP, 2 Personal (WPA/WPA2/WPA3), 3 Enterprise, 4 unbekannt.
    static func sicherheit(rohwert: Int) -> WLANSicherheit {
        switch rohwert {
        case 0: return .offen
        case 1: return .wep
        case 2: return .wpaPersonal
        case 3: return .wpaEnterprise
        default: return .unbekannt
        }
    }

    /// Apples Prüfseite, mit Absicht unverschlüsselt: Nur so kann das WLAN seine Anmeldeseite dazwischenschieben. Dieselbe Adresse öffnet
    /// „Anmeldeseite öffnen“ in Safari.
    static let pruefSeite = URL(string: "http://captive.apple.com/hotspot-detect.html")

    /// Apples Prüfseite abrufen: antwortet sie mit „Success“, ist das Internet frei; sonst steht eine Anmeldeseite davor.
    static func anmeldeseite() async -> AnmeldeseitenBefund {
        guard let url = pruefSeite else { return .keinInternet }
        var anfrage = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalAndRemoteCacheData, timeoutInterval: 6)
        anfrage.httpMethod = "GET"
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 6
        config.timeoutIntervalForResource = 8
        config.waitsForConnectivity = false
        let session = URLSession(configuration: config)
        defer { session.finishTasksAndInvalidate() }
        do {
            let (data, antwort) = try await session.data(for: anfrage)
            let status = (antwort as? HTTPURLResponse)?.statusCode
            return WLANBewertung.deuteAnmeldeseite(status: status ?? 0, inhalt: String(data: data, encoding: .utf8))
        } catch {
            return WLANBewertung.deuteAnmeldeseite(status: nil, inhalt: nil)
        }
    }

    /// Zuhause erreichbar? DNS-Auflösung des MyFRITZ!/DynDNS-Namens, dann kurzer TCP-Versuch auf Port 443.
    /// Der eigentliche Tunnel läuft über UDP 500/4500; das lässt sich vorab nicht prüfen.
    static func zuhause(_ adresse: String?) async -> ZuhauseBefund {
        guard let adresse, !adresse.isEmpty else { return .nichtGeprueft }
        let host = HomeTunnel.bereinigteAdresse(adresse)
        let gefunden = await Task.detached(priority: .userInitiated) { WLANPruefung.namenAufloesen(host) }.value
        guard gefunden else { return .nichtGefunden }
        let antwortet = await tcpVersuch(host: host, port: 443, sekunden: 4)
        return antwortet ? .erreichbar : .adresseGefunden
    }

    /// Blockierende DNS-Abfrage (nur im Hintergrund aufrufen).
    static func namenAufloesen(_ host: String) -> Bool {
        var hints = addrinfo()
        hints.ai_socktype = SOCK_STREAM
        var ergebnis: UnsafeMutablePointer<addrinfo>?
        let rc = getaddrinfo(host, nil, &hints, &ergebnis)
        if let ergebnis { freeaddrinfo(ergebnis) }
        return rc == 0
    }

    static func tcpVersuch(host: String, port: UInt16, sekunden: Double) async -> Bool {
        guard let nwPort = NWEndpoint.Port(rawValue: port) else { return false }
        return await withCheckedContinuation { (fortsetzung: CheckedContinuation<Bool, Never>) in
            let verbindung = NWConnection(host: NWEndpoint.Host(host), port: nwPort, using: .tcp)
            let einmal = EinmalAntwort(fortsetzung)
            let queue = DispatchQueue(label: "heimtunnel.tcp")
            verbindung.stateUpdateHandler = { zustand in
                switch zustand {
                case .ready:
                    einmal.antworten(true)
                    verbindung.cancel()
                case .failed, .waiting:
                    einmal.antworten(false)
                    verbindung.cancel()
                default:
                    break
                }
            }
            verbindung.start(queue: queue)
            queue.asyncAfter(deadline: .now() + sekunden) {
                einmal.antworten(false)
                verbindung.cancel()
            }
        }
    }

    /// Alles zusammen: misst und gibt den Befund für die Bewertung zurück.
    static func pruefen(zuhauseAdresse: String?, einstellungen: AutoSchutzEinstellungen) async -> WLANBefund {
        async let wlan = aktuellesWLAN()
        async let portal = anmeldeseite()
        async let heim = zuhause(zuhauseAdresse)
        let w = await wlan
        let p = await portal
        let h = await heim
        return WLANBefund(name: w?.name,
                          sicherheit: w?.sicherheit ?? .unbekannt,
                          anmeldeseite: p,
                          zuhause: h,
                          vertraut: einstellungen.istVertraut(w?.name))
    }
}

/// Gibt eine Antwort genau einmal weiter (Netz-Rückrufe können mehrfach kommen).
private final class EinmalAntwort: @unchecked Sendable {
    private let lock = NSLock()
    private var fortsetzung: CheckedContinuation<Bool, Never>?

    init(_ fortsetzung: CheckedContinuation<Bool, Never>) {
        self.fortsetzung = fortsetzung
    }

    func antworten(_ wert: Bool) {
        lock.lock()
        let f = fortsetzung
        fortsetzung = nil
        lock.unlock()
        f?.resume(returning: wert)
    }
}
