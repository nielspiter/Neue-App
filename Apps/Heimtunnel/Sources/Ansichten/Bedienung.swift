import SwiftUI

/// Gemeinsame Handgriffe mehrerer Bildschirme (Verbinden, WLAN prüfen). Die Logik selbst liegt in Dienste/Modell.
@MainActor
enum TunnelBedienung {
    /// Die laufende Verbindung wurde in der App von Hand gestartet (für „Von Hand“ / „Automatisch“ im Tagebuch).
    static var vonHandGestartet = false

    /// Tagebuch und Anmeldung an den Tunnel hängen, bevor jemand seinen Zustand liest: Sonst ginge eine beendete Verbindung verloren.
    static func verdrahten(daten: AppDaten, tunnel: TunnelController, plus: PlusStore) {
        // WLAN und Startart gleich beim Beginn merken: Am Ende ist das iPhone vielleicht schon woanders.
        tunnel.beiVerbindungsbeginn = { [weak tunnel] seit in
            let vonHand = vonHandGestartet
            vonHandGestartet = false
            Task { @MainActor in
                let frisch = Date().timeIntervalSince(seit) < 120
                var wlan: String?
                if frisch { wlan = await WLANPruefung.aktuellesWLAN()?.name }
                tunnel?.beginnErgaenzen(wlan: wlan, vonHand: vonHand ? true : nil)
            }
        }
        tunnel.beiVerbindungsende = { [weak daten, weak plus] ende in
            guard let daten, let plus, plus.freischaltung.erlaubt(.tagebuch) else { return }
            // Von Hand oder automatisch (Auto-Schutz) gestartet? Unklar bleibt unklar (nil).
            let art: Bool? = Tagebuch.automatisch(vonHand: ende.vonHand == true, autoSchutzAn: daten.autoSchutz.aktiv)
            let home = daten.zuhause.first { $0.id == ende.zuhauseID }
            daten.eintragen(TagebuchEintrag(beginn: ende.beginn, wlanName: ende.wlan, dauer: ende.dauer ?? 0, geschuetzt: true,
                                            zuhauseName: home?.name, automatisch: art,
                                            dauerUnbekannt: ende.dauer == nil ? true : nil,
                                            nurHeimnetz: home?.nurHeimnetz == true ? true : nil))
        }
        daten.nachPruefung = { [weak daten, weak plus, weak tunnel] befund in
            guard let daten, let plus, let tunnel else { return }
            tunnel.anmeldepauseLoesen(befund)
            await anmeldungAbschliessen(autoSchutz: plus.hatPlus ? daten.autoSchutz : nil, zuhause: daten.zuhause, tunnel: tunnel, befund: befund)
        }
    }

    static func verbinden(_ home: HomeTunnel, daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        await verbinden(home, autoSchutz: plus.hatPlus ? daten.autoSchutz : nil, tunnel: tunnel)
    }

    static func verbinden(_ home: HomeTunnel, autoSchutz auto: AutoSchutzEinstellungen?, tunnel: TunnelController) async {
        vonHandGestartet = true
        tunnel.gewaehlt(home.id)
        // Auch nach einer Anmeldung alles neu schreiben: Dann gelten Notbremse und alle Regeln wieder, bevor der Tunnel startet.
        let zugangNeu = tunnel.zugangOffen == home.id
        if tunnel.eingerichteteID != home.id || tunnel.anmeldung != nil || zugangNeu {
            guard await tunnel.uebernehmen(home, autoSchutz: auto) else {
                vonHandGestartet = false
                return
            }
            // Steht noch der Tunnel mit dem alten Zugang, täte ein Start nichts.
            if zugangNeu { await tunnel.laufendenBeenden() }
        }
        await tunnel.verbinden(autoSchutz: auto)
        if tunnel.fehlerKey != nil { vonHandGestartet = false }
    }

    /// Wie das Anlegen eines Zuhauses ausging.
    enum Angelegt: Equatable {
        /// iOS hat es angenommen, die erste Verbindung läuft.
        case probiert
        /// Der Auto-Schutz ist pausiert: angenommen, aber nicht von selbst verbunden.
        case pausiert
        /// Ein Tunnel steht: nur gespeichert. Er bleibt, wie er ist, und sein Zuhause bleibt gewählt.
        case gespeichert
        case abgelehnt
    }

