import SwiftUI
import SwiftData
import PhotoCore

@main
struct BriefklarApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = BriefklarApp.demoData()
        // Nur für das Bildschirmfoto der Schwärz-Vorschau (`-shotRedact YES -qaPhoto demo-scan.jpg`):
        // Zustimmung als gegeben setzen und den Foto-Ablauf sofort öffnen, damit die Vorschau erscheint.
        #if DEBUG
        let redactShot = UserDefaults.standard.bool(forKey: "shotRedact")
        #else
        let redactShot = false
        #endif
        if redactShot { AIConsent.give(for: AppRecipe.config.aiService) }
        let services = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo)
        if redactShot { services.wantsImmediateScan = true }
        _core = State(initialValue: services)
    }

    /// Beispiel-Ergebnis für den Demo-Modus. Die Frist liegt immer drei Wochen in der Zukunft,
    /// damit Beispiel und Bildschirmfotos nicht mit der Zeit "überfällig" werden.
    static func demoData() -> Data? {
        guard let url = Bundle.main.url(forResource: "DemoLetter", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        guard var analysis = try? JSONDecoder().decode(LetterAnalysis.self, from: data) else { return data }
        let calendar = Calendar.current
        if let deadline = calendar.date(byAdding: .day, value: 21, to: .now),
           let letterDate = calendar.date(byAdding: .day, value: -7, to: .now) {
            analysis.deadline.date = Letters.dayString(deadline)
            analysis.letterDate = Letters.dayString(letterDate)
        }
        return (try? JSONEncoder().encode(analysis)) ?? data
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                // Bei diesem Einstieg gibt es keine Plan-Seite: nach der Begrüßung kommt sofort der erste Brief.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: LetterCase.self)
    }
}
