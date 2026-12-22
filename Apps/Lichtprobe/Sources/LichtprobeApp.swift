import SwiftUI
import SwiftData
import PhotoCore

@main
struct LichtprobeApp: App {
    @State private var core: CoreServices
    /// Gewählte Sprache (Profil → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""
    // Liegen hier und nicht in den Ansichten, damit offenes Foto, Serie und Reiter einen Sprachwechsel überstehen.
    @State private var pruefung = Pruefung()
    @State private var serie = Serie()
    @State private var reiter = "licht"

    init() {
        let d = UserDefaults.standard
        if d.object(forKey: "shotStage") != nil {
            // Bildschirmfotos: Die Sprache eines früheren Fotos darf nicht nachwirken.
            d.removeObject(forKey: AppSprache.key)
            d.removeObject(forKey: "AppleLanguages")
        }
        Bildwerk.teilenAufraeumen()
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { _, next in
                    // Einstieg `.straightToScan`: Diese Seite wird nicht gezeigt.
                    Color.clear.onAppear(perform: next)
                },
                main: { RootView(pruefung: pruefung, serie: serie, tab: $reiter) }
            )
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .id(language)
            .onChange(of: language) { _, neu in
                // Für Systemdialoge (Fotoauswahl, Kauf) ab dem nächsten Start; die eigenen Texte und die Bezahlseite wechseln sofort.
                if neu.isEmpty { UserDefaults.standard.removeObject(forKey: "AppleLanguages") } else { UserDefaults.standard.set([neu], forKey: "AppleLanguages") }
                let offen = core.isPaywallPresented
                core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
                core.isPaywallPresented = offen
            }
            .task {
                // Nur für Bildschirmfotos (`-shotSprache fr`): Sprache im laufenden Betrieb wechseln, dann die Bezahlseite öffnen.
                guard let neu = UserDefaults.standard.string(forKey: "shotSprache") else { return }
                core.isPaywallPresented = false
                try? await Task.sleep(for: .seconds(1.5))
                language = neu
                try? await Task.sleep(for: .seconds(1))
                core.isPaywallPresented = true
            }
        }
        .modelContainer(for: [Abzug.self])
    }
}
