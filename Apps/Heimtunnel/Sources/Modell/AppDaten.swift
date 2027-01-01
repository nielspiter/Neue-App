import Foundation

/// Alles, was die App lokal speichert: Zuhause, gewähltes Zuhause, Auto-Schutz, Tagebuch, letzte WLAN-Prüfung.
@MainActor
final class AppDaten: ObservableObject {
    @Published private(set) var zuhause: [HomeTunnel] = []
    @Published var aktiveID: UUID? { didSet { if aktiveID != oldValue { sichern() } } }
    @Published var autoSchutz = AutoSchutzEinstellungen() { didSet { if autoSchutz != oldValue { sichern() } } }
    @Published private(set) var tagebuch = Tagebuch()
    /// Letzte WLAN-Prüfung (nur im Speicher, wird bei jedem Start neu gemessen).
    @Published var letzterBefund: WLANBefund?
    /// Zeitpunkt der letzten WLAN-Prüfung (für „geprüft um …“).
    @Published private(set) var letztePruefung: Date?
    @Published private(set) var pruefungLaeuft = false

    /// Etwas ließ sich nicht sichern (meist ist der Speicher voll). Es gilt nur, bis Homevia beendet wird; das sagt die App.
    @Published var sichernGescheitert = false
    private var ungesichert: Set<String> = []
    /// Dateien, die beim Start da, aber noch gesperrt waren. Bis sie gelesen sind, wird nichts überschrieben.
    private var ungelesen: Set<String> = []

    /// Misst das WLAN; in Tests ersetzt.
    var messen: (String?, AutoSchutzEinstellungen) async -> WLANBefund = { adresse, einstellungen in
        await WLANPruefung.pruefen(zuhauseAdresse: adresse, einstellungen: einstellungen)
    }
    /// Nur der Name des jetzigen WLANs, sofort da; in Tests ersetzt.
    var wlanName: () async -> String? = { await WLANPruefung.aktuellesWLAN()?.name }
    /// Nach jeder fertigen Prüfung, egal wer sie startete: Hier endet zum Beispiel die Ausnahme für eine Anmeldeseite.
    var nachPruefung: (@MainActor (WLANBefund) async -> Void)?
    /// Während der laufenden Prüfung hat das Netz gewechselt: danach noch einmal messen (Wert = Tunnel an).
    private var nochEinmal: Bool?

    private let ablage: Ablage
    private let keychain = KeychainStore()

    private struct Gespeichert: Codable {
        var zuhause: [HomeTunnel]
        var aktiveID: UUID?
        var autoSchutz: AutoSchutzEinstellungen
    }

    init(ablage: Ablage = .standard()) {
        self.ablage = ablage
        ungelesen = Set(["daten", "tagebuch"].filter { ablage.gesperrt($0) })
        if let g = ablage.laden("daten", als: Gespeichert.self) {
            zuhause = g.zuhause
            aktiveID = g.aktiveID
            autoSchutz = g.autoSchutz
            heimnetzNachtragen()
        }
        tagebuch = ablage.laden("tagebuch", als: Tagebuch.self) ?? Tagebuch()
        if UserDefaults.standard.bool(forKey: "seedDemo") { beispielDaten() }
    }

    /// Das Zuhause, zu dem „Nach Hause tunneln“ verbindet.
    var aktivesZuhause: HomeTunnel? {
        zuhause.first { $0.id == aktiveID } ?? zuhause.first
    }

    // MARK: Zuhause

