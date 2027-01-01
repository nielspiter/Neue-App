import SwiftUI
import Combine
import UIKit

/// Meldet einen neuen Tag: um Mitternacht, beim Zurückkommen, bei neuer Uhrzeit oder Zeitzone.
struct TagWechsel: ViewModifier {
    let neuerTag: () -> Void
    @Environment(\.scenePhase) private var phase

    init(_ neuerTag: @escaping () -> Void) { self.neuerTag = neuerTag }

    func body(content: Content) -> some View {
        content
            .onChange(of: phase) { _, neu in if neu == .active { neuerTag() } }
            .onReceive(meldung(.NSCalendarDayChanged)) { _ in neuerTag() }
            .onReceive(meldung(UIApplication.significantTimeChangeNotification)) { _ in neuerTag() }
            .onReceive(meldung(.NSSystemTimeZoneDidChange)) { _ in neuerTag() }
    }

    private func meldung(_ name: Notification.Name) -> some Publisher<Notification, Never> {
        NotificationCenter.default.publisher(for: name).receive(on: DispatchQueue.main)
    }
}

/// Bittet iOS um etwas Zeit, wenn die App in den Hintergrund geht (höchstens etwa 30 Sekunden).
@MainActor
final class HintergrundZeit {
    private var kennung = UIBackgroundTaskIdentifier.invalid

    func beginnen() {
        beenden()
        kennung = UIApplication.shared.beginBackgroundTask { [weak self] in
            guard let self else { return }
            MainActor.assumeIsolated { self.beenden() }
        }
    }

    func beenden() {
        guard kennung != .invalid else { return }
        UIApplication.shared.endBackgroundTask(kennung)
        kennung = .invalid
    }
}

