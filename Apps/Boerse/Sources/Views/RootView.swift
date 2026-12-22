import SwiftUI
import SwiftData
import PhotoCore

/// Menü: Depot · Erträge · [Erfassen] · Wissen · Ich. „Erfassen“ ist der Mittelknopf der Leiste.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @State private var tab = "depot"
    @State private var zeigeErfassen = false
    /// PDF oder Bild, das aus einer anderen App (Teilen → Belego) kam.
    @State private var geteilt: GeteilteDatei?
    /// Nur für das Bildschirmfoto der Belegzeile (`-shotOpen belegzeile`).
    @State private var zeigeBelegzeile = false
    @MainActor private static var didSeed = false

    var body: some View {
        TabShell(
            tabs: [
                ShellTab(id: "depot", title: T("tab.depot"), systemImage: "briefcase") {
                    DepotView(onErfassen: { zeigeErfassen = true })
                },
                ShellTab(id: "ausschuettungen", title: T("tab.payouts.short"), systemImage: "calendar") {
                    AusschuettungenView()
                },
                ShellTab(id: "wissen", title: T("tab.knowledge"), systemImage: "book") {
                    WissenView()
                },
                ShellTab(id: "ich", title: T("tab.me"), systemImage: "person") {
                    ProfilView()
                }
            ],
            selection: $tab,
            scanLabel: T("tab.capture"),
            scanTitle: T("tab.capture"),
            onScan: { zeigeErfassen = true }
        )
        .onOpenURL { url in
            guard url.isFileURL else { return }
            // Sofort in den Speicher holen und die Kopie löschen, auch wenn danach abgebrochen wird oder kein Lesen mehr frei ist.
            geteilt = Eingang.app.hole(url)
            guard geteilt != nil else { return }
            if zeigeErfassen {
                // Offenes Erfassen erst schließen, sonst bliebe die geteilte Datei liegen.
                zeigeErfassen = false
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 700_000_000)
                    zeigeErfassen = true
                }
            } else {
                zeigeErfassen = true
            }
        }
        .fullScreenCover(isPresented: $zeigeErfassen, onDismiss: { if !zeigeErfassen { geteilt = nil } }) {
            ErfassenView(geteilt: geteilt, onClose: { zeigeErfassen = false })
                .environment(core)
                .environment(\.theme, AppRecipe.theme)
        }
        .sheet(isPresented: $zeigeBelegzeile) { shotBeleg }
        .onAppear(perform: vorbereiten)
        .task {
            Eingang.app.leereExport()
            // Reste früherer Fassungen im Eingangsordner. Kurz warten, damit ein gerade geteilter Beleg erst ankommt.
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            Eingang.app.leereOrdner()
        }
        .appSperre()
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES`, `-startTab ausschuettungen`, `-shotOpen erfassen`).
    private func vorbereiten() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        if defaults.bool(forKey: "seedDemo"), !Self.didSeed,
           ((try? context.fetchCount(FetchDescriptor<Position>())) ?? 0) == 0 {
            Self.didSeed = true
            DemoDaten.insert(into: context, alsBeispiel: false)
        }
        if defaults.bool(forKey: StartplanView.gleichErfassenKey) {
            defaults.removeObject(forKey: StartplanView.gleichErfassenKey)
            zeigeErfassen = true
        }
        if defaults.string(forKey: "shotOpen") == "erfassen" { zeigeErfassen = true }
        if defaults.string(forKey: "shotOpen") == "belegzeile" || defaults.string(forKey: "shotOpen") == "summe" { zeigeBelegzeile = true }
    }

    @ViewBuilder
    private var shotBeleg: some View {
        let buchungen = (try? context.fetch(FetchDescriptor<Buchung>(sortBy: [SortDescriptor(\.datum, order: .reverse)]))) ?? []
        if UserDefaults.standard.string(forKey: "shotOpen") == "summe" {
            BelegBlatt(herkunft: .summe((try? context.fetch(FetchDescriptor<Position>())) ?? []))
        } else if let kauf = buchungen.first(where: { $0.art == .kauf }) { BelegBlatt(herkunft: .von(kauf, wert: kauf.betrag)) }
    }
}