    /// Neues Zuhause: speichern, an iOS geben (fragt beim ersten Mal „VPN-Konfiguration hinzufügen?“) und gleich einmal verbinden, damit sich ein
    /// Tippfehler jetzt zeigt und nicht erst im Café. Lehnt der Nutzer ab, bleibt es gespeichert; „Nach Hause tunneln“ fragt beim nächsten Mal
    /// erneut. Steht ein Tunnel, bekommt iOS es erst beim ersten „Nach Hause tunneln“ dorthin.
    static func neuesZuhause(daten: AppDaten, tunnel: TunnelController, autoSchutz e: AutoSchutzEinstellungen?,
                             anlegen: () throws -> HomeTunnel) async rethrows -> (home: HomeTunnel, art: Angelegt, versuch: Task<Void, Never>?) {
        let vorher = daten.aktivesZuhause?.id
        let home = try anlegen()
        switch await tunnel.uebernehmenWennFrei(home, autoSchutz: e) {
        case .belegt:
            daten.aktiveID = vorher ?? home.id
            return (home, .gespeichert, nil)
        case .abgelehnt:
            return (home, .abgelehnt, nil)
        case .angenommen(let pausiert):
            if pausiert { return (home, .pausiert, nil) }
            // Eigener Vorgang: Er läuft weiter, wenn jemand gleich auf „Fertig“ tippt.
            return (home, .probiert, Task { await verbinden(home, autoSchutz: e, tunnel: tunnel) })
        }
    }

    /// Zuhause geändert. Mit neuem Zugang führte der laufende Tunnel noch zum alten Router: Er beginnt neu. Ein neuer Name stört ihn nicht.
    static func geaendert(_ home: HomeTunnel, zugangNeu: Bool, autoSchutz e: AutoSchutzEinstellungen?, tunnel: TunnelController) async {
        let stand = tunnel.trennStand
        let angenommen = await aenderungSchreiben(home, autoSchutz: e, tunnel: tunnel)
        // Bei iOS steht noch der alte Zugang: Vor dem nächsten Verbinden schreibt die App den neuen noch einmal.
        if zugangNeu, !angenommen { tunnel.zugangMerken(home.id) }
        guard zugangNeu, angenommen, tunnel.fehlerKey == nil, tunnel.laufendeID == home.id, tunnel.eingerichteteID == home.id else { return }
        vonHandGestartet = true
        await tunnel.neuVerbinden(autoSchutz: e, pauseBleibt: true, seit: stand)
        if tunnel.fehlerKey != nil { vonHandGestartet = false }
    }

    /// Nach „Zugang prüfen“ beim Einrichten: den verbesserten Zugang an iOS geben und gleich noch einmal probieren.
    static func nachgebessert(_ home: HomeTunnel, autoSchutz e: AutoSchutzEinstellungen?, tunnel: TunnelController) async -> (art: Angelegt, versuch: Task<Void, Never>?) {
        guard await aenderungSchreiben(home, autoSchutz: e, tunnel: tunnel) else {
            tunnel.zugangMerken(home.id)
            return (.abgelehnt, nil)
        }
        return (.probiert, Task {
            // Ein Versuch des Auto-Schutzes liefe noch mit dem alten Zugang.
            if tunnel.laufendeID == home.id { await tunnel.laufendenBeenden() }
            await verbinden(home, autoSchutz: e, tunnel: tunnel)
        })
    }

    /// „Jetzt neu verbinden“: den hängenden Tunnel beenden und gleich neu starten.
    static func neuVerbinden(daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        let auto = plus.hatPlus ? daten.autoSchutz : nil, stand = tunnel.trennStand
        if let home = daten.zuhause.first(where: { $0.id == tunnel.zugangOffen }), tunnel.eingerichteteID == home.id {
            guard await tunnel.uebernehmenPauseBleibt(home, autoSchutz: auto) else { return }
        }
        vonHandGestartet = true
        await tunnel.neuVerbinden(autoSchutz: auto, seit: stand)
        if tunnel.fehlerKey != nil { vonHandGestartet = false }
    }

    /// Stand des Auto-Schutzes für alle Bildschirme gleich gerechnet.
    static func stand(daten: AppDaten, tunnel: TunnelController, plus: PlusStore) -> AutoStand {
        let demo = UserDefaults.standard.bool(forKey: "seedDemo") ? daten.aktivesZuhause?.id : nil
        return autoStand(plus: plus.hatPlus, schalter: daten.autoSchutz.aktiv, eingerichtet: tunnel.eingerichteteID ?? demo,
                         regelnAktiv: tunnel.regelnAktiv, pausiert: tunnel.autoPausiert, zustand: tunnel.zustand, befund: daten.letzterBefund,
                         mobilfunk: daten.autoSchutz.mobilfunkSchuetzen, fehler: tunnel.fehlerKey != nil, ruht: tunnel.anmeldung != nil,
                         gewaehlt: daten.aktivesZuhause?.id)
    }

