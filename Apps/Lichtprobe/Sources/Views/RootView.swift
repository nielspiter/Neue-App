import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore
import UniformTypeIdentifiers

/// Vier Reiter: Licht · Serien · Archiv · Profil. „Foto prüfen“ steht nur auf dem Start, nicht noch einmal in der Leiste.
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
        TabView(selection: $tab) {
            LichtView(pruefung: pruefung, onWaehlen: fotoWaehlen)
                .tabItem {
                    Image(uiImage: FuenfBalken.reiter)
                    Text(T("tab.licht"))
                }
                .tag("licht")
            SerieView(serie: serie)
                .tabItem { Label(T("tab.serien"), systemImage: "square.stack") }
                .tag("serien")
            ArchivView()
                .tabItem { Label(T("tab.archiv"), systemImage: "archivebox") }
                .tag("archiv")
            ProfileScreen()
                .tabItem { Label(T("tab.profil"), systemImage: "person") }
                .tag("profil")
        }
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
            // Bildschirmfotos (`-shotStage`) öffnen nie von selbst die Fotoauswahl von iOS, auch nicht nach einem Sprachwechsel.
            if defaults.object(forKey: "shotStage") == nil, !pruefung.hatFoto { fotoWaehlen() }
        }
    }
}
