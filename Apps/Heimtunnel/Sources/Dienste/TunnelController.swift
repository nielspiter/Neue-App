import Foundation
import NetworkExtension
import UserNotifications

/// Zustand des Tunnels in einfacher Form für die Oberfläche.
enum TunnelZustand: Equatable {
    case nichtEingerichtet, aus, verbindet, verbunden, trennt

    init(_ status: NEVPNStatus) {
        switch status {
        case .invalid: self = .nichtEingerichtet
        case .disconnected: self = .aus
        case .connecting, .reasserting: self = .verbindet
        case .connected: self = .verbunden
        case .disconnecting: self = .trennt
        @unknown default: self = .aus
        }
    }
}

/// Steuert das VPN: Einstellungen schreiben, verbinden, trennen, Zustand beobachten. Kein eigener Server: der Tunnel führt
/// direkt zum Router des Nutzers. IPSec/IKEv2 über das iOS-eigene VPN (`NEVPNManager.shared()`), WireGuard über die
/// eigene Packet-Tunnel-Erweiterung (`NETunnelProviderManager`, eine Unterklasse – Verbinden, Regeln und Status gleich).
@MainActor
final class TunnelController: ObservableObject {
    @Published private(set) var zustand: TunnelZustand = .nichtEingerichtet
    @Published private(set) var verbundenSeit: Date?
    /// Der Tunnel stand schon und antwortet gerade nicht; iOS versucht es weiter (`zustand` ist dann `.verbindet`).
    @Published private(set) var unterbrochen = false
    /// So steht es bei iOS: Aller Verkehr nur durch den Tunnel (Notbremse).
    @Published private(set) var notbremseAktiv = false
    /// Seit wann sie bei iOS an ist. nil: schon immer, oder aus.
    @Published private(set) var bremseSeit: Date? = UserDefaults.standard.object(forKey: TunnelController.bremseSchluessel) as? Date
    /// Gerade gehen neue Einstellungen an iOS.
    @Published private(set) var schreibt = false
    /// Letzter Fehler als Text-Schlüssel (siehe `Fehlertexte`).
    @Published var fehlerKey: String?
    /// Name der Konfiguration in den iOS-Einstellungen; enthält die ID des eingerichteten Zuhauses.
    @Published private(set) var eingerichteteID: UUID?
    /// Zu welchem Zuhause der laufende Tunnel führt. Das ist nicht immer das eingerichtete: Es zählt, was galt, als er begann. nil: keiner da.
    @Published private(set) var laufendeID: UUID?
    /// iOS hat die Regeln des Auto-Schutzes wirklich eingeschaltet. Nur dann darf die App „Auto-Schutz an“ sagen.
    @Published private(set) var regelnAktiv = false
    /// Auto-Schutz nach Trennen von Hand pausiert (bis zum nächsten „Nach Hause tunneln“).
    @Published private(set) var autoPausiert = false
    /// Läuft gerade eine Anmeldung beim WLAN? Dann ruhen Teile des Auto-Schutzes (`AnmeldeAusnahme`).
    @Published private(set) var anmeldung: AnmeldeAusnahme? = AnmeldeAusnahme.laden()
    /// Ende einer Pause mit Zeitwahl (nil = bis zum nächsten „Nach Hause tunneln“).
    @Published private(set) var pauseBis: Date? = UserDefaults.standard.object(forKey: AutoPause.speicherSchluessel) as? Date

    /// Bei stehendem WireGuard-Tunnel: Datenmenge und letzter Handschlag. nil: kein Tunnel, iOS-eigenes VPN oder (noch) keine Antwort.
    @Published private(set) var messwerte: WireGuardStand?

    /// Wird für jede beendete Verbindung aufgerufen – für das Tagebuch.
    var beiVerbindungsende: ((VerbindungsEnde) -> Void)?
    /// Eine neue Verbindung steht (Beginn): WLAN-Name und Startart ergänzen, solange sie frisch sind.
    var beiVerbindungsbeginn: ((Date) -> Void)?
    /// Solange die App im Hintergrund war, ist unbekannt, wann eine Verbindung endete.
    var imHintergrund = false
    private var uhr = VerbindungsUhr.laden()

    /// Die gerade eingerichtete Konfiguration: das iOS-eigene VPN oder die WireGuard-Erweiterung.
    private var manager: any VPNKonfiguration
    private let eigenesVPN: any VPNKonfiguration
    /// Nur in Tests gesetzt: statt der WireGuard-Konfiguration bei iOS.
    private let ersatzWireGuard: (() -> (any VPNKonfiguration)?)?
    private let keychain = KeychainStore()
    private let wireGuard = WireGuardVerwaltung()
    private var beobachter: NSObjectProtocol?
    private var geladen = false
    /// iOS hat etwas abgelehnt und ließ sich danach nicht neu lesen: Was in `manager` steht, ist nicht belegt.
    private var veraltet = false
    /// Der letzte Schreib- oder Lesevorgang; der nächste wartet auf ihn.
    private var letzter: Task<Void, Never>?
    /// Beim Öffnen geschrieben und trotzdem anders zurückgelesen: Das noch einmal zu versuchen, änderte nichts.
    private var vergeblich: RegelStand?
    /// Ein von iOS neu begonnener Versuch wird erst gezeigt, wenn er länger als eine Sekunde läuft.
    private var wartetAufVersuch = false
    /// Der laufende Tunnel wird beendet: Was danach beginnt, führt zum eingerichteten Zuhause.
    private var zielAblegen = false
    /// Gerade geht ein anderes Zuhause auf demselben Platz an iOS: Wohin ein Tunnel führt, der jetzt beginnt, ist nicht belegt. Er bleibt ohne Namen,
    /// bis es feststeht.
    private var zielUngewiss = false
    /// Das Zuhause, das die Einrichtung bei iOS belegt.
    private var belegteID: UUID? { zielUngewiss ? nil : eingerichteteID }
    /// Zählt jedes „Trennen“ gleich beim Tipp: Ein Neubeginn, der davor begann, startet dann nicht mehr.
    private(set) var trennStand = 0
    /// Zählt, wie oft ein Fehler vergessen wurde: Eine Antwort von iOS auf einen Versuch davor zählt dann nicht mehr.
    private var fehlerStand = 0
    /// Wohin der laufende oder letzte Versuch führt: Sein Fehler gehört diesem Zuhause.
    private(set) var versuchID: UUID?
    /// Während eines Versuchs dorthin wurde ein anderes Zuhause gewählt: Scheitert er, steht der Fehler nicht beim neuen.
    private var abgewaehltID: UUID?
    /// Dieses Zuhause hat in der App einen neuen Zugang, bei iOS steht noch der alte: vor dem nächsten Verbinden schreiben. Überlebt den Neustart.
    private(set) var zugangOffen: UUID? = UserDefaults.standard.string(forKey: TunnelController.zugangSchluessel).flatMap(UUID.init(uuidString:))
    static let zugangSchluessel = "heimtunnel.zugangOffen"

    /// Nur für Bildschirmfotos (`-demoVerbunden YES`): zeigt den verbundenen Zustand, ohne zu verbinden.
    private let demoVerbunden = UserDefaults.standard.bool(forKey: "demoVerbunden")
    /// Weitere Belegbilder: `-demoZustand verbindet | unterbrochen | still | keinnetz | notbremse | fehler | mobilfunk | anmeldeseite |
    /// wartet | ausgesetzt | hotel | bescheid | wireguard | autoaus | pause`.
    private let demoZustand = UserDefaults.standard.string(forKey: "demoZustand")
    private let beispiel = UserDefaults.standard.bool(forKey: "seedDemo")

