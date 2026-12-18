import SwiftUI
import SwiftData
import PhotoCore

/// Menü: Depot · Ausschüttungen · [Erfassen] · Wissen · Ich. „Erfassen“ ist der Mittelknopf der Leiste.
struct RootView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @State private var tab = "depot"
    @State private var zeigeErfassen = false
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
        .fullScreenCover(isPresented: $zeigeErfassen) {
            ErfassenView(onClose: { zeigeErfassen = false })
                .environment(core)
                .environment(\.theme, AppRecipe.theme)
        }
        .onAppear(perform: vorbereiten)
        .appSperre()
    }

    /// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES`, `-startTab ausschuettungen`, `-shotOpen erfassen`).
    private func vorbereiten() {
        let defaults = UserDefaults.standard
        if let start = defaults.string(forKey: "startTab") { tab = start }
        if defaults.bool(forKey: "seedDemo"), !Self.didSeed,
           ((try? context.fetchCount(FetchDescriptor<Position>())) ?? 0) == 0 {
            Self.didSeed = true
            DemoDaten.insert(into: context)
        }
        if defaults.string(forKey: "shotOpen") == "erfassen" { zeigeErfassen = true }
    }
}