    /// Alles, was „Unterwegs“, die WLAN-Prüfung und „Ich“ über Schutz, Auto-Schutz und Notbremse sagen, kommt aus diesem einen Wert.
    static func lage(daten: AppDaten, tunnel: TunnelController, plus: PlusStore, netzDa: Bool) -> StartLage {
        let ziel = Self.ziel(daten: daten, tunnel: tunnel)
        return StartLage(zustand: tunnel.zustand, unterbrochen: tunnel.unterbrochen, fehlerKey: tunnel.fehlerKey, hatZuhause: daten.aktivesZuhause != nil,
                         wireGuard: ziel?.art == .wireGuard, nurHeimnetz: ziel?.nurHeimnetz == true,
                         belegt: StartAnsicht.istBelegt(ziel, notbremseAktiv: tunnel.bremseGilt), notbremse: tunnel.notbremseAktiv,
                         netzDa: netzDa, befund: daten.letzterBefund, auto: stand(daten: daten, tunnel: tunnel, plus: plus),
                         weg: tunnel.anmeldeWeg(daten.letzterBefund), bremseGewaehlt: plus.hatPlus && daten.autoSchutz.notbremse,
                         ausnahme: tunnel.anmeldung, schreibt: tunnel.schreibt)
    }

    static func loeschen(_ home: HomeTunnel, daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        await loeschen(home, daten: daten, tunnel: tunnel, autoSchutz: plus.hatPlus ? daten.autoSchutz : nil)
    }

    /// War es das eingerichtete, übernimmt das nächste Zuhause den Auto-Schutz samt einer Pause: Sonst stünde „an“ da, und iOS täte nichts.
    static func loeschen(_ home: HomeTunnel, daten: AppDaten, tunnel: TunnelController, autoSchutz e: AutoSchutzEinstellungen?) async {
        let warEingerichtet = tunnel.eingerichteteID == home.id, warGewaehlt = daten.aktivesZuhause?.id == home.id
        if !warEingerichtet, tunnel.laufendeID == home.id { await tunnel.laufendenBeenden() }
        daten.entfernen(home)
        if let neu = daten.aktivesZuhause { tunnel.gewaehlt(neu.id) }
        // Ein falsches Kennwort dort sagt nichts über das nächste Zuhause.
        if warEingerichtet || warGewaehlt { tunnel.fehlerVergessen() }
        if warEingerichtet {
            if let e, e.aktiv, let naechstes = daten.aktivesZuhause {
                await tunnel.ersetzen(durch: naechstes, autoSchutz: e)
            } else {
                await tunnel.entfernen()
            }
        } else if home.art == .wireGuard {
            await tunnel.wireGuardAufraeumen(home.id)
        }
        if home.art == .wireGuard, !daten.zuhause.contains(where: { $0.art == .wireGuard }) { tunnel.bescheidVergessen() }
    }

    /// Neues Ziel gewählt: Auch der Auto-Schutz soll dorthin führen. Eine laufende Verbindung wird dafür nicht gekappt, ein bloßer Versuch zum
    /// vorigen endet: Sonst versuchte iOS es dort immer weiter.
    static func zielWaehlen(_ home: HomeTunnel, daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        if daten.aktivesZuhause?.id != home.id { tunnel.fehlerVergessen() }
        daten.aktiveID = home.id
        tunnel.gewaehlt(home.id)
        guard autoSchutzZeigtAufAnderes(ziel: home.id, eingerichtet: tunnel.eingerichteteID, autoAn: plus.hatPlus && daten.autoSchutz.aktiv),
              tunnel.zustand == .aus || (tunnel.zustand == .verbindet && !tunnel.unterbrochen), !tunnel.autoPausiert else { return }
        // Steht inzwischen doch ein Tunnel, bleibt er: iOS bekommt das neue Ziel dann beim nächsten Verbinden.
        _ = await tunnel.uebernehmenWennFrei(home, autoSchutz: daten.autoSchutz)
    }

