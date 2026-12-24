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

/// Eigene Menüleiste Unterwegs · Zuhause · Tagebuch · Ich (Linien-Symbole, aktiver Reiter mit kurzem Strich).
/// Die WLAN-Prüfung öffnet sich innerhalb von „Unterwegs“; Einrichten und Bezahlseite öffnen als Blatt.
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
    @State private var heute = Date()

    let reiter: [MenueEintrag] = [
        MenueEintrag(id: "start", titelKey: "tab.start", symbol: .weg),
        MenueEintrag(id: "homes", titelKey: "tab.homes", symbol: .haus),
        MenueEintrag(id: "diary", titelKey: "tab.diary", symbol: .heft),
        MenueEintrag(id: "profile", titelKey: "tab.profile", symbol: .person)
    ]

    var body: some View {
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
                                  zeigeZuhause: { tab = "homes" })
                default:
                    StartAnsicht(zeigePruefung: $zeigePruefung,
                                 zeigeEinrichten: einrichten,
                                 zeigeBezahlseite: { zeigeBezahlseite = true },
                                 zeigeZuhause: { tab = "homes" },
                                 zeigeZugang: { bearbeiten = $0 },
                                 zeigeEinstellungen: { tab = "profile" },
                                 netzDa: netz.netzDa)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            MenueLeiste(auswahl: $tab, eintraege: reiter)
                // Wie Apples Menüleiste fast fest: Vier Wörter nebeneinander würden sonst abgeschnitten.
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
        .background(HTStyle.Farbe.grund.ignoresSafeArea())
        .tint(HTStyle.Farbe.text)
        .sheet(isPresented: $zeigeEinrichten) { EinrichtenAnsicht() }
        .sheet(item: $bearbeiten) { EinrichtenAnsicht(bearbeiten: $0) }
        .sheet(isPresented: $zeigeBezahlseite) { BezahlAnsicht() }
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
            await tunnel.laden()
            await plus.laden()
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
            if neu == .background { tunnel.imHintergrund = true }
            if neu == .active {
                Task {
                    await tunnel.laden()
                    tunnel.imHintergrund = false
                    await neuPruefen()
                    await tunnel.anmeldungVorbei(autoSchutz: plus.hatPlus ? daten.autoSchutz : nil, befund: daten.letzterBefund)
                    await tunnel.pauseBeendenWennVorbei(autoSchutz: plus.hatPlus ? daten.autoSchutz : nil)
                }
            }
        }
        .onChange(of: netz.wechsel) { _, _ in
            tunnel.netzGewechselt()
            guard phase == .active else { return }
            Task { await neuPruefen() }
        }
        .modifier(TagWechsel { heute = Date() })
        .onChange(of: daten.autoSchutz) { _, neu in
            Task { await autoSchutzUebernehmen(neu) }
        }
    }

    /// Nach Netzwechsel oder Rückkehr in die App: Name, Befund und „geprüft um“ sollen zum jetzigen Ort gehören.
    private func neuPruefen() async {
        guard !UserDefaults.standard.bool(forKey: "seedDemo"), daten.letztePruefung != nil || daten.pruefungLaeuft else { return }
        await TunnelBedienung.pruefen(daten: daten, tunnel: tunnel, plus: plus)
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