    /// Legt ein Zuhause an: Geheimnisse in den Schlüsselbund, der Rest in die JSON-Datei.
    func anlegen(_ e: EinrichtungsEingabe) throws -> HomeTunnel {
        var home = HomeTunnel(name: e.name.trimmingCharacters(in: .whitespacesAndNewlines),
                              art: e.art,
                              serverAdresse: HomeTunnel.bereinigteAdresse(e.serverAdresse),
                              konto: e.konto.trimmingCharacters(in: .whitespacesAndNewlines),
                              gruppe: e.wirksameGruppe)
        home.passwortRef = try keychain.speichern(e.kennwort, konto: home.passwortKonto)
        if e.art == .fritzIPSec {
            home.geheimnisRef = try keychain.speichern(e.geheimnis, konto: home.geheimnisKonto)
        }
        aufnehmen(home)
        return home
    }

    /// Ein neues Zuhause ist zuerst auch das gewählte.
    func aufnehmen(_ home: HomeTunnel) {
        zuhause.append(home)
        aktiveID = home.id
        sichern()
    }

    /// Legt ein WireGuard-Zuhause an: die geprüfte Konfiguration (mit privatem Schlüssel) kommt in den Schlüsselbund,
    /// die JSON-Datei kennt nur Name, Router-Adresse und den Verweis.
    func anlegenWireGuard(name: String, konfig: WireGuardKonfig) throws -> HomeTunnel {
        var home = HomeTunnel.wireGuard(name: name, ersatzName: T("wg.name.default"), konfig: konfig)
        home.passwortRef = try keychain.speichern(konfig.wgQuickText, konto: WireGuardVerwaltung.konto(fuer: home.id))
        aufnehmen(home)
        return home
    }

    /// Ältere WireGuard-Zuhause kennen das Feld noch nicht: einmal aus den gespeicherten Einstellungen nachlesen.
    private func heimnetzNachtragen() {
        for i in zuhause.indices where zuhause[i].art == .wireGuard && (zuhause[i].nurHeimnetz == nil || zuhause[i].vollerTunnel == nil) {
            guard let konfig = wireGuardKonfig(zuhause[i]) else { continue }
            zuhause[i].nurHeimnetz = !konfig.allesUeberZuhause
            zuhause[i].vollerTunnel = konfig.vollerTunnel
        }
    }

    func wireGuardKonfig(_ home: HomeTunnel) -> WireGuardKonfig? {
        guard let ref = home.passwortRef, let text = keychain.lesen(ref), case .success(let k) = WireGuardKonfig.lesen(text) else { return nil }
        return k
    }

    // MARK: Bearbeiten

    /// Vorbelegte Eingaben für „Bearbeiten“, mit Kennwort und Schlüssel aus dem Schlüsselbund.
    func eingabe(fuer home: HomeTunnel) -> EinrichtungsEingabe {
        EinrichtungsEingabe(name: home.name, art: home.art, serverAdresse: home.serverAdresse, konto: home.konto,
                            kennwort: home.passwortRef.flatMap(keychain.lesen) ?? "", gruppe: home.gruppe,
                            geheimnis: home.geheimnisRef.flatMap(keychain.lesen) ?? "")
    }

    /// Ändert ein Zuhause, ohne es neu anzulegen: gleiche Kennung, Schlüsselbund-Einträge werden ersetzt.
    func aendern(_ id: UUID, _ e: EinrichtungsEingabe) throws -> HomeTunnel? {
        guard let i = zuhause.firstIndex(where: { $0.id == id }) else { return nil }
        var home = zuhause[i].geaendert(mit: e)
        home.passwortRef = try keychain.speichern(e.kennwort, konto: home.passwortKonto)
        if e.art == .fritzIPSec {
            home.geheimnisRef = try keychain.speichern(e.geheimnis, konto: home.geheimnisKonto)
        } else {
            keychain.loeschen(home.geheimnisRef)
            home.geheimnisRef = nil
        }
        zuhause[i] = home
        sichern()
        return home
    }

    func aendernWireGuard(_ id: UUID, name: String, konfig: WireGuardKonfig) throws -> HomeTunnel? {
        guard let i = zuhause.firstIndex(where: { $0.id == id }) else { return nil }
        var home = HomeTunnel.wireGuard(name: name, ersatzName: T("wg.name.default"), konfig: konfig, id: id)
        home.angelegt = zuhause[i].angelegt
        home.passwortRef = try keychain.speichern(konfig.wgQuickText, konto: WireGuardVerwaltung.konto(fuer: id))
        zuhause[i] = home
        sichern()
        return home
    }