    /// Wo die Regeln des Auto-Schutzes liegen: immer beim Zuhause, das bei iOS eingerichtet ist, auch wenn schon ein anderes gewählt
    /// ist. Sonst bliebe „aus“ ohne Wirkung und iOS verbände weiter von selbst.
    static func regelZiel(_ zuhause: [HomeTunnel], eingerichtet: UUID?) -> HomeTunnel? {
        zuhause.first { $0.id == eingerichtet }
    }

    /// Schreibt neue Auto-Schutz-Regeln sofort ins iOS-VPN (`nil` = keine). Eine laufende Pause bleibt eine Pause.
    static func regelnSchreiben(_ e: AutoSchutzEinstellungen?, zuhause: [HomeTunnel], tunnel: any RegelSchreiber) async {
        guard let home = regelZiel(zuhause, eingerichtet: tunnel.eingerichteteID) else { return }
        await tunnel.uebernehmenPauseBleibt(home, autoSchutz: e)
    }

    /// Beim Öffnen: Kam bei iOS etwas nicht an, noch einmal schreiben. Ohne Plus nie: Kann der App Store gerade nicht antworten, sähe es sonst
    /// so aus, als gäbe es keinen Auto-Schutz.
    static func abgleichen(daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        guard plus.hatPlus, let home = regelZiel(daten.zuhause, eingerichtet: tunnel.eingerichteteID) else { return }
        await tunnel.abgleichen(home, autoSchutz: daten.autoSchutz)
    }

    /// Geändertes Zuhause (Name, Zugang) an iOS geben, wenn iOS es kennt. Eine laufende Pause bleibt eine Pause: Wer nur den Namen
    /// ändert, schaltet den Auto-Schutz nicht wieder ein.
    @discardableResult
    static func aenderungSchreiben(_ home: HomeTunnel, autoSchutz e: AutoSchutzEinstellungen?, tunnel: any RegelSchreiber) async -> Bool {
        guard tunnel.eingerichteteID == home.id else { return true }
        return await tunnel.uebernehmenPauseBleibt(home, autoSchutz: e)
    }

    /// Wovon alle Seiten sprechen: läuft ein Tunnel, von dem Zuhause, zu dem er führt, sonst vom gewählten. nil: keines da, oder die App weiß
    /// nicht, wohin er führt; dann nennt sie keinen Namen. In Belegbildern gilt das gewählte.
    static func ziel(daten: AppDaten, tunnel: TunnelController) -> HomeTunnel? {
        let d = UserDefaults.standard
        if tunnel.laufendeID == nil, [.verbunden, .verbindet, .trennt].contains(tunnel.zustand),
           !d.bool(forKey: "seedDemo"), !d.bool(forKey: "demoVerbunden") { return nil }
        return laufendesZiel(daten.zuhause, gewaehlt: daten.aktivesZuhause, eingerichtet: tunnel.laufendeID, zustand: tunnel.zustand)
    }

    /// `eingerichtet`: das Zuhause, zu dem der Tunnel führt. Gibt es das nicht mehr, steht kein anderes dafür da.
    static func laufendesZiel(_ zuhause: [HomeTunnel], gewaehlt: HomeTunnel?, eingerichtet: UUID?, zustand: TunnelZustand) -> HomeTunnel? {
        switch zustand {
        case .verbunden, .verbindet, .trennt: return eingerichtet == nil ? gewaehlt : zuhause.first { $0.id == eingerichtet }
        case .aus, .nichtEingerichtet: return gewaehlt
        }
    }

    /// Was über den Auto-Schutz gesagt werden darf (N2). Solange kein Tunnel steht, nennt das Wort den Grund und nie „an“.
    enum AutoStand: Equatable {
        case aus, nochAn, pausiert, nichtEingerichtet, an, startetGleich, versucht, vertraut, nurWLAN, amKabel, ruht, bereit
        /// Hier verbindet iOS von selbst, aber noch zu einem anderen Zuhause als dem gewählten (`start.auto.other` sagt es).
        case zuAnderem

        var key: String {
            switch self {
            case .aus: return "route.phone.autooff"
            case .nochAn: return "route.phone.autostill"
            case .pausiert: return "route.phone.autopaused"
            case .nichtEingerichtet: return "route.phone.automissing"
            case .an: return "route.phone.autoon"
            case .startetGleich: return "route.phone.autosoon"
            case .versucht: return "route.phone.autoretry"
            case .vertraut: return "route.phone.autotrusted"
            case .nurWLAN: return "route.phone.autowifi"
            case .amKabel: return "route.phone.autocable"
            case .ruht: return "route.phone.autorests"
            case .bereit, .zuAnderem: return "route.phone.autoready"
            }
        }

