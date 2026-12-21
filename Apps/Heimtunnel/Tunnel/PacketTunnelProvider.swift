import NetworkExtension
import WireGuardKit
import os

/// Packet-Tunnel-Erweiterung „HeimtunnelTunnel“: baut den WireGuard-Tunnel zum eigenen Router (z. B. FRITZ!Box ab FRITZ!OS 7.50).
/// Die Konfiguration (wg-quick-Text mit privatem Schlüssel) liegt im Schlüsselbund; das Protokoll trägt nur den persistenten Verweis.
/// Es gibt keinen Homevia-Server: die Pakete gehen direkt vom iPhone zum Router des Nutzers.
final class PacketTunnelProvider: NEPacketTunnelProvider {
    private let log = Logger(subsystem: "com.nielspiter.heimtunnel.tunnel", category: "wireguard")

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
        case .success(let k): konfig = k
        case .failure: completionHandler(TunnelStartFehler.ungueltig); return
        }
        guard let tunnelKonfig = WireGuardUebersetzung.tunnelKonfiguration(konfig, name: proto.serverAddress) else {
            completionHandler(TunnelStartFehler.ungueltig)
            return
        }
        adapter.start(tunnelConfiguration: tunnelKonfig) { [weak self] fehler in
            if let fehler {
                self?.log.error("Start fehlgeschlagen: \(String(describing: fehler), privacy: .public)")
                completionHandler(TunnelStartFehler.start)
            } else {
                // Beginn festhalten: Das Tagebuch kennt so auch Verbindungen, die bei beendeter App entstehen.
                VerbindungsProtokoll.sichern(VerbindungsProtokoll.gestartet(
                    VerbindungsProtokoll.laden(), jetzt: Date(), zuhauseID: proto.providerConfiguration?["id"] as? String,
                    vonHand: (options?["vonHand"] as? NSNumber)?.boolValue ?? false))
                completionHandler(nil)
            }
        }
    }

    override func stopTunnel(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
        VerbindungsProtokoll.sichern(VerbindungsProtokoll.beendet(VerbindungsProtokoll.laden(), jetzt: Date()))
        adapter.stop { _ in completionHandler() }
    }

    /// Die App fragt so nach den Laufzeitwerten (übertragene Bytes, letzter Handshake) – für das Tagebuch.
    override func handleAppMessage(_ messageData: Data, completionHandler: ((Data?) -> Void)?) {
        adapter.getRuntimeConfiguration { wert in
            completionHandler?(wert.flatMap { $0.data(using: .utf8) })
        }
    }
}

enum TunnelStartFehler: Int, Error {
    case keineKonfiguration = 1, schluesselbund, ungueltig, start
}