    init(eigenesVPN: (any VPNKonfiguration)? = nil, wireGuard ersatz: (() -> (any VPNKonfiguration)?)? = nil) {
        let eigenes: any VPNKonfiguration = eigenesVPN ?? NEVPNManager.shared()
        self.eigenesVPN = eigenes
        manager = eigenes
        ersatzWireGuard = ersatz
        if demoVerbunden {
            zustand = .verbunden
            verbundenSeit = Date(timeIntervalSinceNow: -42 * 60)
            if demoZustand == "wireguard" {
                messwerte = WireGuardStand(handschlag: Date(timeIntervalSinceNow: -60), empfangen: 148_200_000, gesendet: 21_400_000)
            }
        }
        if demoZustand == "verbindet" { zustand = .verbindet }
        if ["unterbrochen", "still", "keinnetz", "notbremse"].contains(demoZustand) { zustand = .verbindet; unterbrochen = true }
        if ["notbremse", "hotel", "wireguard", "autoaus", "pause"].contains(demoZustand) { notbremseAktiv = true }
        if demoZustand == "pause" { autoPausiert = true }
        if demoZustand == "kennwort" { fehlerKey = "error.auth" }
        if ["fehler", "anmeldeseite", "wartet", "hotel", "mobilfunk"].contains(demoZustand) { fehlerKey = "error.server.noanswer" }
        if demoZustand == "ausgesetzt" { anmeldung = AnmeldeAusnahme(wlan: "Café Hawelka", jetzt: Date(), notbremse: true) }
        if demoZustand == "wireguard" { bescheidAn = true }
        if beispiel {
            // Ohne Plus gibt es keine Regeln: Sonst stünde „in iOS noch an“ da.
            regelnAktiv = UserDefaults.standard.bool(forKey: "plus") && demoZustand != "autoaus" && demoZustand != "pause"
            if zustand == .nichtEingerichtet { zustand = .aus }
        }
        beobachter = NotificationCenter.default.addObserver(forName: .NEVPNStatusDidChange, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.statusUebernehmen() }
        }
    }

    // MARK: Laden und Speichern

    /// Alles, was die Konfiguration bei iOS liest oder schreibt, läuft nacheinander: Zwei schnelle Schalter schreiben nie gleichzeitig, und
    /// keiner hält den halb fertigen Stand des anderen für den echten. Was hier drin läuft, darf sich nicht selbst noch einmal anstellen.
    private func nacheinander<Wert: Sendable>(_ tun: @escaping @MainActor () async -> Wert) async -> Wert {
        let vorher = letzter
        let jetzt = Task { @MainActor in
            await vorher?.value
            return await tun()
        }
        letzter = Task { _ = await jetzt.value }
        return await jetzt.value
    }

    private func ladenRoh() async throws { try await manager.vonIOSLaden() }

    private func speichernRoh() async throws { try await manager.anIOSGeben() }

    private func aktivesWireGuard() async throws -> (any VPNKonfiguration)? {
        if let ersatzWireGuard { return ersatzWireGuard() }
        return try await wireGuard.eingeschaltet()
    }

    /// Was bei iOS wirklich steht.
    private func standLesen() async throws {
        // Ist eine WireGuard-Konfiguration von Homevia eingeschaltet, gilt sie; sonst das iOS-eigene VPN.
        // Erst fertig lesen, dann gelten lassen: Sonst bekäme ein Tunnel der neuen Einrichtung noch den Namen der alten.
        let neuer = try await aktivesWireGuard() ?? eigenesVPN
        try await neuer.vonIOSLaden()
        manager = neuer
        geladen = true
        veraltet = false
        let vorher = eingerichteteID
        eingerichteteID = KonfigName.id(aus: manager.localizedDescription)
        // In den iOS-Einstellungen wurde ein anderes Zuhause gewählt.
        if vorher != nil, vorher != eingerichteteID { zielAblegen = true }
        // Nach einem Neustart der App: Regeln da, aber aus → der Auto-Schutz ist pausiert.
        pauseAbgleichen(regelnVorhanden: !(manager.onDemandRules ?? []).isEmpty, eingeschaltet: manager.isOnDemandEnabled)
        // iOS kennt noch eine Ausnahme, die App nicht mehr: als abgelaufen merken, dann räumt die nächste Prüfung sie weg.
        if anmeldung == nil, AutoSchutzRegeln.hatAusnahme(manager.onDemandRules) {
            anmeldungSetzen(AnmeldeAusnahme(wlan: nil, jetzt: .distantPast, notbremse: false))
        }
        regelnLesen()
    }

    /// Vor dem Ändern: nie auf einem Stand aufbauen, den iOS abgelehnt hat.
    private func auffrischen() async throws {
        if !geladen || veraltet { try await standLesen() }
    }

    /// iOS hat etwas nicht angenommen. Was die App schon eingetragen hatte, gilt nicht: neu laden, erst dann lesen. Geht auch das nicht,
    /// bleibt stehen, was zuletzt belegt war.
    private func nachFehler(_ fehler: Error) async {
        do {
            try await standLesen()
            statusUebernehmen()
        } catch {
            veraltet = true
        }
        fehlerKey = Fehlertexte.schluessel(fuer: fehler)
    }

    /// Liest die gespeicherte Konfiguration (beim Start und nach Rückkehr in die App).
    func laden() async {
        guard !demoVerbunden, !beispiel else { return }
        await nacheinander { await self.ladenJetzt() }
    }

    private func ladenJetzt() async {
        do {
            try await standLesen()
            statusUebernehmen()
            protokollUebernehmen()
            versuchspauseUebernehmen()
            await bescheidAbgleichen()
        } catch {
            veraltet = true
            fehlerKey = Fehlertexte.schluessel(fuer: error)
        }
    }

    /// Beim Öffnen: Steht bei iOS, was in den Einstellungen steht? Wenn nicht (iOS hatte es abgelehnt), schreibt die App es noch einmal, je
    /// Öffnen höchstens einmal. Das schaltet den Auto-Schutz nie aus und beendet keine Pause; eine laufende Anmeldung und eine andere VPN-App
    /// bleiben unberührt. Nimmt iOS es an und liest es trotzdem anders zurück, lässt die App es dabei: sonst schriebe sie bei jedem Öffnen.
    func abgleichen(_ home: HomeTunnel, autoSchutz e: AutoSchutzEinstellungen) async {
        guard !demoVerbunden, !beispiel else { return }
        let stand = trennStand
        await nacheinander { () -> Void in
            // Der laufende Tunnel führt noch zur alten Adresse: Er beginnt neu, wie nach dem Ändern selbst.
            if await self.abgleichenJetzt(home, e) { await self.neuVerbindenJetzt(e, pauseBleibt: true, seit: stand) }
        }
    }

    /// Wahr, wenn ein neuer Zugang bei iOS ankam, während der Tunnel dorthin noch mit dem alten läuft.
    private func abgleichenJetzt(_ home: HomeTunnel, _ e: AutoSchutzEinstellungen) async -> Bool {
        guard e.aktiv, geladen, !veraltet, anmeldung == nil, eingerichteteID == home.id, manager.isEnabled else { return false }
        let zugangNeu = zugangOffen == home.id
        let soll = RegelStand(e, nurHeimnetz: home.nurHeimnetz == true)
        guard zugangNeu || (beiIOS != soll && vergeblich != soll) else { return false }
        let vorher = fehlerKey
        guard await uebernehmenJetzt(home, autoSchutz: e, pausiert: autoPausiert) else { return false }
        if fehlerKey == nil { fehlerKey = vorher }
        vergeblich = beiIOS == soll ? nil : soll
        return zugangNeu && laufendeID == home.id && manager.laeuft
    }

    private var beiIOS: RegelStand {
        RegelStand(manager.onDemandRules, bremse: manager.protocolConfiguration?.includeAllNetworks == true)
    }

    // MARK: Einrichten

    /// Schreibt das Zuhause als iOS-VPN. Beim ersten Mal fragt iOS „VPN-Konfiguration hinzufügen?“ (Code/Face ID).
    /// `pausiert`: Die Regeln werden geschrieben, bleiben aber aus, bis die Pause endet. Schreibt alles so, wie es in der App steht: Eine Ausnahme
    /// für eine Anmeldeseite ist danach weg, Notbremse und alle Regeln gelten wieder.
    @discardableResult
    func uebernehmen(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?, pausiert: Bool = false) async -> Bool {
        // Endete die Pause, während dies noch wartete, bleibt sie beendet.
        await nacheinander { await self.uebernehmenJetzt(home, autoSchutz: autoSchutz, pausiert: pausiert && self.autoPausiert) }
    }

    /// Schalter oder Zugang geändert: Eine Pause bleibt eine Pause. Ob gerade eine gilt, entscheidet sich erst, wenn der Vorgang an der Reihe ist:
    /// Wer „Trennen“ tippt und gleich danach einen Schalter umlegt, hat sie da noch nicht.
    @discardableResult
    func uebernehmenPauseBleibt(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?) async -> Bool {
        await nacheinander {
            await self.uebernehmenJetzt(home, autoSchutz: autoSchutz, pausiert: self.autoPausiert && autoSchutz?.aktiv == true)
        }
    }

    enum Uebernahme: Equatable, Sendable {
        case angenommen(pausiert: Bool), abgelehnt
        /// Ein Tunnel steht: iOS bekam nichts.
        case belegt
    }

    /// Steht ein Tunnel, oder stellt iOS einen gerade wieder her? Ein bloßer Versuch, auch der des Auto-Schutzes alle paar Sekunden, zählt nicht:
    /// Da ist noch nichts, das bleiben könnte.
    var stehtEiner: Bool { zustand == .verbunden || (zustand == .verbindet && unterbrochen) || [.connected, .reasserting].contains(manager.iosZustand) }

    /// Ein anderes Zuhause an iOS geben, aber nur, wenn kein Tunnel steht: iOS hat für alle nur einen Platz, und den braucht der stehende.
    /// Ein Versuch zum vorigen Zuhause endet dabei. Das entscheidet sich erst, wenn der Vorgang an der Reihe ist. Eine Pause bleibt eine Pause.
    func uebernehmenWennFrei(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?) async -> Uebernahme {
        await nacheinander { () -> Uebernahme in
            try? await self.auffrischen()
            guard !self.stehtEiner else { return Uebernahme.belegt }
            let pausiert = self.autoPausiert && autoSchutz?.aktiv == true
            let angenommen = await self.uebernehmenJetzt(home, autoSchutz: autoSchutz, pausiert: pausiert)
            return angenommen ? Uebernahme.angenommen(pausiert: pausiert) : Uebernahme.abgelehnt
        }
    }

    private func uebernehmenJetzt(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?, pausiert: Bool) async -> Bool {
        fehlerKey = nil
        schreibt = true
        defer {
            schreibt = false
            zielUngewiss = false
        }
        let bremseVorher = notbremseAktiv, vorigeID = eingerichteteID, voriger = manager
        do {
            if home.art == .wireGuard {
                // Eigene Erweiterung: Konfiguration liegt schon im Schlüsselbund (AppDaten.anlegenWireGuard).
                manager = try await wireGuard.einrichten(home, autoSchutz: autoSchutz, pausiert: pausiert)
            } else {
                // Mit Auto-Schutz verbindet iOS gleich nach dem Speichern. Bis hier fertig gelesen ist, gilt weiter die bisherige Einrichtung; teilen
                // sich beide den einen Platz des iOS-eigenen VPN, bekommt ein neuer Tunnel so lange keinen Namen.
                let platz = eigenesVPN
                try await platz.vonIOSLaden()
                guard let p = protokoll(fuer: home) else { return false }
                TunnelVerkehr.aus(autoSchutz, nurHeimnetz: home.nurHeimnetz == true).anwenden(auf: p)
                platz.protocolConfiguration = p
                platz.localizedDescription = KonfigName.text(fuer: home)
                platz.isEnabled = true
                let regeln = autoSchutz.map(AutoSchutzRegeln.regeln) ?? []
                platz.onDemandRules = regeln
                platz.isOnDemandEnabled = !regeln.isEmpty && !pausiert
                zielUngewiss = platz === manager && vorigeID != home.id
                try await platz.anIOSGeben()
                // Apple empfiehlt, nach dem Speichern neu zu laden, bevor verbunden wird.
                try await platz.vonIOSLaden()
                manager = platz
            }
            geladen = true
            veraltet = false
            eingerichteteID = home.id
            zielUngewiss = false
            // Eine andere Einrichtung: Ihr Tunnel ist ein neuer, auch wenn die App das Ende des vorigen nicht gesehen hat.
            if vorigeID != home.id, voriger !== manager { zielAblegen = true }
            zugangMerken(nil)
            // Ein Tunnel zum vorigen Zuhause endet hier: Sonst liefe er weiter, während bei iOS schon das neue steht.
            if vorigeID != nil, vorigeID != home.id { await aufgeben(voriger) }
            anmeldungSetzen(nil)
            pauseAbgleichen(regelnVorhanden: !(manager.onDemandRules ?? []).isEmpty, eingeschaltet: manager.isOnDemandEnabled)
            regelnLesen()
            bremseMerken(vorher: bremseVorher)
            statusUebernehmen()
            // Der Satz der Mitteilung hängt am Zuhause (nur Heimnetz oder alles).
            await bescheidAbgleichen()
            return true
        } catch {
            await nachFehler(error)
            return false
        }
    }

    /// iOS hat den neuen Zugang dieses Zuhauses nicht angenommen (`nil`: Es steht wieder alles so bei iOS wie in der App).
    func zugangMerken(_ id: UUID?) {
        zugangOffen = id
        if let id { UserDefaults.standard.set(id.uuidString, forKey: Self.zugangSchluessel) } else { UserDefaults.standard.removeObject(forKey: Self.zugangSchluessel) }
    }

    /// Protokoll des iOS-eigenen VPN (nil bei WireGuard – das schreibt `WireGuardVerwaltung`).
    func protokoll(fuer home: HomeTunnel) -> NEVPNProtocol? {
        switch home.art {
        case .fritzIPSec:
            // FRITZ!Box: IPSec (IKEv1) mit Gruppenname, gemeinsamem Schlüssel und Benutzer/Kennwort (XAuth).
            let p = NEVPNProtocolIPSec()
            p.serverAddress = home.serverAdresse
            p.username = home.konto
            p.passwordReference = keychain.persistentRef(home.passwortRef)
            p.authenticationMethod = .sharedSecret
            p.sharedSecretReference = keychain.persistentRef(home.geheimnisRef)
            p.useExtendedAuthentication = true
            p.localIdentifier = home.gruppe
            p.disconnectOnSleep = false
            return p
        case .ikev2:
            let p = NEVPNProtocolIKEv2()
            p.serverAddress = home.serverAdresse
            p.remoteIdentifier = home.gruppe.isEmpty ? home.serverAdresse : home.gruppe
            p.localIdentifier = home.konto
            p.username = home.konto
            p.passwordReference = keychain.persistentRef(home.passwortRef)
            p.authenticationMethod = .none
            p.useExtendedAuthentication = true
            p.disconnectOnSleep = false
            // Apples Vorgabe „medium“ fragt nur alle 10 Minuten, ob das Zuhause noch da ist; „high“ jede Minute, danach 5 Versuche im
            // Abstand von 1 s (developer.apple.com/documentation/networkextension/nevpnikev2deadpeerdetectionrate/high, gelesen 24.12.2026).
            p.deadPeerDetectionRate = .high
            return p
        case .wireGuard:
            return nil
        }
    }

    /// Entfernt die Konfiguration aus den iOS-Einstellungen (z. B. wenn das eingerichtete Zuhause gelöscht wird).
    func entfernen() async { await nacheinander { await self.entfernenJetzt() } }

    /// Das eingerichtete Zuhause ist gelöscht, `naechstes` übernimmt den Auto-Schutz. Eine Pause bleibt eine Pause, mit demselben Ende und der
    /// Mitteilung dazu: Sonst verbände iOS sofort, oder die Notbremse hielte das Internet an, ohne dass es jemand wollte.
    func ersetzen(durch naechstes: HomeTunnel, autoSchutz e: AutoSchutzEinstellungen) async {
        await nacheinander { () -> Void in
            let pausiert = self.autoPausiert && e.aktiv, ende = self.pauseBis
            await self.entfernenJetzt()
            // Auch wenn iOS das Löschen nicht annimmt, kommt das nächste an dieselbe Stelle: Sonst versuchte iOS weiter das gelöschte, dessen
            // Kennwörter es nicht mehr gibt, und mit Notbremse stünde das Internet still. Geht auch das nicht, sagt es der Fehler.
            guard await self.uebernehmenJetzt(naechstes, autoSchutz: e, pausiert: pausiert) else { return }
            // Was iOS zum beendeten Versuch noch nachreicht, gehört zu dem gelöschten Zuhause.
            self.fehlerVergessen()
            guard self.autoPausiert, let ende else { return }
            self.pauseSetzen(ende)
            if ende > Date() { await self.pauseMelden() }
        }
    }

    private func entfernenJetzt() async {
        do {
            try await ladenRoh()
            if manager.laeuft {
                zielAblegen = true
                manager.beenden()
            }
            try await manager.ausIOSEntfernen()
            eingerichteteID = nil
            anmeldungSetzen(nil)
            regelnAktiv = false
            let bremseVorher = notbremseAktiv
            notbremseAktiv = false
            bremseMerken(vorher: bremseVorher)
            pauseAbgleichen(regelnVorhanden: false, eingeschaltet: false)
            manager = eigenesVPN
            veraltet = false
            zugangMerken(nil)
            // Was gelöscht ist, darf auch im Speicher nicht stehen bleiben: Das nächste Schreiben gäbe es iOS sonst zurück.
            try? await ladenRoh()
            statusUebernehmen()
            // Auch was iOS zum beendeten Versuch noch nachreicht, gehört zu dem gelöschten Zuhause.
            fehlerVergessen()
        } catch {
            await nachFehler(error)
        }
    }

    /// Löscht die (nicht eingerichtete) WireGuard-Konfiguration eines entfernten Zuhauses aus den iOS-Einstellungen.
    func wireGuardAufraeumen(_ id: UUID) async { await nacheinander { await self.wireGuardAufraeumenJetzt(id) } }

    private func wireGuardAufraeumenJetzt(_ id: UUID) async {
        do {
            try await wireGuard.entfernen(id)
        } catch {
            fehlerKey = Fehlertexte.schluessel(fuer: error)
        }
    }

    // MARK: Verbinden und Trennen

    /// `pauseBleibt`: Der Tunnel beginnt neu, ohne eine Pause des Auto-Schutzes zu beenden.
    func verbinden(autoSchutz: AutoSchutzEinstellungen?, pauseBleibt: Bool = false) async {
        await nacheinander { await self.verbindenJetzt(autoSchutz, pauseBleibt: pauseBleibt) }
    }

    /// Beendet den Tunnel und wartet, bis er weg ist (höchstens 3 Sekunden). Mit Auto-Schutz beginnt iOS danach von selbst den nächsten.
    private func aufgeben(_ v: any VPNKonfiguration) async {
        guard v.laeuft || v.iosZustand == .disconnecting else { return }
        zielAblegen = true
        v.beenden()
        var trennte = false
        for _ in 0..<30 {
            let z = v.iosZustand
            if z == .disconnected || z == .invalid || (trennte && z != .disconnecting) { break }
            if z == .disconnecting { trennte = true }
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
        statusUebernehmen()
    }

    /// Beendet den laufenden Tunnel, ohne den Auto-Schutz anzuhalten.
    func laufendenBeenden() async { await nacheinander { await self.aufgeben(self.manager) } }

    private func verbindenJetzt(_ autoSchutz: AutoSchutzEinstellungen?, pauseBleibt: Bool) async {
        fehlerKey = nil
        // Ein Tipp beendet die Pause für die Anmeldung.
        if Versuchspause.laden()?.anmeldung == true { Versuchspause.loeschen() }
        do {
            try await auffrischen()
            // Hat zwischendurch eine andere VPN-App übernommen, ist Homevia abgewählt: wieder wählen.
            if !manager.isEnabled {
                manager.isEnabled = true
                try await speichernRoh()
                try await ladenRoh()
            }
            // Auto-Schutz nach einer Pause von Hand wieder einschalten.
            let bleibtPause = pauseBleibt && autoPausiert
            let sollAuto = !bleibtPause && (autoSchutz.map { !AutoSchutzRegeln.beschreibung($0).isEmpty } ?? false)
            if manager.isOnDemandEnabled != sollAuto {
                manager.onDemandRules = autoSchutz.map(AutoSchutzRegeln.regeln) ?? []
                autoSetzen(sollAuto)
                try await speichernRoh()
                try await ladenRoh()
            }
            if !bleibtPause {
                autoPausiert = false
                pauseSetzen(nil)
            }
            regelnLesen()
            // Steht noch ein Tunnel zu einem anderen Zuhause, täte ein Start nichts.
            if manager.laeuft, laufendeID != nil, laufendeID != eingerichteteID { await aufgeben(manager) }
            try manager.starten()
        } catch {
            await nachFehler(error)
        }
    }

    /// Trennen von Hand. Ein eingeschalteter Auto-Schutz würde sofort neu verbinden – deshalb pausiert er bis zum
    /// nächsten „Nach Hause tunneln“. „Pausiert“ sagt die App erst, wenn iOS es angenommen hat.
    func trennen() async {
        trennStand += 1
        await nacheinander { await self.trennenJetzt() }
    }

    private func trennenJetzt() async {
        fehlerKey = nil
        if veraltet { try? await standLesen() }
        // Ist kein Zuhause eingerichtet, gibt es nichts zu pausieren: Schreiben legte ein gelöschtes wieder an, samt Notbremse.
        if eingerichteteID != nil || veraltet, manager.isOnDemandEnabled || veraltet {
            autoSetzen(false)
            do {
                try await speichernRoh()
                veraltet = false
                pauseAbgleichen(regelnVorhanden: !(manager.onDemandRules ?? []).isEmpty, eingeschaltet: false)
                regelnLesen()
            } catch {
                await nachFehler(error)
            }
        }
        manager.beenden()
    }

    /// „Jetzt neu verbinden“, während der Tunnel hängt: beenden und gleich von vorn beginnen. Der Auto-Schutz bleibt dabei an.
    /// Ein Vorgang: Wer währenddessen „Trennen“ tippt, bleibt getrennt. `seit`: `trennStand`, als der ganze Handgriff begann (sonst jetzt).
    func neuVerbinden(autoSchutz: AutoSchutzEinstellungen?, pauseBleibt: Bool = false, seit: Int? = nil) async {
        let stand = seit ?? trennStand
        await nacheinander { await self.neuVerbindenJetzt(autoSchutz, pauseBleibt: pauseBleibt, seit: stand) }
    }

    private func neuVerbindenJetzt(_ autoSchutz: AutoSchutzEinstellungen?, pauseBleibt: Bool, seit stand: Int) async {
        guard trennStand == stand else { return }
        fehlerKey = nil
        await aufgeben(manager)
        guard trennStand == stand else { return }
        await verbindenJetzt(autoSchutz, pauseBleibt: pauseBleibt)
    }

    // MARK: Pause mit Zeitwahl

    /// Nach „Trennen“: Auto-Schutz nach `dauer` wieder einschalten. Fragt beim ersten Mal nach Mitteilungen.
    func pauseMitZeit(_ dauer: TimeInterval) async {
        guard autoPausiert else { return }
        let ende = AutoPause.ende(ab: Date(), dauer: dauer)
        pauseSetzen(ende)
        let zentrale = UNUserNotificationCenter.current()
        let erlaubt = (try? await zentrale.requestAuthorization(options: [.alert, .sound])) ?? false
        guard erlaubt else { return }
        await pauseMelden()
    }

    /// Mitteilung am Ende der Pause.
    private func pauseMelden() async {
        guard let ende = pauseBis else { return }
        let inhalt = UNMutableNotificationContent()
        inhalt.title = T("pause.notif.title")
        inhalt.body = T("pause.notif.body")
        let ausloeser = UNTimeIntervalNotificationTrigger(timeInterval: max(60, ende.timeIntervalSinceNow), repeats: false)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: AutoPause.mitteilungsID, content: inhalt, trigger: ausloeser))
    }

    /// Beim Öffnen der App: Ist die Pause vorbei, Auto-Schutz wieder einschalten (ohne zu verbinden – das macht iOS).
    func pauseBeendenWennVorbei(autoSchutz: AutoSchutzEinstellungen?) async {
        guard autoPausiert, AutoPause.istVorbei(bis: pauseBis, jetzt: Date()),
              let e = autoSchutz, !AutoSchutzRegeln.beschreibung(e).isEmpty else { return }
        await regelnEinschalten(e)
    }

    /// „Pause beenden“ unter „Ich“: Der Auto-Schutz greift wieder. Einen Tunnel startet danach iOS, wo es nötig ist.
    func pauseBeenden(autoSchutz: AutoSchutzEinstellungen?) async {
        guard autoPausiert, let e = autoSchutz, !AutoSchutzRegeln.beschreibung(e).isEmpty else { return }
        fehlerKey = nil
        await regelnEinschalten(e)
    }

    private func regelnEinschalten(_ e: AutoSchutzEinstellungen) async { await nacheinander { await self.regelnEinschaltenJetzt(e) } }

    private func regelnEinschaltenJetzt(_ e: AutoSchutzEinstellungen) async {
        do {
            try await auffrischen()
            manager.onDemandRules = AutoSchutzRegeln.regeln(e)
            autoSetzen(true)
            try await speichernRoh()
            try await ladenRoh()
            autoPausiert = false
            regelnLesen()
            pauseSetzen(nil)
        } catch {
            await nachFehler(error)
        }
    }

    /// Pause so, wie iOS sie gerade hat. Gibt es keine mehr (auch weil der Auto-Schutz in der Pause ausgeschaltet wurde), verschwinden
    /// auch ihr Ende und die geplante Mitteilung: Sonst meldete sich später ein Auto-Schutz, den es nicht mehr gibt.
    func pauseAbgleichen(regelnVorhanden: Bool, eingeschaltet: Bool) {
        autoPausiert = AutoPause.istPausiert(regelnVorhanden: regelnVorhanden, eingeschaltet: eingeschaltet)
        if !autoPausiert { pauseSetzen(nil) }
    }

    /// Schaltet die Regeln bei iOS und sagt es der Erweiterung: Nur mit Auto-Schutz gelten ihre Pausen zwischen den Versuchen.
    private func autoSetzen(_ an: Bool) {
        manager.isOnDemandEnabled = an
        guard let p = manager.protocolConfiguration as? NETunnelProviderProtocol else { return }
        p.providerConfiguration = Self.mitAutoMerker(p.providerConfiguration, an: an)
        manager.protocolConfiguration = p
    }

    static func mitAutoMerker(_ alt: [String: Any]?, an: Bool) -> [String: Any] {
        var neu = alt ?? [:]
        neu[Versuchspause.autoMerker] = an
        return neu
    }

    private func pauseSetzen(_ ende: Date?) {
        pauseBis = ende
        if let ende {
            UserDefaults.standard.set(ende, forKey: AutoPause.speicherSchluessel)
        } else {
            UserDefaults.standard.removeObject(forKey: AutoPause.speicherSchluessel)
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [AutoPause.mitteilungsID])
        }
    }

    // MARK: Anmeldeseite

    /// Was der Auto-Schutz tut, während sich jemand in Safari beim WLAN anmeldet. Ein Versuch, den Tunnel aufzubauen, oder die Notbremse
    /// hielten die Seite sonst fest. Der Satz dazu steht vor dem Tipp da: was ruht und bis wann.
    enum AnmeldeWeg: Equatable {
        /// Hier greift kein Auto-Schutz: Es stört nichts.
        case frei
        /// WireGuard: Die Erweiterung lehnt Starts in diesem Netz 2 Minuten lang ab, danach kommt der Tunnel von selbst. Die Regeln bleiben an.
        case wartet
        /// iOS-eigenes VPN oder Notbremse: eine Ausnahme bei iOS (`AnmeldeAusnahme`), bis der Nutzer zurück in der App ist.
        /// `ueberall`: iOS nennt den Namen des WLANs nicht, darum ruht der Auto-Schutz in jedem fremden WLAN.
        case ruht(ueberall: Bool, notbremse: Bool)

        var satzKey: String {
            switch self {
            case .frei: return "start.portal.free"
            case .wartet: return "start.portal.text"
            case .ruht(let ueberall, let notbremse):
                return "start.portal.back" + (ueberall ? ".all" : "") + (notbremse ? ".brake" : "")
            }
        }
    }

    static func anmeldeWeg(regelnAktiv: Bool, wireGuard: Bool, notbremse: Bool, nameBekannt: Bool = true, vertraut: Bool = false,
                           laeuft: AnmeldeAusnahme? = nil) -> AnmeldeWeg {
        guard regelnAktiv else { return .frei }
        if let laeuft { return .ruht(ueberall: laeuft.wlan == nil, notbremse: laeuft.notbremse) }
        if notbremse { return .ruht(ueberall: !nameBekannt, notbremse: true) }
        // Im vertrauten WLAN baut iOS von selbst keinen Tunnel.
        if vertraut { return .frei }
        return wireGuard ? .wartet : .ruht(ueberall: !nameBekannt, notbremse: false)
    }

    func anmeldeWeg(_ befund: WLANBefund?) -> AnmeldeWeg {
        let wireGuard = manager is NETunnelProviderManager || (beispiel && demoZustand == "wartet")
        return Self.anmeldeWeg(regelnAktiv: regelnAktiv, wireGuard: wireGuard, notbremse: notbremseAktiv,
                               nameBekannt: befund?.name?.isEmpty == false, vertraut: befund?.vertraut == true, laeuft: anmeldung)
    }

    /// Macht den Weg zur Anmeldeseite frei, bevor Safari sie öffnet.
    func fuerAnmeldungFreigeben(autoSchutz: AutoSchutzEinstellungen?, befund: WLANBefund?) async {
        guard !beispiel else { return }
        switch anmeldeWeg(befund) {
        case .frei:
            break
        case .wartet:
            Versuchspause.fuerAnmeldung(netz: await NetzKennung.jetzt(), jetzt: Date()).sichern()
        case .ruht(_, let notbremse):
            guard let e = autoSchutz, !AutoSchutzRegeln.beschreibung(e).isEmpty else { return }
            let name = await WLANPruefung.aktuellesWLAN()?.name ?? befund?.name
            let ausnahme = AnmeldeAusnahme(wlan: name, jetzt: Date(), notbremse: notbremse)
            await nacheinander { await self.ausnahmeSchreiben(ausnahme, e) }
        }
    }

    /// Erst merken, dann schreiben: Wird die App dazwischen beendet, räumt der nächste Start trotzdem auf.
    private func ausnahmeSchreiben(_ a: AnmeldeAusnahme, _ e: AutoSchutzEinstellungen) async {
        anmeldungSetzen(a)
        fehlerKey = nil
        let bremseVorher = notbremseAktiv
        do {
            try await auffrischen()
            manager.onDemandRules = AutoSchutzRegeln.waehrendAnmeldung(e, wlan: a.wlan).map(AutoSchutzRegeln.onDemandRegel)
            if a.notbremse, let p = manager.protocolConfiguration {
                TunnelVerkehr.normal.anwenden(auf: p)
                manager.protocolConfiguration = p
            }
            autoSetzen(true)
            try await speichernRoh()
            try await ladenRoh()
            regelnLesen()
            bremseMerken(vorher: bremseVorher)
            // Ein begonnener Versuch hinge sonst noch bis zu 15 Sekunden vor der Seite.
            if ![.disconnected, .invalid].contains(manager.iosZustand) { manager.beenden() }
            await anmeldungErinnern(a)
        } catch {
            anmeldungSetzen(nil)
            await nachFehler(error)
        }
    }

    private func anmeldungSetzen(_ neu: AnmeldeAusnahme?) {
        guard neu != nil || anmeldung != nil else { return }
        anmeldung = neu
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [AnmeldeAusnahme.mitteilungsID])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [AnmeldeAusnahme.mitteilungsID])
        if let neu { neu.sichern() } else { AnmeldeAusnahme.loeschen() }
    }

    /// Soll die App vor dem Öffnen der Seite fragen, ob sie erinnern darf? Einmal, und nur, wenn etwas ruht und iOS noch keine Antwort hat.
    func fragtNachErinnerung(_ befund: WLANBefund?) async -> Bool {
        guard !beispiel, case .ruht = anmeldeWeg(befund), !UserDefaults.standard.bool(forKey: AnmeldeAusnahme.gefragtSchluessel) else { return false }
        return await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .notDetermined
    }

    /// Nur ein Ja führt zur Abfrage von iOS.
    func erinnerungBeantworten(_ ja: Bool) async {
        UserDefaults.standard.set(true, forKey: AnmeldeAusnahme.gefragtSchluessel)
        if ja { _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) }
    }

    /// Kommt niemand zurück, erinnert eine Mitteilung: iOS weckt die App nicht, und nur sie kann alles wieder einschalten.
    private func anmeldungErinnern(_ a: AnmeldeAusnahme) async {
        guard await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .authorized else { return }
        let inhalt = UNMutableNotificationContent()
        inhalt.title = T("portal.notif.title")
        inhalt.body = T(a.notbremse ? "portal.notif.body.brake" : "portal.notif.body")
        let ausloeser = UNTimeIntervalNotificationTrigger(timeInterval: max(60, a.bis.timeIntervalSinceNow), repeats: false)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: AnmeldeAusnahme.mitteilungsID, content: inhalt, trigger: ausloeser))
    }

    /// WireGuard: Das WLAN ist frei, der Auto-Schutz muss nicht länger warten.
    func anmeldepauseLoesen(_ befund: WLANBefund) {
        guard befund.anmeldeseite == .keine || befund.sicherheit == .keinWLAN, Versuchspause.laden()?.anmeldung == true else { return }
        Versuchspause.loeschen()
    }

    // MARK: Bescheid, wenn der Schutz endet

    /// Einmal beantwortet, fragt die App nie wieder; ändern lässt es sich unter „Ich“.
    static let bescheidSchluessel = "ausfallGefragt"
    @Published private(set) var bescheidAn = Ausfallmeldung.istAn
    @Published private(set) var bescheidGefragt = UserDefaults.standard.bool(forKey: TunnelController.bescheidSchluessel)
    /// Mitteilungen sind in den iOS-Einstellungen aus: Der Schalter kann dann nichts bewirken.
    @Published private(set) var bescheidGesperrt = false

    /// Nur die eigene Erweiterung (WireGuard) merkt, dass sie aufgibt; beim iOS-eigenen VPN erfährt es keine App.
    var kannBescheidGeben: Bool { manager is NETunnelProviderManager || demoZustand == "wireguard" }

    /// Die Frage kommt erst, wenn der Tunnel einmal stand: Dann ist klar, wovon sie handelt.
    static func fragtNachBescheid(_ z: TunnelZustand, wireGuard: Bool, gefragt: Bool, an: Bool) -> Bool {
        z == .verbunden && wireGuard && !gefragt && !an
    }

    var fragtNachBescheid: Bool {
        demoZustand == "bescheid" || Self.fragtNachBescheid(zustand, wireGuard: kannBescheidGeben, gefragt: bescheidGefragt, an: bescheidAn)
    }

    /// Antwort auf die Frage oder Schalter unter „Ich“. Nur ein Ja führt zur Abfrage von iOS.
    func bescheidSetzen(_ an: Bool) async {
        bescheidGefragt = true
        UserDefaults.standard.set(true, forKey: Self.bescheidSchluessel)
        guard an else {
            Ausfallmeldung.ausschalten()
            bescheidAn = false
            return
        }
        let erlaubt = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
        if erlaubt { Ausfallmeldung.einschalten(bescheidText) }
        bescheidAn = erlaubt
        bescheidGesperrt = !erlaubt
    }

    /// Steht so in der VPN-Konfiguration: Der Tunnel führt nur ins Heimnetz.
    nonisolated static let heimnetzMerker = "nurHeimnetz"

    /// Führte der Tunnel nur ins Heimnetz, war das Surfen nie geschützt: Dann fehlt jetzt nur der Weg nach Hause.
    static func bescheidText(nurHeimnetz: Bool) -> Ausfallmeldung.Text {
        Ausfallmeldung.Text(titel: T("lost.notif.title"), satz: T(nurHeimnetz ? "lost.notif.body.homeonly" : "lost.notif.body"))
    }

    private var bescheidText: Ausfallmeldung.Text {
        let p = manager.protocolConfiguration as? NETunnelProviderProtocol
        return Self.bescheidText(nurHeimnetz: (p?.providerConfiguration?[Self.heimnetzMerker] as? NSNumber)?.boolValue == true)
    }

    /// Beim Öffnen: Sprache kann gewechselt haben, und die Erlaubnis kann in den iOS-Einstellungen weg sein.
    private func bescheidAbgleichen() async {
        guard Ausfallmeldung.istAn else {
            bescheidAn = false
            return
        }
        bescheidGesperrt = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .denied
        if bescheidGesperrt { Ausfallmeldung.ausschalten() } else { Ausfallmeldung.einschalten(bescheidText) }
        bescheidAn = !bescheidGesperrt
    }

    /// Kein WireGuard-Zuhause mehr: Es kann nichts mehr zu melden geben. Beim nächsten wird neu gefragt.
    func bescheidVergessen() {
        Ausfallmeldung.ausschalten()
        UserDefaults.standard.removeObject(forKey: Self.bescheidSchluessel)
        bescheidAn = false
        bescheidGefragt = false
        bescheidGesperrt = false
    }

    // MARK: Messwerte

    /// Nur ein stehender WireGuard-Tunnel zählt mit; die anderen Wege kennen keine Werte.
    var misst: Bool { zustand == .verbunden && (messwerte != nil || manager is NETunnelProviderManager) }

    /// Fragt die Erweiterung. Kommt keine Antwort, steht lieber nichts da als ein alter Wert.
    func messwerteLesen() async {
        guard !demoVerbunden, !beispiel, zustand == .verbunden else { return }
        let gefragt = manager
        let text = await gefragt.laufzeitText()
        guard zustand == .verbunden, gefragt === manager else { return }
        let neu = text.flatMap { $0.contains("rx_bytes=") ? WireGuardStand($0) : nil }
        if neu != messwerte { messwerte = neu }
    }

    // MARK: Zustand

    private func regelnLesen() {
        regelnAktiv = eingerichteteID != nil && manager.isEnabled && manager.isOnDemandEnabled && !(manager.onDemandRules ?? []).isEmpty
        notbremseAktiv = eingerichteteID != nil && manager.isEnabled && manager.protocolConfiguration?.includeAllNetworks == true
        // Die Erweiterung liest beim Aufgeben, was dann gilt, nicht was beim Start des Tunnels galt.
        guard manager.protocolConfiguration is NETunnelProviderProtocol else { return }
        Ausfallmeldung.merken(Ausfallmeldung.Schalter(notbremse: notbremseAktiv, automatisch: regelnAktiv,
                                                      auchMobil: AutoSchutzRegeln.verbindetImMobilfunk(manager.onDemandRules)))
    }

    static let bremseSchluessel = "notbremseSeit"

    private func bremseMerken(vorher: Bool) {
        guard notbremseAktiv != vorher else { return }
        bremseSeit = notbremseAktiv ? Date() : nil
        if let bremseSeit { UserDefaults.standard.set(bremseSeit, forKey: Self.bremseSchluessel) } else { UserDefaults.standard.removeObject(forKey: Self.bremseSchluessel) }
    }

    /// Trägt der stehende Tunnel die Notbremse? Begann er, bevor sie eingeschaltet wurde, ist nicht belegt, dass iOS sie auf ihn anwendet:
    /// erst wieder nach einer neuen Verbindung.
    static func bremseGilt(aktiv: Bool, seit: Date?, verbundenSeit: Date?) -> Bool {
        guard aktiv, let seit, let verbundenSeit else { return aktiv }
        return verbundenSeit > seit
    }

    var bremseGilt: Bool { Self.bremseGilt(aktiv: notbremseAktiv, seit: bremseSeit, verbundenSeit: verbundenSeit) }

    /// Nach einem Fehlversuch fragt iOS immer wieder an, und die Erweiterung lehnt in der Pause sofort ab. Solche Blitzversuche bleiben
    /// unsichtbar, sonst flackerte der Bildschirm zwischen „Verbindet …“ und dem Fehler.
    /// Dasselbe gilt, während sich jemand beim WLAN anmeldet.
    static func erstAbwarten(_ neu: TunnelZustand, vorher: TunnelZustand, fehlerKey: String?, anmeldung: Bool = false) -> Bool {
        neu == .verbindet && vorher == .aus && (fehlerKey != nil || anmeldung)
    }

    private func statusUebernehmen(abgewartet: Bool = false) {
        guard !demoVerbunden, !beispiel else { return }
        let neu = TunnelZustand(manager.iosZustand)
        // Der Merkzettel liegt im Schlüsselbund: nur nachsehen, wo er zählt.
        let anmeldePause = neu == .verbindet && zustand == .aus && Versuchspause.anmeldungLaeuft(Versuchspause.laden(), jetzt: Date())
        if !abgewartet, Self.erstAbwarten(neu, vorher: zustand, fehlerKey: fehlerKey, anmeldung: anmeldePause) {
            guard !wartetAufVersuch else { return }
            wartetAufVersuch = true
            Task { @MainActor [weak self] in
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                self?.wartetAufVersuch = false
                self?.statusUebernehmen(abgewartet: true)
            }
            return
        }
        unterbrochen = manager.iosZustand == .reasserting
        zustandSetzen(TunnelZustand(manager.iosZustand), seit: manager.iosSeit)
    }

    /// Neuer Zustand von iOS (Tests rufen dies direkt).
    func zustandSetzen(_ neu: TunnelZustand, seit iosSeit: Date? = nil) {
        let vorher = zustand
        zustand = neu
        if neu != .verbunden, messwerte != nil { messwerte = nil }
        // Aufbau und Abriss gehören zum selben Tunnel, auch wenn bei iOS inzwischen etwas anderes steht.
        let derselbe = (vorher == .verbunden || vorher == .verbindet) && !zielAblegen
        if neu == .verbindet {
            if !derselbe || laufendeID == nil { laufendeID = unterbrochen ? zielDesStehenden(iosSeit) : belegteID }
            zielAblegen = false
            versuchID = laufendeID
        } else if neu == .aus || neu == .nichtEingerichtet {
            laufendeID = nil
            zielAblegen = false
        }
        if neu == .verbunden {
            // Der Tunnel steht: Was vorher nicht ging, gilt nicht mehr, auch nicht die Mitteilung darüber.
            fehlerKey = nil
            Ausfallmeldung.vergessen()
            let seit = iosSeit ?? verbundenSeit ?? Date()
            verbundenSeit = seit
            let ziel = derselbe && vorher == .verbindet ? laufendeID ?? belegteID : belegteID
            let meldung = uhr.verbunden(seit: seit, zuhauseID: ziel)
            uhr.zuhauseErgaenzen(belegteID)
            uhr.sichern()
            // Die Uhr überlebt auch einen Neustart der App: Steht dieser Tunnel schon länger, weiß sie, wohin er führt.
            laufendeID = uhr.offen?.zuhauseID
            if meldung.neu { zielAblegen = false }
            // Ein neuer Tunnel zählt neu; bis zur nächsten Antwort steht nichts da.
            if meldung.neu, messwerte != nil { messwerte = nil }
            if let vorige = meldung.vorige { beiVerbindungsende?(vorige) }
            if meldung.neu { beiVerbindungsbeginn?(seit) }
        } else if geladen && (neu == .aus || neu == .nichtEingerichtet) {
            // Nur wenn die App das Ende selbst gesehen hat, ist die Dauer bekannt.
            let gesehen = !imHintergrund && (vorher == .verbunden || vorher == .trennt)
            if let ende = uhr.beendet(jetzt: Date(), gesehen: gesehen) {
                uhr.sichern()
                beiVerbindungsende?(ende)
            }
            verbundenSeit = nil
            protokollUebernehmen()
            if vorher == .verbindet || vorher == .verbunden {
                letztenFehlerHolen()
            }
        }
    }

    /// Die App sieht einen Tunnel zum ersten Mal, während iOS ihn wiederherstellt. Die Uhr weiß nur dann, wohin er führt, wenn sie denselben
    /// Beginn kennt; sonst gehörte ihr Eintrag zu einem früheren. Nennt iOS keinen Beginn und beide sind sich uneins, nennt die App keinen Namen.
    private func zielDesStehenden(_ iosSeit: Date?) -> UUID? {
        guard let offen = uhr.offen, let gemerkt = offen.zuhauseID else { return belegteID }
        guard let iosSeit else { return gemerkt == belegteID ? gemerkt : nil }
        return offen.begann(iosSeit) ? gemerkt : belegteID
    }

    func beginnErgaenzen(wlan: String?, vonHand: Bool?) {
        uhr.ergaenzen(wlan: wlan, vonHand: vonHand)
        uhr.sichern()
    }

    /// WireGuard: abgeschlossene Verbindungen aus dem Protokoll der Erweiterung ins Tagebuch (mit echtem Ende).
    private func protokollUebernehmen() {
        guard let melden = beiVerbindungsende else { return }
        let laeuft = manager is NETunnelProviderManager && manager.laeuft
        VerbindungsProtokoll.abholen(laeuft: laeuft).map(VerbindungsEnde.init).forEach(melden)
    }

    /// WireGuard: Hat die Erweiterung aufgegeben, während die App zu war, sagt das der Start. Wer die App öffnet, bekommt gleich einen neuen
    /// Versuch, ohne auf das Ende der Pause zu warten (zum Beispiel nach der Anmeldung im Hotel).
    private func versuchspauseUebernehmen() {
        guard manager is NETunnelProviderManager, let pause = Versuchspause.laden() else { return }
        let tun = Versuchspause.beimOeffnen(pause, tunnelAus: zustand == .aus, regelnAktiv: regelnAktiv, jetzt: Date())
        if tun.fehler { fehlerMelden("error.server.noanswer") }
        if tun.loeschen { Versuchspause.loeschen() }
    }

    /// Tagebuch geleert: auch die gemerkte Verbindung vergessen, außer sie läuft noch.
    func uhrVergessen() {
        guard zustand == .aus || zustand == .nichtEingerichtet else { return }
        uhr = VerbindungsUhr()
        VerbindungsUhr.loeschen()
    }

    /// Warum die Verbindung zuletzt endete (iOS 16+), als einfacher Satz.
    private func letztenFehlerHolen() {
        let eigene = manager is NETunnelProviderManager
        let stand = fehlerStand, zuhause = versuchID
        manager.connection.fetchLastDisconnectError { [weak self] error in
            guard let error else { return }
            let key: String?
            if eigene, let gemerkt = TunnelStartFehler.gemerkt() { key = gemerkt.textKey } else { key = Fehlertexte.schluessel(fuer: error) }
            Task { @MainActor [weak self] in
                guard let self, self.fehlerStand == stand else { return }
                self.fehlerMelden(key, von: zuhause)
            }
        }
    }

    /// Die Antwort von iOS kommt später: Läuft oder steht inzwischen ein neuer Versuch, gehört der Fehler zum alten.
    func fehlerMelden(_ key: String?) { fehlerMelden(key, von: versuchID) }

    /// `zuhause`: wohin der Versuch ging. Ist inzwischen ein anderes gewählt, sagt sein Fehler dort nichts.
    func fehlerMelden(_ key: String?, von zuhause: UUID?) {
        guard let key, zustand == .aus || zustand == .nichtEingerichtet else { return }
        if let zuhause, zuhause == abgewaehltID { return }
        fehlerKey = key
    }

    /// Dieses Zuhause ist jetzt gewählt. Läuft noch ein Versuch zu einem anderen, gehört dessen Fehler nicht hierher.
    func gewaehlt(_ id: UUID) {
        if zustand == .verbindet, let laufendeID, laufendeID != id { abgewaehltID = laufendeID } else if abgewaehltID == id { abgewaehltID = nil }
    }

    /// Der Fehler gehörte zu einem Zuhause, das nicht mehr gewählt oder gelöscht ist.
    func fehlerVergessen() {
        fehlerStand += 1
        fehlerKey = nil
    }

    /// Falsche Zugangsdaten werden in keinem Netz richtig.
    static let bleibendeFehler: Set<String> = ["error.auth", "error.negotiation"]

    /// Anderes Netz: Der Fehler gehörte zum vorigen. Läuft gerade ein Versuch, sagt der selbst, wie er ausgeht.
    func netzGewechselt() {
        // Belegbilder zeigen, was ihr Schalter sagt: Der Simulator wechselt beim Start manchmal selbst das Netz.
        guard !beispiel else { return }
        if let fehlerKey, Self.bleibendeFehler.contains(fehlerKey) { return }
        guard zustand == .aus || zustand == .nichtEingerichtet else { return }
        fehlerKey = nil
    }

}

/// Name der VPN-Konfiguration in den iOS-Einstellungen: „Homevia · Name · UUID“. Rein, ohne NetworkExtension testbar.
/// Migration: Konfigurationen aus der Zeit vor dem Namen Homevia („Heimtunnel · …“) werden weiter erkannt und beim nächsten Sichern umbenannt.
enum KonfigName {
    static let praefix = "Homevia"
    static let altePraefixe = ["Heimtunnel"]

    static func text(fuer home: HomeTunnel) -> String {
        "\(praefix) · \(home.name) · \(home.id.uuidString)"
    }

    static func id(aus text: String?) -> UUID? {
        guard let text, ([praefix] + altePraefixe).contains(where: { text.hasPrefix($0) }) else { return nil }
        guard let letzter = text.components(separatedBy: " · ").last else { return nil }
        return UUID(uuidString: letzter)
    }
}