        /// Wort oben rechts: an, aus oder pausiert. Warum gerade kein Tunnel da ist, steht im Satz unter dem Titel (`grundKey`).
        var kopfKey: String {
            switch self {
            case .aus, .nochAn, .pausiert, .nichtEingerichtet, .ruht: return key
            // Im Mobilfunk nennt es gleich die Grenze: „an“ hieße dort, er schütze gerade.
            case .nurWLAN: return key
            case .an, .startetGleich, .versucht, .vertraut, .amKabel, .bereit, .zuAnderem: return "route.phone.autoon"
            }
        }

        /// Satz unter dem Titel, solange kein Tunnel steht. Ein vertrautes WLAN erklärt schon `StartAnsicht.grundKey`.
        var grundKey: String? {
            switch self {
            case .startetGleich: return "start.auto.soon"
            case .versucht: return "start.auto.retry"
            case .nurWLAN: return "start.auto.wifi"
            case .amKabel: return "start.auto.cable"
            case .ruht: return "start.auto.rests"
            case .aus, .nochAn, .pausiert, .nichtEingerichtet, .an, .vertraut, .bereit, .zuAnderem: return nil
            }
        }

        /// Hier hilft ein Tipp sofort (sonst führt er zu den Einstellungen).
        var brauchtTipp: Bool { self == .nichtEingerichtet || self == .nochAn }
    }

    /// „an“ nur, wenn der Tunnel steht und iOS die Regeln eines eingerichteten Zuhauses wirklich eingeschaltet hat; „aus“ nur, wenn iOS keine mehr hat.
    static func autoStand(plus: Bool, schalter: Bool, eingerichtet: UUID?, regelnAktiv: Bool, pausiert: Bool,
                          zustand: TunnelZustand = .verbunden, befund: WLANBefund? = nil, mobilfunk: Bool = false, fehler: Bool = false,
                          ruht: Bool = false, gewaehlt: UUID? = nil) -> AutoStand {
        let beiIOS = regelnAktiv && eingerichtet != nil
        guard plus, schalter else { return beiIOS ? .nochAn : .aus }
        if pausiert { return .pausiert }
        guard beiIOS else { return .nichtEingerichtet }
        if zustand == .verbunden { return .an }
        if ruht { return .ruht }
        if befund?.vertraut == true { return .vertraut }
        if let befund, befund.sicherheit == .keinWLAN {
            // Für das Kabel gibt es bei iOS keine Regel; ohne Netz gibt es nichts zu versuchen.
            if befund.netz == .kabel { return .amKabel }
            if befund.netz == .keines { return .bereit }
            if !mobilfunk { return .nurWLAN }
        }
        // „Startet gleich“ und „versucht es weiter“ hießen: zum gewählten.
        let anderes = gewaehlt != nil && gewaehlt != eingerichtet
        if fehler { return anderes && zustand == .aus ? .zuAnderem : .versucht }
        guard zustand == .aus, let befund, befund.sicherheit != .unbekannt else { return .bereit }
        return anderes ? .zuAnderem : .startetGleich
    }

    /// iOS verbindet von selbst noch zu einem anderen Zuhause als dem gewählten.
    static func autoSchutzZeigtAufAnderes(ziel: UUID?, eingerichtet: UUID?, autoAn: Bool) -> Bool {
        guard autoAn, let ziel, let eingerichtet else { return false }
        return ziel != eingerichtet
    }

    /// „Tagebuch leeren“ überall gleich: Einträge, Merkzettel des Tunnels und die gemerkte Verbindung.
    static func tagebuchLeeren(daten: AppDaten, tunnel: TunnelController) {
        let laeuft = tunnel.zustand != .aus && tunnel.zustand != .nichtEingerichtet
        daten.tagebuchLeeren(laeuft: laeuft)
        tunnel.uhrVergessen()
    }

    /// Erst den Weg frei machen, dann Safari: Dort erscheint die Anmeldeseite des WLANs.
    static func anmeldeseiteOeffnen(daten: AppDaten, tunnel: TunnelController, plus: PlusStore, oeffnen: (URL) -> Void) async {
        await tunnel.fuerAnmeldungFreigeben(autoSchutz: plus.hatPlus ? daten.autoSchutz : nil, befund: daten.letzterBefund)
        if let seite = WLANPruefung.pruefSeite { oeffnen(seite) }
    }