    func entfernen(_ home: HomeTunnel) {
        keychain.loeschen(home.passwortRef)
        keychain.loeschen(home.geheimnisRef)
        zuhause.removeAll { $0.id == home.id }
        if aktiveID == home.id { aktiveID = zuhause.first?.id }
        sichern()
    }

    // MARK: Auto-Schutz

    func vertrautHinzufuegen(_ name: String) {
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty, !autoSchutz.bereinigteWLANs.contains(n) else { return }
        autoSchutz.vertrauteWLANs.append(n)
    }

    func vertrautEntfernen(_ name: String) {
        autoSchutz.vertrauteWLANs.removeAll { $0.trimmingCharacters(in: .whitespacesAndNewlines) == name }
    }

    // MARK: WLAN-Prüfung

    /// Misst das aktuelle WLAN. Mit Tagebuch (Plus) wird ein fremdes WLAN ohne Tunnel als „ungeschützt“ vermerkt.
    /// Kommt während der Messung ein Netzwechsel, gilt nur das Ergebnis des letzten Netzes.
    func wlanPruefen(tunnelAn: Bool, tagebuchAn: Bool) async {
        guard !pruefungLaeuft else {
            nochEinmal = tunnelAn
            return
        }
        pruefungLaeuft = true
        var tunnelAn = tunnelAn
        var befund = await messen(aktivesZuhause?.serverAdresse, autoSchutz)
        while let neu = nochEinmal {
            nochEinmal = nil
            tunnelAn = neu
            befund = await messen(aktivesZuhause?.serverAdresse, autoSchutz)
        }
        letzterBefund = befund
        letztePruefung = Date()
        pruefungLaeuft = false
        if tagebuchAn, !tunnelAn, let name = befund.name, !befund.vertraut,
           Tagebuch.sollUngeschuetztVermerken(name: name, letzter: tagebuch.eintraege.first, jetzt: Date()) {
            eintragen(TagebuchEintrag(beginn: Date(), wlanName: name, dauer: 0, geschuetzt: false))
        }
        await nachPruefung?(befund)
    }

    /// Anderes Netz: Bis die neue Prüfung fertig ist, steht nur da, was schon sicher ist. Sonst hieße es im Mobilfunk noch „Ungeschütztes WLAN“
    /// und im Café noch „Vertrautes WLAN“.
    func netzGewechselt(_ art: NetzArt?, neuerOrt: Bool = false) {
        guard let art, let alt = letzterBefund else { return }
        let neu = alt.imNetz(art, neuerOrt: neuerOrt)
        if neu != alt { letzterBefund = neu }
    }

    /// Zu Hause und im Café kann der Router dieselbe Adresse haben. Darum beim Öffnen und bei jedem Netzwechsel zuerst nur den Namen holen:
    /// Heißt das WLAN anders oder nennt iOS keinen, ist der Ort unbekannt, bis die ganze Prüfung fertig ist.
    func ortVergleichen() async {
        guard let alt = letzterBefund, let bisher = alt.name else { return }
        let jetzt = await wlanName()
        // Kam inzwischen eine neue Prüfung, gilt die.
        guard jetzt != bisher, letzterBefund == alt else { return }
        letzterBefund = alt.imNetz(.wlan, neuerOrt: true)
    }

    // MARK: Tagebuch

    func eintragen(_ e: TagebuchEintrag) {
        tagebuch.eintragenOderErgaenzen(e)
        tagebuchSichern()
    }

