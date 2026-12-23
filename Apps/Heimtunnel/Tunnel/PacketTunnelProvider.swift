import NetworkExtension
import WireGuardKit
import os

/// Packet-Tunnel-Erweiterung „HeimtunnelTunnel“: baut den WireGuard-Tunnel zum eigenen Router (z. B. FRITZ!Box ab FRITZ!OS 7.50).
/// Die Konfiguration (wg-quick-Text mit privatem Schlüssel) liegt im Schlüsselbund; das Protokoll trägt nur den persistenten Verweis.
/// Es gibt keinen Homevia-Server: die Pakete gehen direkt vom iPhone zum Router des Nutzers.
/// „Verbunden“ meldet sie iOS erst nach einem belegten Handschlag (`HandschlagWaechter`); reißt die Antwort ab, meldet sie `reasserting`,
/// und iOS, App und Einstellungen zeigen „Verbindet …“ statt „Verbunden“.
final class PacketTunnelProvider: NEPacketTunnelProvider {
    private let log = Logger(subsystem: "com.nielspiter.heimtunnel.tunnel", category: "wireguard")

    /// Alles, was den Wächter betrifft, läuft hier nacheinander.
    private let schlange = DispatchQueue(label: "com.nielspiter.heimtunnel.waechter")
    private var waechter: HandschlagWaechter?
    private var takt: DispatchSourceTimer?
    /// Antwort an iOS, solange der Aufbau läuft. Wird genau einmal gegeben.
    private var antwort: ((Error?) -> Void)?
    private var zuhauseID: String?
    private var vonHand = false

    private lazy var adapter: WireGuardAdapter = {
        WireGuardAdapter(with: self) { [weak self] stufe, nachricht in
            switch stufe {
            case .error: self?.log.error("\(nachricht, privacy: .public)")
            default: self?.log.debug("\(nachricht, privacy: .public)")
            }
        }
    }()

    override func startTunnel(options: [String: NSObject]?, completionHandler: @escaping (Error?) -> Void) {
        guard let proto = protocolConfiguration as? NETunnelProviderProtocol else {
            completionHandler(TunnelStartFehler.keineKonfiguration)
            return
        }
        guard let text = TunnelSchluesselbund.text(persistentRef: proto.passwordReference) else {
            completionHandler(TunnelStartFehler.schluesselbund)
            return
        }
        let konfig: WireGuardKonfig
        switch WireGuardKonfig.lesen(text) {
        // Mit Keepalive klopft WireGuard sofort an, auch wenn noch keine App etwas sendet.
        case .success(let k): konfig = k.mitKeepalive()
        case .failure: completionHandler(TunnelStartFehler.ungueltig); return
        }
        guard let tunnelKonfig = WireGuardUebersetzung.tunnelKonfiguration(konfig, name: proto.serverAddress) else {
            completionHandler(TunnelStartFehler.ungueltig)
            return
        }
        let id = proto.providerConfiguration?["id"] as? String
        let hand = (options?["vonHand"] as? NSNumber)?.boolValue ?? false
        schlange.async {
            self.zuhauseID = id
            self.vonHand = hand
            self.antwort = completionHandler
        }
        adapter.start(tunnelConfiguration: tunnelKonfig) { [weak self] fehler in
            guard let self else { return }
            self.schlange.async {
                if let fehler {
                    self.log.error("Start fehlgeschlagen: \(String(describing: fehler), privacy: .public)")
                    if case .dnsResolution = fehler { self.antworten(TunnelStartFehler.adresse) } else { self.antworten(TunnelStartFehler.start) }
                } else if self.antwort != nil {
                    self.waechter = HandschlagWaechter(beginn: Date())
                    self.taktSetzen(0.5)
                }
            }
        }
    }

    override func stopTunnel(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
        schlange.async {
            self.takt?.cancel()
            self.takt = nil
            if self.antwort != nil {
                self.antworten(TunnelStartFehler.abgebrochen)
            } else if let waechter = self.waechter {
                // War die Leitung schon tot, endete die Verbindung mit der letzten Antwort.
                let ende = waechter.lage == .abgerissen ? waechter.letzteAntwort ?? Date() : Date()
                VerbindungsProtokoll.sichern(VerbindungsProtokoll.beendet(VerbindungsProtokoll.laden(), jetzt: ende))
            }
            self.waechter = nil
            self.adapter.stop { _ in completionHandler() }
        }
    }

    /// Die App fragt so nach den Laufzeitwerten (übertragene Bytes, letzter Handshake) – für das Tagebuch.
    override func handleAppMessage(_ messageData: Data, completionHandler: ((Data?) -> Void)?) {
        adapter.getRuntimeConfiguration { wert in
            completionHandler?(wert.flatMap { $0.data(using: .utf8) })
        }
    }

    // MARK: Wächter (alles auf `schlange`)

    private func taktSetzen(_ sekunden: Double) {
        takt?.cancel()
        let neu = DispatchSource.makeTimerSource(queue: schlange)
        neu.schedule(deadline: .now() + sekunden, repeating: sekunden, leeway: .milliseconds(Int(sekunden * 100)))
        neu.setEventHandler { [weak self] in self?.nachsehen() }
        takt = neu
        neu.resume()
    }

    private func nachsehen() {
        adapter.getRuntimeConfiguration { [weak self] text in
            guard let self else { return }
            self.schlange.async { self.auswerten(text.map { WireGuardStand($0) }) }
        }
    }

    private func auswerten(_ stand: WireGuardStand?) {
        guard var w = waechter else { return }
        let vorher = w.lage, neu = w.blick(stand, jetzt: Date())
        waechter = w
        guard neu != vorher else { return }
        switch (vorher, neu) {
        case (.aufbau, .steht):
            // Beginn festhalten: Das Tagebuch kennt so auch Verbindungen, die bei beendeter App entstehen.
            VerbindungsProtokoll.sichern(VerbindungsProtokoll.gestartet(VerbindungsProtokoll.laden(), jetzt: Date(), zuhauseID: zuhauseID, vonHand: vonHand))
            antworten(nil)
            taktSetzen(5)
        case (_, .gescheitert):
            log.error("Kein Handschlag: Das Zuhause antwortet nicht.")
            takt?.cancel()
            takt = nil
            waechter = nil
            adapter.stop { [weak self] _ in
                guard let self else { return }
                self.schlange.async { self.antworten(TunnelStartFehler.keineAntwort) }
            }
        case (_, .abgerissen):
            log.error("Keine Antwort mehr vom Zuhause.")
            reasserting = true
        case (_, .steht):
            reasserting = false
        default:
            break
        }
    }

    private func antworten(_ fehler: TunnelStartFehler?) {
        guard let a = antwort else { return }
        antwort = nil
        fehler?.merken()
        a(fehler)
    }
}