    /// Nach jeder fertigen Prüfung: Ist die Anmeldung vorbei, schreibt die App alles so, wie es in den Einstellungen steht. Gelingt das nicht,
    /// bleibt die Ausnahme gemerkt, und die nächste Prüfung versucht es wieder.
    static func anmeldungAbschliessen(autoSchutz e: AutoSchutzEinstellungen?, zuhause: [HomeTunnel], tunnel: any RegelSchreiber,
                                      befund: WLANBefund?, jetzt: Date = Date()) async {
        guard let ausnahme = tunnel.anmeldung, ausnahme.istVorbei(befund, jetzt: jetzt), let e else { return }
        await regelnSchreiben(e, zuhause: zuhause, tunnel: tunnel)
    }

    static func pruefen(daten: AppDaten, tunnel: TunnelController, plus: PlusStore) async {
        await daten.wlanPruefen(tunnelAn: tunnel.zustand == .verbunden, tagebuchAn: plus.freischaltung.erlaubt(.tagebuch))
    }
}

/// Was zum Schreiben der Auto-Schutz-Regeln nötig ist. In der App der `TunnelController`; Tests setzen eine Attrappe ein und sehen,
/// welches Zuhause mit welchen Regeln bei iOS ankäme.
@MainActor
protocol RegelSchreiber: AnyObject {
    var eingerichteteID: UUID? { get }
    var autoPausiert: Bool { get }
    /// Ausnahme für eine Anmeldeseite; `uebernehmen` hebt sie auf.
    var anmeldung: AnmeldeAusnahme? { get }
    @discardableResult
    func uebernehmen(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?, pausiert: Bool) async -> Bool
    @discardableResult
    func uebernehmenPauseBleibt(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?) async -> Bool
}

extension RegelSchreiber {
    var anmeldung: AnmeldeAusnahme? { nil }

    @discardableResult
    func uebernehmenPauseBleibt(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?) async -> Bool {
        await uebernehmen(home, autoSchutz: autoSchutz, pausiert: autoPausiert && autoSchutz?.aktiv == true)
    }
}

extension TunnelController: RegelSchreiber {}

/// Der Weg in Safari auf allen Bildschirmen gleich: Ruht dafür etwas, bietet die App vorher einmal eine Erinnerung an, dann macht sie den Weg
/// frei und öffnet die Seite. Ausgelöst, sobald `los` wahr wird.
struct AnmeldeStart: ViewModifier {
    @Binding var los: Bool
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.openURL) private var openURL
    @State private var fragt = false

    func body(content: Content) -> some View {
        content
            .onChange(of: los) { _, neu in
                guard neu else { return }
                los = false
                Task { await beginnen() }
            }
            .alert(T("portal.remind.title"), isPresented: $fragt) {
                Button(T("portal.remind.yes")) { antworten(true) }
                Button(T("portal.remind.no"), role: .cancel) { antworten(false) }
            } message: {
                Text(T("portal.remind.text"))
            }
    }

    private func beginnen() async {
        if await tunnel.fragtNachErinnerung(daten.letzterBefund) {
            // Kam der Tipp aus einer Rückfrage, muss die erst verschwunden sein.
            try? await Task.sleep(nanoseconds: 400_000_000)
            fragt = true
        } else {
            await oeffnen()
        }
    }

    private func antworten(_ ja: Bool) {
        Task {
            await tunnel.erinnerungBeantworten(ja)
            await oeffnen()
        }
    }

    private func oeffnen() async {
        await TunnelBedienung.anmeldeseiteOeffnen(daten: daten, tunnel: tunnel, plus: plus) { openURL($0) }
    }
}

/// Rückfrage zu „Notbremse aussetzen …“. Sie hängt an der ganzen Seite: Der Knopf darunter wechselt, während iOS es weiter versucht.
struct BremseFrage: ViewModifier {
    @Binding var fragt: Bool
    @Binding var los: Bool

    func body(content: Content) -> some View {
        content
            .alert(T("start.brake.ask"), isPresented: $fragt) {
                Button(T("start.brake.ask.no"), role: .cancel) {}
                Button(T("start.brake.ask.yes"), role: .destructive) { los = true }
            } message: {
                Text(T("start.brake.ask.text"))
            }
    }
}