    /// Löscht alles, was über Verbindungen gespeichert ist: die Einträge, die Merkzettel des WireGuard-Tunnels und die gemerkte Verbindung.
    /// `laeuft`: Steht gerade ein Tunnel, bleibt nur sein Beginn, damit er am Ende im Tagebuch steht.
    /// Es bleiben: Zuhause, Kennwörter, Auto-Schutz mit vertrauten WLANs, Sprache, eine laufende Pause (das sagt auch die Rückfrage).
    func tagebuchLeeren(laeuft: Bool = false, merker: UserDefaults = .standard) {
        tagebuch.leeren()
        ungelesen.remove("tagebuch")
        // Ließ sich die Datei nicht entfernen, wird sie wenigstens geleert; geht auch das nicht, sagt es die App.
        if ablage.loeschen("tagebuch") { ungesichert.remove("tagebuch") } else { tagebuchSichern() }
        VerbindungsProtokoll.leeren(laeuft: laeuft)
        if !laeuft { VerbindungsUhr.loeschen(merker) }
    }

    // MARK: Speichern

    private func sichern() {
        guard !ungelesen.contains("daten") else { return merken("daten", false) }
        merken("daten", ablage.speichern(Gespeichert(zuhause: zuhause, aktiveID: aktiveID, autoSchutz: autoSchutz), als: "daten"))
    }

    private func tagebuchSichern() {
        guard !ungelesen.contains("tagebuch") else { return merken("tagebuch", false) }
        merken("tagebuch", ablage.speichern(tagebuch, als: "tagebuch"))
    }

    /// Das iPhone ist entsperrt: holen, was beim Start gesperrt war. Inzwischen Eingetragenes kommt dazu.
    private func nachlesen() {
        if ungelesen.contains("daten"), !ablage.gesperrt("daten") {
            ungelesen.remove("daten")
            if let g = ablage.laden("daten", als: Gespeichert.self) {
                let neue = zuhause.filter { neu in !g.zuhause.contains { $0.id == neu.id } }
                let gewaehlt = aktiveID ?? g.aktiveID
                zuhause = g.zuhause + neue
                if autoSchutz == AutoSchutzEinstellungen() { autoSchutz = g.autoSchutz }
                aktiveID = gewaehlt
                heimnetzNachtragen()
            }
        }
        if ungelesen.contains("tagebuch"), !ablage.gesperrt("tagebuch") {
            ungelesen.remove("tagebuch")
            let neue = tagebuch.eintraege
            tagebuch = ablage.laden("tagebuch", als: Tagebuch.self) ?? Tagebuch()
            for eintrag in neue.reversed() { tagebuch.eintragenOderErgaenzen(eintrag) }
        }
    }

    private func merken(_ name: String, _ gelungen: Bool) {
        if gelungen { ungesichert.remove(name) } else if ungesichert.insert(name).inserted { sichernGescheitert = true }
    }

    /// Beim Zurückkommen: Ist inzwischen Platz frei, holt die App das Sichern still nach.
    func nachsichern() {
        nachlesen()
        if ungesichert.contains("daten") { sichern() }
        if ungesichert.contains("tagebuch") { tagebuchSichern() }
    }

