import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// Menü: Licht · Serien · [Foto prüfen] · Archiv · Profil (kein Posteingang, keine fremden Vorlagen).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @State private var tab = "licht"
    @State private var pruefung = Pruefung()
    @State private var zeigeAuswahl = false
    @State private var auswahl: PhotosPickerItem?
    /// Zuletzt gewähltes Foto, für „Erneut versuchen“ nach einem Ladefehler.
    @State private var letztes: PhotosPickerItem?

    private var kontingent: WochenKontingent { WochenKontingent(defaults: .standard) }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "licht", title: T("tab.licht"), systemImage: "viewfinder") {
                    LichtView(pruefung: pruefung, onWaehlen: fotoWaehlen)
                },
                ShellTab(id: "serien", title: T("tab.serien"), systemImage: "film") {
                    SerieView()
                },
                ShellTab(id: "archiv", title: T("tab.archiv"), systemImage: "archivebox") {
                    ArchivView()
                },
                ShellTab(id: "profil", title: T("tab.profil"), systemImage: "person") {
                    ProfileScreen()
                }
            ],
            selection: $tab,
            scanLabel: T("scan.button"),
            scanTitle: T("scan.button"),
            onScan: fotoWaehlen
        )
        .environment(pruefung)
        .photosPicker(isPresented: $zeigeAuswahl, selection: $auswahl, matching: .images, preferredItemEncoding: .current)
        .onChange(of: auswahl) { _, neu in
            guard let neu else { return }
            letztes = neu
            auswahl = nil
            Task { await laden(neu) }
        }
        .alert(T("lade.fehler.titel"), isPresented: Binding(get: { pruefung.ladefehler }, set: { pruefung.ladefehler = $0 })) {
            if let letztes { Button(T("lade.erneut")) { Task { await laden(letztes) } } }
            Button(T("befund.anderes")) { fotoWaehlen() }
            Button(T("allgemein.abbrechen"), role: .cancel) {}
        } message: {
            Text(T("lade.fehler.text"))
        }
        .onAppear(perform: vorbereiten)
    }

    /// Öffnet die Fotoauswahl; ohne Voll und ohne Wochen-Rest erscheint die Bezahlseite.
    private func fotoWaehlen() {
        guard core.purchases.hasAccess || kontingent.uebrig() > 0 else {
            core.isPaywallPresented = true
            return
        }
        tab = "licht"
        zeigeAuswahl = true
    }

    /// Nur ein wirklich geprüftes Foto zählt für die Gratis-Grenze.
    private func laden(_ item: PhotosPickerItem) async {
        guard await pruefung.laden({ try await item.loadTransferable(type: Data.self) }) else { return }
        if !core.purchases.hasAccess { kontingent.zaehle() }
        core.notePositiveMoment()
    }

    /// Nach dem Fragebogen direkt zur Auswahl; für Bildschirmfotos (`-seedDemo YES`, `-startTab serien`, `-shotLadefehler YES`) Beispiele.
    private func vorbereiten() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        if defaults.bool(forKey: "seedDemo"), !pruefung.hatFoto {
            Task { await pruefung.beispielLaden() }
            return
        }
        if defaults.bool(forKey: "shotLadefehler") {
            Task { await pruefung.laden { throw URLError(.notConnectedToInternet) } }
            return
        }
        if core.wantsImmediateScan {
            core.wantsImmediateScan = false
            fotoWaehlen()
        }
    }
}