/// Der feste Knopf mit dem Zustand des Tunnels (Unterwegs und WLAN-Prüfung), beim abgerissenen Tunnel mit dem zweiten Weg darunter.
/// Das Ziel steht in der Röhre.
struct TunnelWippe: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    let zeigeEinrichten: () -> Void
    /// Der Tunnel käme gleich von selbst: Der Knopf ist die Abkürzung, kein Muss. Darum nur mit Rand und mit eigenem Wort.
    var kommtVonSelbst = false
    /// Die Notbremse hält das Internet an: „Notbremse aussetzen …“ fragt damit nach.
    var bremseFragen: (() -> Void)?
    var netzDa = true

    /// Wort auf dem Hauptknopf ohne Tunnel, auf jeder Seite dasselbe.
    static func startKey(fehler: Bool) -> String { fehler ? "start.button.retry" : "start.button.on" }

    /// Startet der Tunnel gleich von selbst, ist der Knopf nur die Abkürzung, und das sagt er auch. Nach einem Fehler nie.
    static func istAbkuerzung(vonSelbst: Bool, fehler: Bool) -> Bool { vonSelbst && !fehler }

    var body: some View {
        VStack(spacing: 0) {
            if let home = daten.aktivesZuhause {
                knopf(home)
                if let bremseFragen, zeigtBremse {
                    Button(T("start.brake.open"), action: bremseFragen).buttonStyle(HTTextKnopf())
                } else if tunnel.zustand == .verbindet, tunnel.unterbrochen, netzDa {
                    Button(T("start.button.stop"), action: trennen).buttonStyle(HTTextKnopf())
                }
            } else {
                Button(T("start.button.setup"), action: zeigeEinrichten)
                    .buttonStyle(HTHauptKnopf())
            }
        }
    }

    /// Nur im WLAN: Ausgesetzt wird sie, um sich dort anzumelden.
    private var zeigtBremse: Bool {
        guard daten.letzterBefund?.sicherheit != .keinWLAN else { return false }
        return tunnel.zustand == .aus || (tunnel.zustand == .verbindet && tunnel.unterbrochen)
    }

    private func trennen() { Task { await tunnel.trennen() } }

    @ViewBuilder
    private func knopf(_ home: HomeTunnel) -> some View {
        switch tunnel.zustand {
        case .verbunden:
            Button(T("start.button.end"), action: trennen)
                .buttonStyle(HTTrennKnopf())
        case .verbindet:
            if tunnel.unterbrochen, netzDa {
                Button(T("start.button.reconnect")) {
                    Task { await TunnelBedienung.neuVerbinden(daten: daten, tunnel: tunnel, plus: plus) }
                }
                .buttonStyle(HTHauptKnopf())
            } else {
                Button(T(tunnel.unterbrochen ? "start.button.stop" : "start.button.stopconnect"), action: trennen)
                    .buttonStyle(HTTrennKnopf())
            }
        case .trennt:
            Button(T("start.state.disconnecting")) {}
                .buttonStyle(HTTrennKnopf())
                .disabled(true)
        case .aus, .nichtEingerichtet:
            let abkuerzung = Self.istAbkuerzung(vonSelbst: kommtVonSelbst, fehler: tunnel.fehlerKey != nil)
            let start = Button(T(abkuerzung ? "start.button.now" : Self.startKey(fehler: tunnel.fehlerKey != nil))) {
                Task { await TunnelBedienung.verbinden(home, daten: daten, tunnel: tunnel, plus: plus) }
            }
            .accessibilityHint(Text(T("start.sub.target", home.name)))
            if abkuerzung {
                start.buttonStyle(HTTrennKnopf())
            } else {
                start.buttonStyle(HTHauptKnopf())
            }
        }
    }
}

// MARK: - Menüleiste

