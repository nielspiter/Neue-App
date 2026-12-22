import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore
import UniformTypeIdentifiers

/// Menü: Licht · Serien · [Foto prüfen] · Archiv · Profil (kein Posteingang, keine fremden Vorlagen).
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Bindable var pruefung: Pruefung
    let serie: Serie
    @Binding var tab: String
    @State private var zeigeAuswahl = false
    @State private var auswahl: PhotosPickerItem?
    /// Zuletzt gewähltes Foto, für „Erneut versuchen“ nach einem Ladefehler.
    @State private var letztes: PhotosPickerItem?
    @State private var gestartet = false

    private var kontingent: WochenKontingent { WochenKontingent(defaults: .standard) }

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "licht", title: T("tab.licht"), systemImage: "viewfinder") {
                    LichtView(pruefung: pruefung, onWaehlen: fotoWaehlen)
                },
                ShellTab(id: "serien", title: T("tab.serien"), systemImage: "film") {
                    SerieView(serie: serie)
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
        guard await pruefung.laden(istLive: item.supportedContentTypes.contains { $0.conforms(to: .livePhoto) }, { try await item.loadTransferable(type: Data.self) }) else { return }
        if !core.purchases.hasAccess { kontingent.zaehle() }
        core.notePositiveMoment()
    }

    /// Nach dem Fragebogen direkt zur Auswahl; für Bildschirmfotos (`-seedDemo YES`, `-startTab serien`, `-shotLadefehler YES`) Beispiele.
    private func vorbereiten() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab"), !gestartet { tab = start }
        gestartet = true
        if defaults.bool(forKey: "seedDemo"), !pruefung.hatFoto {
            // `-beispielFoto <Name>`: anderes mitgeliefertes Foto; `-beispielWeich 5`: künstlich unscharf.
            var foto = Bildwerk.beispiel(defaults.string(forKey: "beispielFoto") ?? "kueste")
            let weich = defaults.double(forKey: "beispielWeich")
            if weich > 0 { foto = foto.clampedToExtent().applyingGaussianBlur(sigma: weich).cropped(to: foto.extent) }
            Task { await pruefung.beispielLaden(foto) }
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