    /// Beispieldaten für Bildschirmfotos (`-seedDemo YES`). Ohne Schlüsselbund-Einträge, verbindet also nicht.
    /// Läuft bei jedem Start im Demo-Modus neu, damit jedes Bildschirmfoto denselben Stand zeigt (auch nach früheren Starts im selben Simulator).
    private func beispielDaten() {
        let demo = UserDefaults.standard.string(forKey: "demoZustand"), leer = UserDefaults.standard.bool(forKey: "demoLeer")
        let lang = UserDefaults.standard.bool(forKey: "demoLang")
        let wireGuard = demo == "still" || demo == "wireguard"
        var wien = HomeTunnel(name: lang ? "Ferienwohnung Attersee Südufer" : T("demo.home1"), art: wireGuard ? .wireGuard : .fritzIPSec,
                              serverAdresse: "k7m2x9q4w1.myfritz.net", konto: "anna", gruppe: "anna", angelegt: Date(timeIntervalSinceNow: -86_400 * 40))
        if wireGuard { wien.vollerTunnel = true }
        let ferien = HomeTunnel(name: T("demo.home2"), art: .ikev2, serverAdresse: "ferien-attersee.dyndns.org",
                                konto: "anna", gruppe: "", angelegt: Date(timeIntervalSinceNow: -86_400 * 10))
        // `-demoLeer YES`: Start, bevor ein Zuhause eingerichtet ist, und ein leeres Tagebuch.
        zuhause = leer ? [] : [wien, ferien]
        aktiveID = zuhause.first?.id
        autoSchutz = AutoSchutzEinstellungen(aktiv: demo != "autoaus", vertrauteWLANs: ["FRITZ!Box 7590 AN"], mobilfunkSchuetzen: false,
                                             notbremse: ["wireguard", "autoaus", "pause"].contains(demo))
        let beispiele: [Beispiel] = [
            Beispiel(tage: 0, stunde: 7, minute: 40, dauer: 45, wlan: "Bibliothek Gast", automatisch: true),
            Beispiel(tage: 1, stunde: 23, minute: 56, dauer: 150, wlan: "ÖBB Railjet", automatisch: false),
            Beispiel(tage: 1, stunde: 19, minute: 5, dauer: 90, wlan: "Café Lindeneck", automatisch: true),
            Beispiel(tage: 1, stunde: 14, minute: 10, dauer: 0, wlan: "Hotel Sacher Gast", automatisch: nil),
            Beispiel(tage: 2, stunde: 9, minute: 30, dauer: 165, wlan: "Bibliothek Gast", automatisch: true),
            Beispiel(tage: 3, stunde: 16, minute: 0, dauer: 0, wlan: "Flughafen WLAN", automatisch: nil),
            Beispiel(tage: 5, stunde: 12, minute: 6, dauer: 30, wlan: nil, automatisch: true)
        ]
        tagebuch = Tagebuch(eintraege: leer ? [] : beispiele.map { b in
            TagebuchEintrag(beginn: Self.demoZeit(tage: b.tage, stunde: b.stunde, minute: b.minute), wlanName: b.wlan, dauer: b.dauer * 60,
                            geschuetzt: b.dauer > 0, zuhauseName: b.dauer > 0 ? wien.name : nil, automatisch: b.automatisch)
        })
        let zeigtAnmeldeseite = demo == "anmeldeseite" || demo == "wartet" || demo == "ausgesetzt"
        letzterBefund = WLANBefund(name: lang ? "WIFIonICE-Gastzugang_Bibliothek-Nord" : "Café Lindeneck", sicherheit: .offen,
                                   anmeldeseite: zeigtAnmeldeseite ? .vermutet : .keine, zuhause: .adresseGefunden, vertraut: false)
        if demo == "sicher" { letzterBefund?.sicherheit = .wpaPersonal }
        if demo == "mobilfunk" { letzterBefund = letzterBefund?.imNetz(.mobilfunk) }
        if demo == "keinnetz" { letzterBefund = letzterBefund?.imNetz(.keines) }
        letztePruefung = Self.demoZeit(tage: 0, stunde: 9, minute: 41)
    }

    private struct Beispiel {
        let tage: Int
        let stunde: Int
        let minute: Int
        let dauer: Double
        let wlan: String?
        let automatisch: Bool?
    }

    /// Eine Uhrzeit vor so vielen Tagen; die Belegbilder stehen alle auf 9:41.
    static func demoZeit(tage: Int, stunde: Int, minute: Int) -> Date {
        let k = Calendar.app, tag = k.date(byAdding: .day, value: -tage, to: Date()) ?? Date()
        return k.date(bySettingHour: stunde, minute: minute, second: 0, of: tag) ?? tag
    }
}