/// Eigene Linien-Symbole der Menüleiste (Ansichtsfeld 24 × 24, runde Enden).
struct MenueSymbol: Shape {
    enum Art { case weg, haus, heft, person }
    let art: Art
    /// Nur das Fenster des Hauses, um es zu füllen.
    var nurFenster = false

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let ox = rect.minX + (rect.width - 24 * s) / 2
        let oy = rect.minY + (rect.height - 24 * s) / 2
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: ox + x * s, y: oy + y * s) }
        func kreis(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> CGRect {
            CGRect(x: ox + (x - r) * s, y: oy + (y - r) * s, width: 2 * r * s, height: 2 * r * s)
        }
        func kasten(_ x: CGFloat, _ y: CGFloat, _ b: CGFloat, _ h: CGFloat, _ r: CGFloat) -> Path {
            Path(roundedRect: CGRect(x: ox + x * s, y: oy + y * s, width: b * s, height: h * s), cornerRadius: r * s)
        }
        if nurFenster { return kasten(9, 11.2, 6, 6, 0.8) }
        var p = Path()
        switch art {
        case .weg:
            p.addEllipse(in: kreis(5.5, 18.5, 2))
            p.addEllipse(in: kreis(18.5, 5.5, 2))
            p.move(to: pt(7.5, 18.5))
            p.addLine(to: pt(10.5, 18.5))
            p.addArc(center: pt(10.5, 16), radius: 2.5 * s, startAngle: .degrees(90), endAngle: .degrees(0), clockwise: true)
            p.addLine(to: pt(13, 8))
            p.addArc(center: pt(15.5, 8), radius: 2.5 * s, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
            p.addLine(to: pt(16.5, 5.5))
        case .haus:
            p.addLines([pt(3.5, 11.2), pt(12, 4), pt(20.5, 11.2)])
            p.addLines([pt(5.8, 9.5), pt(5.8, 20.2), pt(18.2, 20.2), pt(18.2, 9.5)])
            p.addPath(kasten(9, 11.2, 6, 6, 0.8))
        case .heft:
            p.addPath(kasten(5, 3.5, 14, 17, 1.5))
            p.addLines([pt(8.5, 8), pt(15.5, 8)])
            p.addLines([pt(8.5, 12), pt(15.5, 12)])
            p.addLines([pt(8.5, 16), pt(12.5, 16)])
        case .person:
            p.addEllipse(in: kreis(12, 8, 3.5))
            p.move(to: pt(5, 20.5))
            p.addArc(center: pt(12, 20.5), radius: 7 * s, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        }
        return p
    }
}

/// Ein Reiter der Menüleiste.
struct MenueEintrag: Identifiable {
    let id: String
    let titelKey: String
    let symbol: MenueSymbol.Art
}

/// Menüleiste Unterwegs · Zuhause · Tagebuch · Ich. Aktiver Reiter: fett und ein kurzer Strich auf der Linie. Steht der Tunnel, brennt im
/// Haus von „Zuhause“ auf jedem Bildschirm Licht.
struct MenueLeiste: View {
    @Binding var auswahl: String
    let eintraege: [MenueEintrag]
    var licht = false
    /// 49 über dem Balken von iOS, 58 auf iPhones mit Taste.
    var hoehe: CGFloat = 49

    var body: some View {
        HStack(spacing: 0) {
            ForEach(eintraege) { e in reiter(e) }
        }
        .padding(.horizontal, 6)
        .frame(height: hoehe, alignment: .top)
        .overlay(alignment: .top) { Haarlinie() }
        .background(HTStyle.Farbe.grund.ignoresSafeArea(edges: .bottom))
    }

    private func reiter(_ e: MenueEintrag) -> some View {
        let aktiv = auswahl == e.id, farbe = aktiv ? HTStyle.Farbe.text : HTStyle.Farbe.leise
        return Button {
            auswahl = e.id
        } label: {
            VStack(spacing: 2) {
                symbol(e, farbe: farbe, strich: aktiv ? 1.9 : 1.6)
                    .frame(width: 26, height: 26)
                // Wie Apples Menüleiste fest: Vier Wörter nebeneinander würden sonst abgeschnitten.
                Text(T(e.titelKey))
                    .font(.system(size: 12, weight: aktiv ? .semibold : .medium))
                    .foregroundStyle(farbe)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(height: 15)
            }
            .padding(.top, 8)
            .frame(maxWidth: .infinity, minHeight: hoehe, alignment: .top)
            .overlay(alignment: .top) {
                // Kein Grün: Das heißt in dieser App immer „geschützt“.
                Capsule().fill(aktiv ? HTStyle.Farbe.text : Color.clear).frame(width: 24, height: 2)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(T(e.titelKey)))
        // Licht wird nie allein vorgelesen, immer mit dem Wort dazu.
        .accessibilityValue(Text(licht && e.symbol == .haus ? T("start.title.on") : ""))
        .accessibilityAddTraits(aktiv ? [.isButton, .isSelected] : [.isButton])
    }

    private func symbol(_ e: MenueEintrag, farbe: Color, strich: CGFloat) -> some View {
        ZStack {
            if licht, e.symbol == .haus { MenueSymbol(art: .haus, nurFenster: true).fill(HTStyle.Farbe.licht) }
            MenueSymbol(art: e.symbol).stroke(farbe, style: StrokeStyle(lineWidth: strich, lineCap: .round, lineJoin: .round))
        }
    }
}
