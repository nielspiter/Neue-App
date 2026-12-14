import SwiftUI

/// Eigene Menüleiste Unterwegs · Zuhause · Tagebuch · Ich (Linien-Symbole, aktiver Reiter mit grüner Leuchte).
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
                    ZuhauseAnsicht(zeigeEinrichten: einrichten, zeigeBezahlseite: { zeigeBezahlseite = true })
                case "diary":
                    TagebuchAnsicht(zeigeBezahlseite: { zeigeBezahlseite = true })
                case "profile":
                    ProfilAnsicht(zeigeBezahlseite: { zeigeBezahlseite = true },
                                  zeigeZuhause: { tab = "homes" },
                                 zeigeEinstellungen: { tab = "profile" })
                default:
                    StartAnsicht(zeigePruefung: $zeigePruefung,
                                 zeigeEinrichten: einrichten,
                                 zeigeBezahlseite: { zeigeBezahlseite = true },
                                 zeigeZuhause: { tab = "homes" },
                                 zeigeEinstellungen: { tab = "profile" })
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            MenueLeiste(auswahl: $tab, eintraege: reiter)
        }
        .background(HTStyle.Farbe.grund.ignoresSafeArea())
        .tint(HTStyle.Farbe.text)
        .sheet(isPresented: $zeigeEinrichten) { EinrichtenAnsicht() }
        .sheet(isPresented: $zeigeBezahlseite) { BezahlAnsicht() }
        .task {
            let d = daten
            let p = plus
            tunnel.beiVerbindungsende = { [weak d, weak p] beginn, dauer in
                // Von Hand oder automatisch (Auto-Schutz) gestartet? Unklar bleibt unklar (nil).
                let vonHand = TunnelBedienung.vonHandGestartet
                TunnelBedienung.vonHandGestartet = false
                guard let d, let p, p.freischaltung.erlaubt(.tagebuch) else { return }
                let art: Bool? = Tagebuch.automatisch(vonHand: vonHand, autoSchutzAn: d.autoSchutz.aktiv)
                d.eintragen(TagebuchEintrag(beginn: beginn, wlanName: d.letzterBefund?.name, dauer: dauer, geschuetzt: true,
                                            zuhauseName: d.aktivesZuhause?.name, automatisch: art))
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
            if neu == .active {
                Task {
                    await tunnel.laden()
                    await tunnel.pauseBeendenWennVorbei(autoSchutz: plus.hatPlus ? daten.autoSchutz : nil)
                }
            }
        }
        .onChange(of: daten.autoSchutz) { _, neu in
            Task { await autoSchutzUebernehmen(neu) }
        }
    }

    private func einrichten() {
        if plus.freischaltung.darfZuhauseAnlegen(vorhanden: daten.zuhause.count) {
            zeigeEinrichten = true
        } else {
            zeigeBezahlseite = true
        }
    }

    /// Neue Auto-Schutz-Regeln sofort ins iOS-VPN schreiben (nur wenn das gewählte Zuhause schon eingerichtet ist).
    private func autoSchutzUebernehmen(_ e: AutoSchutzEinstellungen) async {
        guard plus.hatPlus, let home = daten.aktivesZuhause, tunnel.eingerichteteID == home.id else { return }
        await tunnel.uebernehmen(home, autoSchutz: e)
    }
}
