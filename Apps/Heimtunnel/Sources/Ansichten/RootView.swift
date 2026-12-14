import SwiftUI

/// Menüleiste wie beim Leitbild (Start · Prüfen · Zuhause · Tagebuch · Profil), eigene Namen.
/// Einrichten und Bezahlseite öffnen als Blatt.
struct RootView: View {
    @EnvironmentObject private var daten: AppDaten
    @EnvironmentObject private var tunnel: TunnelController
    @EnvironmentObject private var plus: PlusStore
    @Environment(\.scenePhase) private var phase
    @State private var tab = "start"
    @State private var zeigeEinrichten = false
    @State private var zeigeBezahlseite = false

    var body: some View {
        TabView(selection: $tab) {
            StartAnsicht(zeigeEinrichten: einrichten, zeigeBezahlseite: { zeigeBezahlseite = true })
                .tabItem { Label(T("tab.start"), systemImage: "point.topleft.down.to.point.bottomright.curvepath") }
                .tag("start")
            WLANAnsicht(zeigeBezahlseite: { zeigeBezahlseite = true })
                .tabItem { Label(T("tab.check"), systemImage: "wifi") }
                .tag("check")
            ZuhauseAnsicht(zeigeEinrichten: einrichten, zeigeBezahlseite: { zeigeBezahlseite = true })
                .tabItem { Label(T("tab.homes"), systemImage: "house") }
                .tag("homes")
            TagebuchAnsicht(zeigeBezahlseite: { zeigeBezahlseite = true })
                .tabItem { Label(T("tab.diary"), systemImage: "list.bullet.rectangle") }
                .tag("diary")
            ProfilAnsicht(zeigeBezahlseite: { zeigeBezahlseite = true })
                .tabItem { Label(T("tab.profile"), systemImage: "person") }
                .tag("profile")
        }
        .tint(HTStyle.Farbe.akzent)
        .sheet(isPresented: $zeigeEinrichten) { EinrichtenAnsicht() }
        .sheet(isPresented: $zeigeBezahlseite) { BezahlAnsicht() }
        .task {
            let d = daten
            let p = plus
            tunnel.beiVerbindungsende = { [weak d, weak p] beginn, dauer in
                guard let d, let p, p.freischaltung.erlaubt(.tagebuch) else { return }
                d.eintragen(TagebuchEintrag(beginn: beginn, wlanName: d.letzterBefund?.name, dauer: dauer, geschuetzt: true))
            }
            await tunnel.laden()
            await plus.laden()
        }
        .onAppear {
            // Startargumente für Bildschirmfotos: -startTab check|homes|diary|profile, -showPaywall YES, -showSetup YES.
            let d = UserDefaults.standard
            if let start = d.string(forKey: "startTab") { tab = start }
            if d.bool(forKey: "showPaywall") { zeigeBezahlseite = true }
            if d.bool(forKey: "showSetup") { zeigeEinrichten = true }
        }
        .onChange(of: phase) { _, neu in
            if neu == .active { Task { await tunnel.laden() } }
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
