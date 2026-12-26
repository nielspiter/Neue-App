import Network
import NetworkExtension
import WireGuardKit
import os

/// Packet-Tunnel-Erweiterung „HeimtunnelTunnel“: baut den WireGuard-Tunnel zum eigenen Router (z. B. FRITZ!Box ab FRITZ!OS 7.50).
/// Die Konfiguration (wg-quick-Text mit privatem Schlüssel) liegt im Schlüsselbund; das Protokoll trägt nur den persistenten Verweis.
/// Es gibt keinen Homevia-Server: die Pakete gehen direkt vom iPhone zum Router des Nutzers.
/// „Verbunden“ meldet sie iOS erst nach einem belegten Handschlag (`HandschlagWaechter`); reißt die Antwort ab, meldet sie `reasserting`,
/// und iOS, App und Einstellungen zeigen „Verbindet …“ statt „Verbunden“. Bleibt das 60 s so, gibt sie den Tunnel auf: Das Internet ist wieder
/// frei, und der Auto-Schutz versucht es mit frisch gesuchter Adresse und wachsenden Abständen neu (`Versuchspause`).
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
    private var notbremse = false
    /// Der Auto-Schutz startet den Tunnel von selbst, und ob auch im Mobilfunk.
    private var automatisch = true
    private var auchMobil = true
    /// Kennung des Netzes beim Start.
    private var netz = ""

    private lazy var adapter: WireGuardAdapter = {
        WireGuardAdapter(with: self) { [weak self] stufe, nachricht in
            switch stufe {
            // Kann Name und Adresse des Routers enthalten: nie offen ins Systemprotokoll.
            case .error: self?.log.error("\(nachricht, privacy: .private)")
            default: self?.log.debug("\(nachricht, privacy: .private)")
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
        let bremse = proto.includeAllNetworks
        // Ohne Auto-Schutz startet nur ein Mensch (Schalter in den iOS-Einstellungen): Da gibt es keine Pause. Ältere Einträge kennen den
        // Merker nicht, dort gilt die Pause wie bisher.
        let automatisch = (proto.providerConfiguration?[Versuchspause.autoMerker] as? NSNumber)?.boolValue ?? true
        let auchMobil = (proto.providerConfiguration?[Ausfallmeldung.mobilMerker] as? NSNumber)?.boolValue ?? true
        schlange.async {
            self.zuhauseID = id
            self.vonHand = hand
            self.notbremse = bremse
            self.automatisch = automatisch
            self.auchMobil = auchMobil
            self.antwort = completionHandler
            self.netzLesen { [weak self] kennung in
                // Inzwischen abgebrochen: nichts mehr starten.
                guard let self, self.antwort != nil else { return }
                self.netz = kennung
                let pause = Versuchspause.laden()
                if Versuchspause.ablehnen(pause, netz: kennung, vonHand: hand, notbremse: bremse, automatisch: automatisch, jetzt: Date()) {
                    self.antworten(pause?.anmeldung == true ? .anmeldung : .pause)
                } else {
                    self.starten(tunnelKonfig)
                }
            }
        }
    }

    /// Kennung des jetzigen Netzes, höchstens eine halbe Sekunde lang gesucht. Antwortet genau einmal, auf `schlange`.
    private func netzLesen(_ fertig: @escaping (String) -> Void) {
        pfadLesen { fertig($0.map(NetzKennung.aus) ?? "") }
    }

    private func pfadLesen(_ fertig: @escaping (Network.NWPath?) -> Void) {
        let monitor = NWPathMonitor(), einmal = Einmal(fertig)
        monitor.pathUpdateHandler = { einmal.antworten($0) }
        monitor.start(queue: schlange)
        schlange.asyncAfter(deadline: .now() + 0.5) {
            monitor.cancel()
            einmal.antworten(nil)
        }
    }

    /// Gibt die erste Antwort weiter, alle weiteren verfallen. Nur auf `schlange` benutzt.
    private final class Einmal: @unchecked Sendable {
        private var fertig: ((Network.NWPath?) -> Void)?
        init(_ fertig: @escaping (Network.NWPath?) -> Void) { self.fertig = fertig }
        func antworten(_ pfad: Network.NWPath?) {
            let f = fertig
            fertig = nil
            f?(pfad)
        }
    }

    private func starten(_ tunnelKonfig: TunnelConfiguration) {
        adapter.start(tunnelConfiguration: tunnelKonfig) { [weak self] fehler in
            guard let self else { return }
            self.schlange.async {
                if let fehler {
                    self.log.error("Start fehlgeschlagen: \(String(describing: fehler), privacy: .private)")
                    self.fehlversuchMerken(stand: 0)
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
                Ausfallmeldung.beendet(.getrennt, angehalten: false)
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
        if w.sollAufgeben {
            aufgeben(w)
            return
        }
        guard neu != vorher else { return }
        switch (vorher, neu) {
        case (.aufbau, .steht):
            // Beginn festhalten: Das Tagebuch kennt so auch Verbindungen, die bei beendeter App entstehen.
            VerbindungsProtokoll.sichern(VerbindungsProtokoll.gestartet(VerbindungsProtokoll.laden(), jetzt: Date(), zuhauseID: zuhauseID, vonHand: vonHand))
            // Der Ausfall ist vorbei: Die Mitteilung stimmt nicht mehr.
            Ausfallmeldung.vergessen()
            antworten(nil)
            taktSetzen(5)
        case (_, .gescheitert):
            log.error("Kein Handschlag: Das Zuhause antwortet nicht.")
            takt?.cancel()
            takt = nil
            waechter = nil
            fehlversuchMerken(stand: 0)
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

    /// 60 s ohne Antwort, obwohl Netz da ist: Tunnel ab, damit das Internet wieder geht. Mit Notbremse hält iOS es weiter an, wo der
    /// Auto-Schutz greift; überall sonst surft das iPhone jetzt ohne Schutz, und das sagt die Mitteilung.
    private func aufgeben(_ w: HandschlagWaechter) {
        log.error("Zuhause antwortet seit einer Minute nicht: Tunnel beendet.")
        takt?.cancel()
        takt = nil
        waechter = nil
        VerbindungsProtokoll.sichern(VerbindungsProtokoll.beendet(VerbindungsProtokoll.laden(), jetzt: w.letzteAntwort ?? Date()))
        // Es zählt, was jetzt eingeschaltet ist. Ohne Merkzettel (die App war seit dem Update nicht offen) gilt der Stand vom Start.
        let schalter = Ausfallmeldung.schalter ?? Ausfallmeldung.Schalter(notbremse: notbremse, automatisch: automatisch, auchMobil: auchMobil)
        notbremse = schalter.notbremse
        fehlversuchMerken(stand: w.standDauer)
        guard schalter.notbremse else { return melden(angehalten: false) }
        pfadLesen { [weak self] pfad in
            guard let self else { return }
            let netz = pfad.map { NetzArt.aus($0) } ?? NetzArt.aus(geraete: NetzArt.geraeteMitAdresse())
            self.melden(angehalten: Ausfallmeldung.haeltAn(schalter, netz: netz))
        }
    }

    private func melden(angehalten: Bool) {
        Ausfallmeldung.beendet(.aufgegeben, angehalten: angehalten)
        adapter.stop { [weak self] _ in
            guard let self else { return }
            self.schlange.async {
                TunnelStartFehler.keineAntwort.merken()
                self.cancelTunnelWithError(TunnelStartFehler.keineAntwort)
            }
        }
    }

    private func fehlversuchMerken(stand: TimeInterval) {
        guard !notbremse else { return }
        Versuchspause.nachFehlversuch(Versuchspause.laden(), netz: netz, stand: stand, jetzt: Date()).sichern()
    }

    private func antworten(_ fehler: TunnelStartFehler?) {
        guard let a = antwort else { return }
        antwort = nil
        fehler?.merken()
        a(fehler)
    }
}
