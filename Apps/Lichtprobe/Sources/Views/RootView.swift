import SwiftUI
import SwiftData
import Combine
import PhotosUI
import PhotoCore
import UniformTypeIdentifiers

/// Vier Reiter: Prüfen · Serien · Archiv · Profil. „Foto prüfen“ steht nur auf dem Start, nicht noch einmal in der Leiste.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Bindable var pruefung: Pruefung
    let serie: Serie
    @Binding var tab: String
    @State private var zeigeAuswahl = false
    @State private var auswahl: PhotosPickerItem?
    /// Zuletzt gewähltes Foto, für „Erneut versuchen“ nach einem Ladefehler.
    @State private var letztes: PhotosPickerItem?
    @State private var gestartet = false

    private var kontingent: GratisStand { .gemeinsam }
    @Environment(\.scenePhase) private var phase

    var body: some View {
        TabView(selection: $tab) {
            LichtView(pruefung: pruefung, onWaehlen: fotoWaehlen)
                .tabItem { Label(T("tab.licht"), systemImage: "photo") }
                .tag("licht")
            SerieView(serie: serie)
                .tabItem { Label(T("tab.serien"), systemImage: "square.stack") }
                .tag("serien")
            ArchivView(onWaehlen: fotoWaehlen)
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
        .onChange(of: phase) { _, neu in
            if neu == .active { kontingent.auffrischen() }
            // Bildschirmfotos beginnen immer ohne offenes Foto.
            guard gestartet, UserDefaults.standard.object(forKey: "shotStage") == nil else { return }
            if neu == .background { pruefung.merken() } else if neu == .active { Ablage.standard.leeren() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in kontingent.auffrischen() }
    }

    /// Öffnet die Fotoauswahl; ohne Voll und ohne Wochen-Rest erscheint die Bezahlseite.
    private func fotoWaehlen() {
        guard core.purchases.hasAccess || kontingent.uebrig > 0 else {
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

    /// Nach dem Einstieg direkt zur Auswahl; für Bildschirmfotos (`-seedDemo YES`, `-startTab serien`, `-shotLadefehler YES`) Beispiele.
    private func vorbereiten() {
        let defaults = UserDefaults.standard
        let ziel = gestartet ? tab : defaults.string(forKey: "startTab") ?? tab
        tab = ziel
        #if DEBUG
        if !gestartet { beispielStand(defaults) }
        #endif
        gestartet = true
        if defaults.bool(forKey: "seedDemo"), !pruefung.hatFoto, ziel == "licht" {
            // `-beispielFoto <Name>`: anderes mitgeliefertes Foto.
            let name = defaults.string(forKey: "beispielFoto") ?? AppRecipe.beispielFoto
            var foto = Bildwerk.beispiel(name)
            #if DEBUG
            // `-shotLicht m2`: zwei Blenden dunkler gerechnet (nur dunkel, sonst nichts).
            if let licht = defaults.string(forKey: "shotLicht").flatMap({ Double($0.replacingOccurrences(of: "m", with: "-")) }) {
                foto = Bildwerk.beispiel(name, licht: licht, kante: 1400)
            }
            #endif
            Task { [foto] in await pruefung.beispielLaden(foto) }
            return
        }
        if defaults.bool(forKey: "shotLadefehler") {
            Task { await pruefung.laden { throw URLError(.notConnectedToInternet) } }
            return
        }
        #if DEBUG
        if defaults.bool(forKey: "shotPrueft") {
            // Das Foto ist da und wird gemessen, ohne dass die Messung fertig wird.
            pruefung.inArbeit = Bildwerk.ui(Bildwerk.verkleinert(Bildwerk.beispiel(defaults.string(forKey: "beispielFoto") ?? AppRecipe.beispielFoto), kante: 1400))
            pruefung.arbeitet = true
            return
        }
        #endif
        if defaults.bool(forKey: "shotLaedt") {
            // Ein Foto, das nicht ankommt.
            Task {
                await pruefung.laden {
                    try await Task.sleep(for: .seconds(600))
                    return nil
                }
            }
            return
        }
        // iOS hat die App mitten in einem ungesicherten Foto beendet: Es liegt wieder da, ohne noch einmal zu zählen.
        if defaults.object(forKey: "shotStage") == nil, !core.wantsImmediateScan, !pruefung.hatFoto, !pruefung.arbeitet,
           let abgelegt = Ablage.standard.nehmen() {
            tab = "licht"
            Task { await pruefung.weitermachen(abgelegt.daten, abgelegt.stand) }
        }
        if core.wantsImmediateScan {
            core.wantsImmediateScan = false
            // Bildschirmfotos (`-shotStage`) öffnen nie von selbst die Fotoauswahl von iOS, auch nicht nach einem Sprachwechsel.
            if defaults.object(forKey: "shotStage") == nil, !pruefung.hatFoto { fotoWaehlen() }
        }
    }

    #if DEBUG
    /// Nur für Bildschirmfotos (`-shotStage`): Jeder Lauf beginnt mit leerem Archiv und ganzer Woche, egal was vorher war.
    /// `-seedArchiv YES`: vier Einträge und drei verbrauchte Gratis-Fotos, passend zueinander.
    private func beispielStand(_ d: UserDefaults) {
        guard d.object(forKey: "shotStage") != nil else { return }
        Abzug.alleLoeschen(in: context)
        kontingent.setze(verbraucht: d.integer(forKey: "shotVerbraucht"))
        guard d.bool(forKey: "seedArchiv") else { return }
        kontingent.setze(verbraucht: 3)
        Task { @MainActor in
            let eintraege = await Task.detached(priority: .userInitiated) { BeispielArchiv.rechnen() }.value
            for e in eintraege {
                // Feste Uhrzeiten, passend zu 9:41 in der Statusleiste.
                let tag = Calendar.current.date(byAdding: .day, value: -e.tage, to: .now) ?? .now
                let datum = Calendar.current.date(bySettingHour: 9, minute: 12 + e.tage, second: 0, of: tag) ?? tag
                context.insert(Abzug(datum: datum, vorher: e.vorher, nachher: e.nachher, punkte: e.punkte, korrektur: e.korrektur))
            }
            try? await Task.sleep(for: .seconds(2))
            Bildwerk.fotoBereit()
        }
    }
    #endif
}

#if DEBUG
/// Vier gerichtete Beispielfotos für das Archiv auf Bildschirmfotos. Gemessen und gerichtet wie echte Fotos.
enum BeispielArchiv {
    struct Eintrag: Sendable {
        let tage: Int
        let vorher: Data
        let nachher: Data
        let punkte: [String]
        let korrektur: Korrektur
    }

    static let liste: [(name: String, licht: Double, tage: Int)] = [
        (name: "hund", licht: -2, tage: 0), (name: "brandung", licht: 0, tage: 1),
        (name: "regenbogen", licht: 0, tage: 3), (name: "markt", licht: -2, tage: 14)
    ]

    static func rechnen() -> [Eintrag] {
        liste.compactMap { b in
            let bild = Bildwerk.beispiel(b.name, licht: b.licht, kante: 1000)
            let befunde = BefundRegeln.befunde(aus: Bildwerk.labor.messen(bild)).filter { !$0.art.istFarbe }
            let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
            guard let vor = Bildwerk.jpeg(bild, qualitaet: 0.85), let nach = Bildwerk.jpeg(Bildwerk.labor.anwenden(k, auf: bild), qualitaet: 0.85) else { return nil }
            return Eintrag(tage: b.tage, vorher: vor, nachher: nach, punkte: befunde.map(\.art.rawValue), korrektur: k)
        }
    }
}
#endif