/// Eigene Menüleiste Unterwegs · Zuhause · Tagebuch · Ich (Linien-Symbole, aktiver Reiter mit kurzem Strich).
/// Die WLAN-Prüfung öffnet sich innerhalb von „Unterwegs“; Einrichten und Bezahlseite öffnen als Blatt.
@MainActor
struct RootView: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.scenePhase) private var phase
    @State private var tab = "start"
    @State private var zeigePruefung = false
    @State private var zeigeEinrichten = false
    @State private var zeigeBezahlseite = false
    @State private var bearbeiten: HomeTunnel?
    @StateObject private var netz = NetzWaechter()
    /// Welcher Tag „Heute“ heißt; wechselt um Mitternacht mit.
    @State private var heute = UserDefaults.standard.bool(forKey: "seedDemo") ? AppDaten.demoZeit(tage: 0, stunde: 9, minute: 41) : Date()
    @State private var hintergrundZeit = HintergrundZeit()

    let reiter: [MenueEintrag] = [
        MenueEintrag(id: "start", titelKey: "tab.start", symbol: .weg),
        MenueEintrag(id: "homes", titelKey: "tab.homes", symbol: .haus),
        MenueEintrag(id: "diary", titelKey: "tab.diary", symbol: .heft),
        MenueEintrag(id: "profile", titelKey: "tab.profile", symbol: .person)
    ]

    var body: some View {
        GeometryReader { fenster in
            seiten(leiste: fenster.safeAreaInsets.bottom > 0 ? 49 : 58)
                .environment(\.htPlatz, HTPlatz(fenster.size, raender: fenster.safeAreaInsets))
        }
        .background(HTStyle.Farbe.grund.ignoresSafeArea())
        .tint(HTStyle.Farbe.text)
        .sheet(isPresented: $zeigeEinrichten) { EinrichtenAnsicht().htBlatt() }
        .sheet(item: $bearbeiten) { EinrichtenAnsicht(bearbeiten: $0).htBlatt() }
        .sheet(isPresented: $zeigeBezahlseite) { BezahlAnsicht().htBlatt() }
        .sichernHinweis(daten, offen: !zeigeEinrichten && bearbeiten == nil && !zeigeBezahlseite)
        .task {
            let d = daten
            let p = plus
            let t = tunnel
            // WLAN und Startart gleich beim Beginn merken: Am Ende ist das iPhone vielleicht schon woanders.
            tunnel.beiVerbindungsbeginn = { [weak t] seit in
                let vonHand = TunnelBedienung.vonHandGestartet
                TunnelBedienung.vonHandGestartet = false
                Task { @MainActor in
                    let frisch = Date().timeIntervalSince(seit) < 120
                    var wlan: String?
                    if frisch { wlan = await WLANPruefung.aktuellesWLAN()?.name }
                    t?.beginnErgaenzen(wlan: wlan, vonHand: vonHand ? true : nil)
                }
            }
            tunnel.beiVerbindungsende = { [weak d, weak p] ende in
                guard let d, let p, p.freischaltung.erlaubt(.tagebuch) else { return }
                // Von Hand oder automatisch (Auto-Schutz) gestartet? Unklar bleibt unklar (nil).
                let art: Bool? = Tagebuch.automatisch(vonHand: ende.vonHand == true, autoSchutzAn: d.autoSchutz.aktiv)
                let home = d.zuhause.first { $0.id == ende.zuhauseID }
                d.eintragen(TagebuchEintrag(beginn: ende.beginn, wlanName: ende.wlan, dauer: ende.dauer ?? 0, geschuetzt: true,
                                            zuhauseName: home?.name, automatisch: art,
                                            dauerUnbekannt: ende.dauer == nil ? true : nil,
                                            nurHeimnetz: home?.nurHeimnetz == true ? true : nil))
            }
            daten.nachPruefung = { [weak d, weak p, weak t] befund in
                guard let d, let p, let t else { return }
                t.anmeldepauseLoesen(befund)
                await TunnelBedienung.anmeldungAbschliessen(autoSchutz: p.hatPlus ? d.autoSchutz : nil, zuhause: d.zuhause, tunnel: t, befund: befund)
            }
            await tunnel.laden()
            await plus.laden()
            await TunnelBedienung.abgleichen(daten: daten, tunnel: tunnel, plus: plus)
            // Eine Prüfung kann fertig gewesen sein, bevor die Regeln geladen waren.
            if tunnel.anmeldung != nil { await neuPruefen() }
            // Lief die Pause bei beendeter App ab, war die Aufgabe unten schon vor dem Laden dran und wusste noch nichts von einer Pause.
            await tunnel.pauseBeendenWennVorbei(autoSchutz: plus.hatPlus ? daten.autoSchutz : nil)
        }
        // Auch wenn die App offen bleibt und niemand etwas tut, endet die Ausnahme für die Anmeldung.
        .task(id: tunnel.anmeldung) {
            guard let rest = tunnel.anmeldung?.bis.timeIntervalSinceNow else { return }
            if rest > 0 { try? await Task.sleep(nanoseconds: UInt64((rest + 1) * 1_000_000_000)) }
            guard !Task.isCancelled else { return }
            await neuPruefen()
        }
        // Ebenso endet eine Pause mit Zeitwahl, während die App offen ist.
        .task(id: tunnel.pauseBis) {
            await tunnel.pauseAbwarten { plus.hatPlus ? daten.autoSchutz : nil }
        }
        .onAppear {
            // Startargumente für Bildschirmfotos: -startTab check|homes|diary|profile, -showPaywall YES, -showSetup YES.
            // „check“ öffnet die WLAN-Prüfung innerhalb von „Unterwegs“.
            let d = UserDefaults.standard
            if let start = d.string(forKey: "startTab") {
                if start == "check" {
                    tab = "start"
                    zeigePruefung = true
                } else {
                    tab = start
                }
            }
            if d.bool(forKey: "showPaywall") { zeigeBezahlseite = true }
            if d.bool(forKey: "showSetup") { zeigeEinrichten = true }
        }
        .onChange(of: phase) { _, neu in
            if neu == .background {
                tunnel.imHintergrund = true
                if tunnel.anmeldung != nil { anmeldungBeobachten() }
            }
            if neu == .active {
                daten.nachsichern()
                Task {
                    await ortVergleichen()
                    await tunnel.laden()
                    // Nur nach einer Rückkehr aus dem Hintergrund: Eine Frage von iOS über der App zählt nicht als Öffnen.
                    let zurueck = tunnel.imHintergrund
                    tunnel.imHintergrund = false
                    if zurueck { await TunnelBedienung.abgleichen(daten: daten, tunnel: tunnel, plus: plus) }
                    await neuPruefen()
                    await tunnel.pauseBeendenWennVorbei(autoSchutz: plus.hatPlus ? daten.autoSchutz : nil)
                }
            }
        }
        .onChange(of: netz.wechsel) { _, _ in
            tunnel.netzGewechselt()
            if !UserDefaults.standard.bool(forKey: "seedDemo") { daten.netzGewechselt(netz.art, neuerOrt: netz.ortGewechselt()) }
            guard phase == .active else { return }
            Task {
                await ortVergleichen()
                await neuPruefen()
            }
        }
        .modifier(TagWechsel { if !UserDefaults.standard.bool(forKey: "seedDemo") { heute = Date() } })
        .onChange(of: daten.autoSchutz) { _, neu in
            Task { await autoSchutzUebernehmen(neu) }
        }
    }

    private func seiten(leiste: CGFloat) -> some View {
        VStack(spacing: 0) {
            ZStack {
                switch tab {
                case "homes":
                    ZuhauseAnsicht(zeigeEinrichten: einrichten, zeigeBezahlseite: { zeigeBezahlseite = true },
                                   bearbeiten: { bearbeiten = $0 })
                case "diary":
                    TagebuchAnsicht(heute: heute, zeigeBezahlseite: { zeigeBezahlseite = true })
                case "profile":
                    ProfilAnsicht(zeigeBezahlseite: { zeigeBezahlseite = true },
                                  zeigeZuhause: { tab = "homes" },
                                  netzDa: netz.netzDa && !demoOhneNetz)
                default:
                    StartAnsicht(zeigePruefung: $zeigePruefung,
                                 zeigeEinrichten: einrichten,
                                 zeigeBezahlseite: { zeigeBezahlseite = true },
                                 zeigeZuhause: { tab = "homes" },
                                 zeigeZugang: { bearbeiten = $0 },
                                 zeigeEinstellungen: { tab = "profile" },
                                 netzDa: netz.netzDa && !demoOhneNetz)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            MenueLeiste(auswahl: $tab, eintraege: reiter, licht: tunnel.zustand == .verbunden, hoehe: leiste)
        }
    }

    /// Nur für Belegbilder.
    private var demoOhneNetz: Bool { UserDefaults.standard.string(forKey: "demoZustand") == "keinnetz" }

    /// Nach Netzwechsel oder Rückkehr in die App: Name, Befund und „geprüft um“ sollen zum jetzigen Ort gehören.
    private func neuPruefen() async {
        guard !UserDefaults.standard.bool(forKey: "seedDemo"), daten.letztePruefung != nil || daten.pruefungLaeuft || tunnel.anmeldung != nil else { return }
        await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus)
    }

    private func ortVergleichen() async {
        guard !UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        await daten.ortVergleichen()
    }

    /// Während Safari offen ist, lässt iOS der App noch kurz Zeit. So kommt der Auto-Schutz nach einer schnellen Anmeldung von selbst zurück;
    /// danach übernehmen die Erinnerung und das nächste Öffnen.
    private func anmeldungBeobachten() {
        hintergrundZeit.beginnen()
        Task {
            let schluss = Date().addingTimeInterval(20)
            while tunnel.anmeldung != nil, tunnel.imHintergrund, Date() < schluss {
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                await neuPruefen()
            }
            hintergrundZeit.beenden()
        }
    }

    private func einrichten() {
        if plus.freischaltung.darfZuhauseAnlegen(vorhanden: daten.zuhause.count) {
            zeigeEinrichten = true
        } else {
            zeigeBezahlseite = true
        }
    }

    /// Neue Auto-Schutz-Regeln sofort ins iOS-VPN schreiben.
    private func autoSchutzUebernehmen(_ e: AutoSchutzEinstellungen) async {
        guard plus.hatPlus else { return }
        await TunnelBedienung.regelnSchreiben(e, zuhause: daten.zuhause, tunnel: tunnel)
    }
}
